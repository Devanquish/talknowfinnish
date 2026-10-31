import AppKit
import AVFoundation

extension CourseView {
    // TForm_iPod in the original wrote a male target-language recording for every
    // lesson item.  Its MP3 button produces actual MPEG Layer 3 files; the
    // iTunes path is retained as M4A for current macOS Music compatibility.
    func exportCourseAudio(asMP3: Bool, revealInFinder: Bool) {
        guard !audioExporting else { return }
        let music = FileManager.default.urls(for:.musicDirectory,in:.userDomainMask).first
            ?? FileManager.default.urls(for:.desktopDirectory,in:.userDomainMask).first!
        let destination = music.appendingPathComponent("EuroTalk Finnish Audio",isDirectory:true)
        let tracks = exportTracks()
        guard !tracks.isEmpty else { notice("Не найдены записи курса для экспорта."); return }
        audioExporting = true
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
                    try? FileManager.default.removeItem(at:output)
                    if asMP3 { try self.exportMP3(track.source,to:output) }
                    else { try self.exportM4A(track.source,to:output) }
                    DispatchQueue.main.async {
                        self.audioExportProgress = Double(index+1) / Double(tracks.count)
                        self.needsDisplay = true
                    }
                }
                DispatchQueue.main.async {
                    self.audioExporting = false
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
                    self.root.find("DIBBS_MP3")?.properties["Enabled"] = true
                    self.root.find("DIBBS_iTunes")?.properties["Enabled"] = true
                    self.needsDisplay = true
                    self.notice("Не удалось экспортировать записи: \(error.localizedDescription)")
                }
            }
        }
    }

    private func exportTracks() -> [(section:String,id:Int,source:URL)] {
        let ordered = ["Words", "Food", "Colours", "Phrases", "Body", "Numbers", "Time", "Shopping", "Countries"]
        return ordered.flatMap { section in
            guard let values = practice[section], let prefix = values["prefix"] as? String,
                  let order = values["order"] as? [Int] else { return [(section:String,id:Int,source:URL)]() }
            return order.compactMap { id in
                let source = resources.appendingPathComponent("audio/m\(prefix)\(id).aif")
                return FileManager.default.fileExists(atPath:source.path) ? (section,id,source) : nil
            }
        }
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
