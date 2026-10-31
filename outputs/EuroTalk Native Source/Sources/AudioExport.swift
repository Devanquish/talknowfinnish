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

extension CourseView {
    // TForm_iPod in the original wrote a male target-language recording for every
    // lesson item.  Its MP3 button produces actual MPEG Layer 3 files; the
    // iTunes path is retained as M4A for current macOS Music compatibility.
    func exportCourseAudio(asMP3: Bool, revealInFinder: Bool) {
        guard !audioExporting else { return }
        let music = FileManager.default.urls(for:.musicDirectory,in:.userDomainMask).first
            ?? FileManager.default.urls(for:.desktopDirectory,in:.userDomainMask).first!
        let destination = music.appendingPathComponent("EuroTalk Finnish Audio",isDirectory:true)
        let tracks: [(section:String,id:Int,source:URL)]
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
                    let file = String(format:"%03d %@ %02d.%@",index+1,track.section,track.id,asMP3 ? "mp3" : "m4a")
                    let output = destination.appendingPathComponent(file)
                    try self.exportRecording(track.source,to:output,asMP3:asMP3,cancellation:cancellation)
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
                    self.notice("Экспортировано \(tracks.count) исходных финских записей в «Музыка/EuroTalk Finnish Audio». Формат \(format).")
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

    func exportRecording(_ source:URL,to output:URL,asMP3:Bool,cancellation:AudioExportCancellation) throws {
        try cancellation.check()
        // Convert beside the destination, publishing only a completed file.
        let staging = output.deletingLastPathComponent().appendingPathComponent(".EuroTalk-" + UUID().uuidString + "." + output.pathExtension)
        defer { try? FileManager.default.removeItem(at:staging) }
        if asMP3 { try exportMP3(source,to:staging) }
        else { try exportM4A(source,to:staging) }
        try cancellation.check()
        if FileManager.default.fileExists(atPath:output.path) {
            _ = try FileManager.default.replaceItemAt(output,withItemAt:staging)
        } else { try FileManager.default.moveItem(at:staging,to:output) }
    }

    func exportTracks() throws -> [(section:String,id:Int,source:URL)] {
        let ordered = ["Words", "Food", "Colours", "Phrases", "Body", "Numbers", "Time", "Shopping", "Countries"]
        return try ordered.flatMap { section in
            let prefix:String
            let order:[Int]
            if section == "Food" { prefix = "fd"; order = food.keys.compactMap(Int.init).sorted() }
            else if let values = practice[section], let p = values["prefix"] as? String, let ids = values["order"] as? [Int] {
                prefix = p; order = ids
            } else {
                throw NSError(domain:"EuroTalk.Export",code:1,userInfo:[NSLocalizedDescriptionKey:"Missing course section: " + section])
            }
            return try order.map { id in
                let source = resources.appendingPathComponent("audio/m\(prefix)\(id).aif")
                guard FileManager.default.fileExists(atPath:source.path) else {
                    throw NSError(domain:"EuroTalk.Export",code:2,userInfo:[NSLocalizedDescriptionKey:"Missing recording: " + source.lastPathComponent])
                }
                return (section,id,source)
            }
        }
    }

    func runAudioExportChecks(to folder:URL) throws {
        let tracks = try exportTracks()
        guard tracks.count == 275, tracks.filter({ $0.section == "Food" }).count == 41,
              Set(tracks.map { $0.section }).count == 9, Set(tracks.map { $0.source }).count == tracks.count else {
            throw NSError(domain:"EuroTalk.ExportCheck",code:1)
        }
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        for section in ["Words","Food","Colours","Phrases","Body","Numbers","Time","Shopping","Countries"] {
            let track = tracks.first { $0.section == section }!
            for format in ["mp3","m4a"] {
                let output = folder.appendingPathComponent(section + "." + format)
                try exportRecording(track.source,to:output,asMP3:format == "mp3",cancellation:AudioExportCancellation())
                let player = try AVAudioPlayer(contentsOf:output)
                guard player.duration > 0 else { throw NSError(domain:"EuroTalk.ExportCheck",code:2) }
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
        print("Export checks passed: 275 tracks, 18 MP3/M4A samples decoded; cancellation and failed conversion preserve existing files.")
    }

    private func exportM4A(_ source:URL,to output:URL) throws {
        guard let export = AVAssetExportSession(asset:AVURLAsset(url:source),presetName:AVAssetExportPresetAppleM4A) else {
            throw NSError(domain:"EuroTalk",code:50,userInfo:[NSLocalizedDescriptionKey:"AAC encoder is unavailable"])
        }
        export.outputURL = output
        export.outputFileType = .m4a
        let completion = DispatchSemaphore(value:0)
        export.exportAsynchronously { completion.signal() }
        completion.wait()
        if export.status != .completed {
            throw export.error ?? NSError(domain:"EuroTalk",code:51,userInfo:[NSLocalizedDescriptionKey:"Audio conversion failed"])
        }
    }

    private func exportMP3(_ source: URL, to output: URL) throws {
        // Recent macOS builds list MPG3 in afconvert but reject it at runtime.
        // Prefer a native lame installation when present, retaining afconvert
        // as a fallback for older systems that still expose the encoder.
        let bundled = Bundle.main.resourceURL?.appendingPathComponent("bin/lame").path
        let lameCandidates = [bundled, "/opt/homebrew/bin/lame", "/usr/local/bin/lame"].compactMap { $0 }
        if let executable = lameCandidates.first(where: { FileManager.default.isExecutableFile(atPath:$0) }) {
            let process = Process(); process.executableURL = URL(fileURLWithPath:executable)
            process.arguments = ["--silent", source.path, output.path]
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
