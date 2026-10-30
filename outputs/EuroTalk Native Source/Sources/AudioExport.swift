import AppKit
import AVFoundation

extension CourseView {
    // TForm_iPod in the original wrote a male target-language recording for every
    // lesson item. The native replacement uses the system AAC encoder and writes
    // the same original recordings into a Finder-visible course folder.
    func exportCourseAudio(revealInFinder: Bool) {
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
                    let file = String(format:"%03d %@ %02d.m4a",index+1,track.section,track.id)
                    let output = destination.appendingPathComponent(file)
                    try? FileManager.default.removeItem(at:output)
                    try self.exportAudio(track.source,to:output)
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
                    self.notice("Экспортировано (tracks.count) исходных финских записей в «Музыка/EuroTalk Finnish Audio». Формат M4A поддерживается приложением «Музыка» и современными устройствами Apple.")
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

    private func exportAudio(_ source:URL,to output:URL) throws {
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
}
