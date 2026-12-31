import AppKit
import AVFoundation

final class AudioExportCancellation {
    private let lock = NSLock()
    private var cancelled = false
    func cancel() { lock.lock(); cancelled = true; lock.unlock() }
    func check() throws {
        lock.lock(); let stopped = cancelled; lock.unlock()
        if stopped { throw NSError(domain:"EuroTalk.ExportCancelled",code:1) }
    }
}

private struct ExportLabel {
    let title: String
    let album: String
    let number: Int

    // 0054152b, 0054164b and 005416bb. Target 13 is Finnish in langlist.txt.
    var mp3Album: String { "Talk Now! Finnish - " + album }

    func mp3URL(in folder: URL, source: URL) throws -> URL {
        let stem = String(source.deletingPathExtension().lastPathComponent.dropFirst())
        guard !album.isEmpty, !album.contains("/"), !stem.isEmpty else {
            throw NSError(domain:"EuroTalk.Export",code:11)
        }
        return folder.appendingPathComponent(mp3Album, isDirectory:true)
            .appendingPathComponent(stem + ".mp3")
    }

    var metadata: [AVMetadataItem] {
        let fields: [(AVMetadataIdentifier,String)] = [(.commonIdentifierTitle,title),(.commonIdentifierAlbumName,album),(.commonIdentifierArtist,"EuroTalk")]
        let track = AVMutableMetadataItem()
        track.identifier = .iTunesMetadataTrackNumber
        track.value = Data([0,0,0,UInt8(number),0,0,0,0]) as NSData
        return [track] + fields.map { key,value in
            let item = AVMutableMetadataItem()
            item.identifier = key
            item.value = value as NSString
            return item
        }
    }
}

extension CourseView {
    // TForm_iPod combines both voices for each lesson item. The
    // iTunes path is retained as M4A for current macOS Music compatibility.
    func exportCourseAudio(asMP3: Bool, revealInFinder: Bool) {
        guard !audioExporting else { return }
        let music = FileManager.default.urls(for:.musicDirectory,in:.userDomainMask).first
            ?? FileManager.default.urls(for:.desktopDirectory,in:.userDomainMask).first!
        let destination = music.appendingPathComponent(asMP3 ? "EuroTalk" : "EuroTalk Finnish Audio",isDirectory:true)
        let tracks: [(section:String,id:Int,source:URL,label:ExportLabel)]
        do { tracks = try exportTracks() }
        catch { notice(error.localizedDescription); return }
        guard !tracks.isEmpty else { notice("Не найдены записи курса для экспорта."); return }
        audioExporting = true
        let cancellation = AudioExportCancellation()
        audioExportCancellation = cancellation
        audioExportProgress = 0
        root.find("DIBBS_MP3")?.properties["Enabled"] = false
        root.find("DIBBS_iTunes")?.properties["Enabled"] = false
        needsDisplay = true
        DispatchQueue.global(qos:.userInitiated).async { [weak self] in
            guard let self = self else { return }
            do {
                try FileManager.default.createDirectory(at:destination,withIntermediateDirectories:true)
                for (index,track) in tracks.enumerated() {
                    try cancellation.check()
                    let output: URL
                    if asMP3 {
                        output = try track.label.mp3URL(in:destination,source:track.source)
                        try FileManager.default.createDirectory(at:output.deletingLastPathComponent(),withIntermediateDirectories:true)
                    } else {
                        let file = String(format:"%03d %@ %02d.m4a",index+1,track.section,track.id)
                        output = destination.appendingPathComponent(file)
                    }
                    try self.exportRecording(track.source,label:track.label,to:output,asMP3:asMP3,cancellation:cancellation)
                    DispatchQueue.main.async {
                        self.audioExportProgress = Double(index+1) / Double(tracks.count)
                        self.needsDisplay = true
                    }
                }
                DispatchQueue.main.async {
                    self.audioExporting = false
                    self.audioExportCancellation = nil
                    self.audioExportProgress = 1
                    self.root.find("DIBBS_MP3")?.properties["Enabled"] = true
                    self.root.find("DIBBS_iTunes")?.properties["Enabled"] = true
                    self.needsDisplay = true
                    if revealInFinder { NSWorkspace.shared.activateFileViewerSelecting([destination]) }
                    let format = asMP3 ? "MP3" : "M4A"
                    self.notice("Экспортировано \(tracks.count) исходных финских записей в «\(destination.path)». Формат \(format).")
                }
            } catch {
                DispatchQueue.main.async {
                    self.audioExporting = false
                    self.audioExportCancellation = nil
                    self.root.find("DIBBS_MP3")?.properties["Enabled"] = true
                    self.root.find("DIBBS_iTunes")?.properties["Enabled"] = true
                    self.needsDisplay = true
                    if (error as NSError).domain == "EuroTalk.ExportCancelled" {
                        self.notice("Экспорт остановлен. Готовые записи сохранены.")
                    } else { self.notice("Не удалось экспортировать записи: \(error.localizedDescription)") }
                }
            }
        }
    }

    func requestAudioExportCancellation() {
        guard audioExporting, let window else { show("TForm_StartNew"); return }
        let token = audioExportCancellation
        let alert = NSAlert()
        alert.messageText = "Остановить экспорт?"
        alert.informativeText = "Уже готовые записи останутся в папке экспорта."
        alert.addButton(withTitle:"Продолжить экспорт")
        alert.addButton(withTitle:"Остановить")
        alert.beginSheetModal(for:window) { response in
            if response == .alertSecondButtonReturn { token?.cancel() }
        }
    }

    // Windows 0054169b passes male then female to 00541850. The first
    // blank block spans both clips. Each subsequent blank has sampleRate
    // bytes (004bdcc8), half a second for the disc's mono 16-bit PCM.
    private func exportPair(_ source: URL) throws -> AVAudioPCMBuffer {
        let female = source.deletingLastPathComponent().appendingPathComponent("f" + source.lastPathComponent.dropFirst())
        func read(_ url: URL) throws -> AVAudioPCMBuffer {
            let file = try AVAudioFile(forReading:url,commonFormat:.pcmFormatInt16,interleaved:false)
            guard file.processingFormat.channelCount == 1, file.processingFormat.sampleRate == 22050,
                  file.length > 0, let buffer = AVAudioPCMBuffer(pcmFormat:file.processingFormat,frameCapacity:AVAudioFrameCount(file.length)) else {
                throw NSError(domain:"EuroTalk.Export",code:3)
            }
            try file.read(into:buffer)
            guard buffer.frameLength == buffer.frameCapacity else { throw NSError(domain:"EuroTalk.Export",code:4) }
            return buffer
        }
        let male = try read(source), woman = try read(female)
        let lead = male.frameLength + woman.frameLength
        let gap: AVAudioFrameCount = 11025
        let length = 2 * (lead + gap)
        guard let pair = AVAudioPCMBuffer(pcmFormat:male.format,frameCapacity:length) else {
            throw NSError(domain:"EuroTalk.Export",code:5)
        }
        pair.frameLength = length
        let samples = pair.int16ChannelData![0]
        memset(samples,0,Int(length)*2)
        memcpy(samples + Int(lead),male.int16ChannelData![0],Int(male.frameLength)*2)
        memcpy(samples + Int(lead + male.frameLength + gap),woman.int16ChannelData![0],Int(woman.frameLength)*2)
        return pair
    }

    private func writeExportPair(_ source: URL, to url: URL) throws {
        let pair = try exportPair(source)
        let file = try AVAudioFile(forWriting:url,settings:pair.format.settings,commonFormat:.pcmFormatInt16,interleaved:false)
        try file.write(from:pair)
    }

    private func exportRecording(_ source:URL,label:ExportLabel? = nil,to output:URL,asMP3:Bool,cancellation:AudioExportCancellation) throws {
        try cancellation.check()
        // Convert beside the destination, publishing only a completed file.
        let staging = output.deletingLastPathComponent().appendingPathComponent(".EuroTalk-" + UUID().uuidString + "." + output.pathExtension)
        defer { try? FileManager.default.removeItem(at:staging) }
        let wave = staging.deletingPathExtension().appendingPathExtension("wav")
        defer { try? FileManager.default.removeItem(at:wave) }
        try writeExportPair(source,to:wave)
        try cancellation.check()
        if asMP3 { try exportMP3(wave,label:label,to:staging) }
        else { try exportM4A(wave,label:label,to:staging) }
        try cancellation.check()
        if FileManager.default.fileExists(atPath:output.path) {
            _ = try FileManager.default.replaceItemAt(output,withItemAt:staging)
        } else { try FileManager.default.moveItem(at:staging,to:output) }
    }

    // 0053fa1c falls back to English when the source has no export catalog.
    private func exportText(_ name:String) -> [String:String] {
        for language in [selectedSourceLanguage,2] {
            let url = resources.appendingPathComponent("Original Disc Data/data/sources/\(language)source/\(name).txt")
            guard let data = try? Data(contentsOf:url) else { continue }
            let utf16 = data.starts(with:[0xfe,0xff]) || data.starts(with:[0xff,0xfe])
            guard let text = String(data:data,encoding:utf16 ? .utf16 : .utf8) else { continue }
            var labels = [String:String]()
            for line in text.split(whereSeparator:{ $0.isNewline }) {
                let parts = line.split(separator:"|",maxSplits:1,omittingEmptySubsequences:false)
                guard parts.count == 2 else { continue }
                let key = String(parts[0]).replacingOccurrences(of:"\u{feff}",with:"").lowercased()
                let value = String(parts[1]).trimmingCharacters(in:.whitespaces)
                if !value.isEmpty { labels[key] = value }
            }
            // 17 catalogs have alphabetized keys but values in lesson order.
            // Source 1 also has sorted keys, with correctly paired values.
            if name == "srcCategories", ![1,2,3].contains(language) {
                let keys = ["fw","fd","co","use","fg","nu","t","sh","cy"]
                let original = labels
                for (topic,key) in zip(keys,keys.sorted()) { labels[topic] = original[key] }
            }
            return labels
        }
        return [:]
    }

    private func exportTracks() throws -> [(section:String,id:Int,source:URL,label:ExportLabel)] {
        var titles = exportText("srcPhrases")
        var albums = exportText("srcCategories")
        // Windows 0053fa1c reads the export catalog. The loop at 00540c2c
        // removes empty entries and recordings missing either voice.
        if selectedSourceLanguage == 7 {
            albums["co"] = "Цвета"; albums["sh"] = "Покупки"
            // Both the disc bitmap and the text catalog miss the second ц.
            titles["fd37"] = "пицца"
            // The following four source bitmaps have the correct spelling, unlike srcPhrases.txt.
            titles["fw11"] = "Здравствуйте"
            titles["nu5"] = "пять"
            titles["use12"] = "Где я могу взять машину напрокат?"
            titles["t34"] = "половина третьего"
        }
        if selectedSourceLanguage == 29 { albums["sh"] = "Cumpărături" }
        let ordered = ["Words", "Food", "Colours", "Phrases", "Body", "Numbers", "Time", "Shopping", "Countries"]
        return try ordered.flatMap { section in
            let prefix:String
            let order:[Int]
            if section == "Food" { prefix = "fd"; order = food.keys.compactMap(Int.init).sorted() }
            else if let values = practice[section], let p = values["prefix"] as? String, let ids = values["order"] as? [Int] {
                prefix = p
                order = ids.sorted()
            } else {
                throw NSError(domain:"EuroTalk.Export",code:1,userInfo:[NSLocalizedDescriptionKey:"Missing course section: " + section])
            }
            let available = order.filter { id in
                let stem = prefix + String(id)
                return titles[stem] != nil && ["m","f"].allSatisfy { voice in
                    FileManager.default.fileExists(atPath:resources.appendingPathComponent("audio/" + voice + stem + ".aif").path)
                }
            }
            return try available.enumerated().map { index,id in
                let source = resources.appendingPathComponent("audio/m\(prefix)\(id).aif")
                guard FileManager.default.fileExists(atPath:source.path) else {
                    throw NSError(domain:"EuroTalk.Export",code:2,userInfo:[NSLocalizedDescriptionKey:"Missing recording: " + source.lastPathComponent])
                }
                let album = albums[prefix] ?? section
                let label = ExportLabel(title:titles[prefix + String(id)] ?? "\(album) \(id)",album:album,number:index+1)
                return (section,id,source,label)
            }
        }
    }

    func runAudioExportChecks(to folder:URL) throws {
        let previousLanguage = selectedSourceLanguage
        defer { selectedSourceLanguage = previousLanguage }
        let firstWords = [1:"First Words",2:"First Words",3:"Premier mots",4:"erste Wörter",5:"Primeras palabras",6:"Le prime parole",7:"Первые слова",8:"Eerste woorden",9:"Primeiras palavras",10:"Första",20:"基本単語",23:"První slova",24:"Prvé slová",27:"Първи думи",28:"Pierwsze słowa",29:"Primele euvinte",61:"Prve besede",70:"Eslmesed sõnad",71:"Pamatvārdi",72:"Pirmieji žodžiai"]
        for (id,title) in firstWords {
            selectedSourceLanguage = id
            let categories = exportText("srcCategories")
            let localized = try exportTracks()
            let paths = try localized.map { try $0.label.mp3URL(in:folder,source:$0.source) }
            guard Set(paths).count == localized.count,
                  Set(paths.map { $0.deletingLastPathComponent() }).count == 9,
                  paths.allSatisfy({ $0.deletingLastPathComponent().deletingLastPathComponent().standardizedFileURL.path == folder.standardizedFileURL.path }) else {
                throw NSError(domain:"EuroTalk.ExportCheck",code:11)
            }
            let catalogURL = resources.appendingPathComponent("Original Disc Data/data/sources/\(id)source/srcPhrases.txt")
            let rows = try String(contentsOf:catalogURL,encoding:.utf8)
            let keys = rows.split(whereSeparator:{ $0.isNewline }).compactMap {
                $0.split(separator:"|").first.map { String($0).replacingOccurrences(of:"\u{feff}",with:"").lowercased() }
            }
            let exported = localized.map { String($0.source.deletingPathExtension().lastPathComponent.dropFirst()) }
            let expected = keys.filter { key in
                !["fw45","fw46","fw47","fw48","fw49","fw50"].contains(key) && !(id == 72 && key == "use19")
            }
            guard exported == expected,
                  localized.allSatisfy({ $0.label.number == ($0.section == "Phrases" && id == 72 && $0.id > 19 ? $0.id - 1 : $0.id) }),
                  categories["fw"] == title, localized.count == (id == 72 ? 271 : 272),
                  Set(localized.map { $0.label.album }).count == 9,
                  localized.allSatisfy({ $0.label.title != "\($0.label.album) \($0.id)" }) else {
                throw NSError(domain:"EuroTalk.ExportCheck",code:9,userInfo:[NSLocalizedDescriptionKey:"Catalog \(id): \(categories["fw"] ?? "-")"])
            }
        }
        selectedSourceLanguage = 92
        guard try exportTracks().first?.label.title == "Yes" else { throw NSError(domain:"EuroTalk.ExportCheck",code:6) }
        selectedSourceLanguage = 7
        let tracks = try exportTracks()
        let corrected = ["mfd37.aif":"пицца","mfw11.aif":"Здравствуйте","mnu5.aif":"пять",
                         "muse12.aif":"Где я могу взять машину напрокат?","mt34.aif":"половина третьего"]
        for (file,title) in corrected {
            guard tracks.first(where: { $0.source.lastPathComponent == file })?.label.title == title else {
                throw NSError(domain:"EuroTalk.ExportCheck",code:10,userInfo:[NSLocalizedDescriptionKey:file])
            }
        }
        guard tracks.first?.label.title == "Да", tracks.first?.label.album == "Первые слова",
              tracks.filter({ $0.section == "Phrases" }).count == 28 else {
            throw NSError(domain:"EuroTalk.ExportCheck",code:7)
        }
        guard tracks.count == 272, tracks.filter({ $0.section == "Food" }).count == 41,
              Set(tracks.map { $0.section }).count == 9, Set(tracks.map { $0.source }).count == tracks.count else {
            throw NSError(domain:"EuroTalk.ExportCheck",code:1)
        }
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        for track in tracks {
            let pair = try exportPair(track.source)
            let frames = Int(pair.frameLength)
            let lead = (frames - 22050)/2
            let samples = UnsafeBufferPointer(start:pair.int16ChannelData![0],count:frames)
            let male = Int(try AVAudioFile(forReading:track.source).length)
            let split = lead + male
            guard samples[..<lead].allSatisfy({ $0 == 0 }),
                  samples[lead..<split].contains(where:{ $0 != 0 }),
                  samples[split..<(split+11025)].allSatisfy({ $0 == 0 }),
                  samples[(split+11025)..<(frames-11025)].contains(where:{ $0 != 0 }),
                  samples.suffix(11025).allSatisfy({ $0 == 0 }) else {
                throw NSError(domain:"EuroTalk.ExportCheck",code:5)
            }
        }
        for section in ["Words","Food","Colours","Phrases","Body","Numbers","Time","Shopping","Countries"] {
            let track = tracks.first { $0.section == section && corrected[$0.source.lastPathComponent] != nil } ?? tracks.last { $0.section == section }!
            for format in ["mp3","m4a"] {
                let output = format == "mp3" ? try track.label.mp3URL(in:folder,source:track.source)
                    : folder.appendingPathComponent(section + "." + format)
                if format == "mp3" {
                    try FileManager.default.createDirectory(at:output.deletingLastPathComponent(),withIntermediateDirectories:true)
                    if section == "Food" {
                        guard output.path.hasSuffix("/Talk Now! Finnish - Продукты питания/fd37.mp3") else {
                            throw NSError(domain:"EuroTalk.ExportCheck",code:12)
                        }
                        try Data("previous export".utf8).write(to:output)
                    }
                }
                try exportRecording(track.source,label:track.label,to:output,asMP3:format == "mp3",cancellation:AudioExportCancellation())
                let tags = AVURLAsset(url:output).commonMetadata
                guard tags.contains(where: { $0.commonKey == .commonKeyTitle && $0.stringValue == track.label.title }),
                      tags.contains(where: { $0.commonKey == .commonKeyAlbumName && $0.stringValue == (format == "mp3" ? track.label.mp3Album : track.label.album) }) else {
                    throw NSError(domain:"EuroTalk.ExportCheck",code:8,userInfo:[NSLocalizedDescriptionKey:output.lastPathComponent+" metadata"])
                }
                let player = try AVAudioPlayer(contentsOf:output)
                let expected = Double(try exportPair(track.source).frameLength)/22050
                guard abs(player.duration-expected) < 0.25 else { throw NSError(domain:"EuroTalk.ExportCheck",code:2) }
            }
        }
        let existing = folder.appendingPathComponent("Food.m4a")
        let before = try Data(contentsOf:existing)
        let cancelled = AudioExportCancellation(); cancelled.cancel()
        do {
            try exportRecording(tracks[0].source,to:existing,asMP3:false,cancellation:cancelled)
            throw NSError(domain:"EuroTalk.ExportCheck",code:3)
        } catch where (error as NSError).domain == "EuroTalk.ExportCancelled" { }
        do {
            try exportRecording(folder.appendingPathComponent("missing.aif"),to:existing,asMP3:false,cancellation:AudioExportCancellation())
            throw NSError(domain:"EuroTalk.ExportCheck",code:4)
        } catch where (error as NSError).domain != "EuroTalk.ExportCheck" { }
        guard try Data(contentsOf:existing) == before,
              !(try FileManager.default.contentsOfDirectory(atPath:folder.path)).contains(where: { $0.hasPrefix(".EuroTalk-") }) else {
            throw NSError(domain:"EuroTalk.ExportCheck",code:5)
        }
        print("Export checks passed: 272 Russian catalog tracks, 18 MP3/M4A samples decoded; cancellation and failed conversion preserve existing files.")
    }

    private func exportM4A(_ source:URL,label:ExportLabel?,to output:URL) throws {
        guard let export = AVAssetExportSession(asset:AVURLAsset(url:source),presetName:AVAssetExportPresetAppleM4A) else {
            throw NSError(domain:"EuroTalk",code:50,userInfo:[NSLocalizedDescriptionKey:"AAC encoder is unavailable"])
        }
        export.metadata = label?.metadata
        export.outputURL = output
        export.outputFileType = .m4a
        let completion = DispatchSemaphore(value:0)
        export.exportAsynchronously { completion.signal() }
        completion.wait()
        if export.status != .completed {
            throw export.error ?? NSError(domain:"EuroTalk",code:51,userInfo:[NSLocalizedDescriptionKey:"Audio conversion failed"])
        }
    }

    private func exportMP3(_ source: URL, label:ExportLabel?, to output: URL) throws {
        // Recent macOS builds list MPG3 in afconvert but reject it at runtime.
        // Prefer a native lame installation when present, retaining afconvert
        // as a fallback for older systems that still expose the encoder.
        let bundled = Bundle.main.resourceURL?.appendingPathComponent("bin/lame").path
        let lameCandidates = [bundled, "/opt/homebrew/bin/lame", "/usr/local/bin/lame"].compactMap { $0 }
        if let executable = lameCandidates.first(where: { FileManager.default.isExecutableFile(atPath:$0) }) {
            let process = Process(); process.executableURL = URL(fileURLWithPath:executable)
            var arguments = ["--silent"]
            if let label {
                var environment = ProcessInfo.processInfo.environment
                environment["LC_ALL"] = "en_US.UTF-8"
                process.environment = environment
                arguments += ["--id3v2-only","--id3v2-utf16","--tt",label.title,"--ta","EuroTalk","--tl",label.mp3Album,"--tn",String(label.number)]
            }
            process.arguments = arguments + [source.path,output.path]
            let diagnostics = Pipe(); process.standardError = diagnostics
            try process.run(); process.waitUntilExit()
            if process.terminationStatus == 0 { return }
        }
        let process = Process()
        process.executableURL = URL(fileURLWithPath:"/usr/bin/afconvert")
        process.arguments = ["-f","MPG3","-d",".mp3",source.path,output.path]
        let diagnostics = Pipe(); process.standardError = diagnostics
        try process.run(); process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            let message = String(data:diagnostics.fileHandleForReading.readDataToEndOfFile(),encoding:.utf8) ?? "MP3 conversion failed"
            throw NSError(domain:"EuroTalk",code:52,userInfo:[NSLocalizedDescriptionKey:message])
        }
    }
}

extension CourseView {
    func checkSpeechCues() throws {
        // Exercise every lesson, including the three cards absent from export.
        var stems = food.keys.map { "fd" + $0 }
        for topic in practice.values {
            guard let prefix = topic["prefix"] as? String, let ids = topic["order"] as? [Int] else {
                throw NSError(domain:"SpeechCue",code:4)
            }
            stems += ids.map { prefix + String($0) }
        }
        guard Set(stems).count == 275 else { throw NSError(domain:"SpeechCue",code:3) }
        // Numbers uses SC for standalone Listen, NU for the numbered catalog.
        stems = Array(Set(stems + (0...20).map { "sc" + String($0) })).sorted()
        for key in ["m1","f1","m2","f2"] {
            let voice = String(key.prefix(1))
            guard let actor = actors[key], let cue = actor.cues["Speak"] else {
                throw NSError(domain:"SpeechCue",code:1)
            }
            defer { actor.set("Idle") }
            let span = cue[1] - cue[0]
            var full = 0
            for stem in stems {
                let name = voice + stem + ".aif"
                let url = resources.appendingPathComponent("audio/" + name)
                let player = try AVAudioPlayer(contentsOf:url)
                actor.set("Speak", duration:player.duration, player:player)
                player.currentTime = player.duration / 3
                guard actor.currentFrameIndex == actor.frameIndex(elapsed:player.currentTime) else {
                    throw NSError(domain:"Paused speech "+key+" "+name,code:5)
                }
                let offset = span - min(span,player.duration)
                if player.duration >= span { full += 1 }
                guard abs(actor.start - cue[0] - offset) < 0.000001,
                      actor.frameIndex(elapsed:0) >= Int(cue[0]*actor.fps),
                      actor.frameIndex(elapsed:player.duration) == Int(cue[1]*actor.fps) else {
                    throw NSError(domain:name,code:2)
                }
            }
            print(key, stems.count, "speech cues checked,", full, "full-length cues")
        }
    }
}
