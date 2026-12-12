import AppKit
import AVFoundation

extension CourseView {
    var installedSourceIDs: [Int] {
        let path = resources.appendingPathComponent("Original Disc Data/data/sources/sources.TXT")
        guard let data = try? String(contentsOf:path,encoding:.utf8) else { return [7] }
        return data.split(whereSeparator: { $0.isWhitespace }).compactMap { Int($0) }
    }
    func configureLanguageList() {
        let selected = installedSourceIDs.firstIndex(of:selectedSourceLanguage) ?? 0
        root.find("DIBI_Cursor")?.properties["Visible"] = selected >= languageScrollRow && selected < languageScrollRow + 7
        root.find("DIBI_Cursor")?.properties["Top"] = 392 + (selected-languageScrollRow)*30
        needsDisplay = true
    }
    func revealSelectedLanguage() {
        let selected = installedSourceIDs.firstIndex(of:selectedSourceLanguage) ?? 0
        if selected < languageScrollRow || selected >= languageScrollRow+7 {
            languageScrollRow = min(selected,max(0,installedSourceIDs.count-7))
        }
        configureLanguageList()
    }
    func scrollLanguages(by direction:Int) {
        languageScrollRow = min(max(0,languageScrollRow+direction),max(0,installedSourceIDs.count-7))
        configureLanguageList()
    }
    func beginLanguageScroll(_ direction:Int) {
        languageScrollDirection = direction; languageScrollSerial += 1
        let serial = languageScrollSerial
        scrollLanguages(by:direction)
        func repeatScroll(after delay:Double) {
            DispatchQueue.main.asyncAfter(deadline:.now()+delay) { [weak self] in
                guard let self, self.screen == "TForm_Language",
                      self.languageScrollSerial == serial, self.languageScrollDirection == direction else { return }
                self.scrollLanguages(by:direction)
                repeatScroll(after:0.10)
            }
        }
        repeatScroll(after:0.40)
    }
    func endLanguageScroll() {
        languageScrollDirection = 0; languageScrollSerial += 1
    }
    func renderInstalledLanguage() {
        // Original flags bitmap includes the language names.
    }
    func sourceInstructionAudio(_ name:String) -> URL? {
        guard name.hasPrefix("7") else {
            return resources.appendingPathComponent("audio/" + name)
        }
        let localized = String(selectedSourceLanguage) + name.dropFirst()
        return sourceRecording(id:selectedSourceLanguage, stem:(localized as NSString).deletingPathExtension)
    }
    private func sourceRecording(id:Int, stem:String) -> URL? {
        // Windows looks up filenames without regard to case. Disc 102 uses
        // 102GM.mp3 and 102Help1.mp3 even on case-sensitive Mac volumes.
        let folder = resources.appendingPathComponent("Original Disc Data/data/sources/\(id)source/general/aif")
        guard let files = try? FileManager.default.contentsOfDirectory(at:folder,includingPropertiesForKeys:nil) else { return nil }
        // 0050daa8 / 00507d9c: prefer AIFF, then MP3, otherwise silence.
        for ext in ["aif","mp3"] {
            let filename = stem + "." + ext
            if let file = files.first(where:{ $0.lastPathComponent.caseInsensitiveCompare(filename) == .orderedSame }) {
                return file
            }
        }
        return nil
    }
    func selectLanguageRow() {
        guard lastClickPoint.y >= 392, lastClickPoint.y < 605 else { return }
        let row = languageScrollRow + Int((lastClickPoint.y - 392) / 30)
        guard installedSourceIDs.indices.contains(row) else { return }
        let previous = selectedSourceLanguage
        selectSourceLanguage(installedSourceIDs[row])
        if selectedSourceLanguage != previous { playLanguageGreeting() }
    }
    static func greetingSuffix(secondsSinceMidnight: Int) -> String {
        // FUN_005073ac compares local Time with Single constants 0.5/0.75.
        secondsSinceMidnight < 12*3600 ? "m" : (secondsSinceMidnight < 18*3600 ? "a" : "e")
    }
    func sourceGreetingURL(for id: Int, at date: Date = Date()) -> URL? {
        let parts = Calendar.current.dateComponents([.hour, .minute, .second], from: date)
        let seconds = (parts.hour ?? 0)*3600 + (parts.minute ?? 0)*60 + (parts.second ?? 0)
        let stem = "\(id)g" + Self.greetingSuffix(secondsSinceMidnight: seconds)
        return sourceRecording(id:id,stem:stem)
    }
    func playLanguageGreeting() {
        stopCourseAudio()
        guard let url = sourceGreetingURL(for: selectedSourceLanguage),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        audio = player; player.volume = courseVolume; player.delegate = self
        if !diagnosticLaunch { _ = player.play() }
    }
    func selectSourceLanguage(_ id:Int) {
        guard id != selectedSourceLanguage else { return }
        let folder = resources.appendingPathComponent("Original Disc Data/data/sources/\(id)source")
        guard FileManager.default.fileExists(atPath:folder.path) else {
            notice("Sorry, this language is not available in this version."); return
        }
        stopPracticeAudio()
        selectedSourceLanguage = id
        coursePreferences.set(id,forKey:"SourceLanguageID")
        sourceLanguageFiles.removeAll()
        images = images.filter { !$0.key.hasPrefix("localized:") }
        configureLanguageList()
    }
    func localizedSourceImage(_ asset:[String:Any], fallback:NSImage?, allowMissingFallback: Bool = true) -> NSImage? {
        guard selectedSourceLanguage != 7, let source = asset["source"] as? String,
              source.hasPrefix("sources/7source/") else { return fallback }
        let relative = String(source.dropFirst("sources/7source/".count)).lowercased()
        let key = "localized:\(selectedSourceLanguage):" + (asset["file"] as? String ?? source)
        if let cached = images[key] { return cached }
        if sourceLanguageFiles.isEmpty {
            let folder = resources.appendingPathComponent("Original Disc Data/data/sources/\(selectedSourceLanguage)source")
            if let files = FileManager.default.enumerator(at:folder,includingPropertiesForKeys:nil) {
                for case let url as URL in files {
                    sourceLanguageFiles[String(url.path.dropFirst(folder.path.count+1)).lowercased()] = url
                }
            }
        }
        // Original 00548f00: missing localized learn13 uses default13 from
        // the target-text directory (00548094). This Finnish disc has no
        // targets/target13/TEXT directory, so its target text is 13source.
        let isCourseLabel = relative == "general/learn13.png"
        let url = sourceLanguageFiles[relative] ?? (isCourseLabel
            ? resources.appendingPathComponent("Original Disc Data/data/sources/13source/general/default13.png") : nil)
        guard let url = url, let image = NSImage(contentsOf:url),
              let cg = image.cgImage(forProposedRect:nil,context:nil,hints:nil) else {
            return allowMissingFallback && !isCourseLabel ? fallback : nil
        }
        func rgba(_ cg:CGImage) -> NSBitmapImageRep {
            let rep = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:cg.width,pixelsHigh:cg.height,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:cg.width*4,bitsPerPixel:32)!
            let context = CGContext(data:rep.bitmapData,width:cg.width,height:cg.height,bitsPerComponent:8,bytesPerRow:cg.width*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(cg,in:CGRect(x:0,y:0,width:cg.width,height:cg.height))
            return rep
        }
        let bitmap = rgba(cg)
        // Preserve the prepared asset's original colour-key transparency.
        if let original = fallback?.cgImage(forProposedRect:nil,context:nil,hints:nil) {
            let template = rgba(original)
            if template.colorAt(x:0,y:template.pixelsHigh-1)?.alphaComponent == 0,
               let mask = bitmap.colorAt(x:0,y:bitmap.pixelsHigh-1) {
                for y in 0..<bitmap.pixelsHigh {
                    for x in 0..<bitmap.pixelsWide where bitmap.colorAt(x:x,y:y) == mask {
                        bitmap.setColor(NSColor(deviceRed:0,green:0,blue:0,alpha:0),atX:x,y:y)
                    }
                }
            }
        }
        let result = NSImage(size:NSSize(width:cg.width,height:cg.height))
        result.addRepresentation(bitmap); images[key] = result
        return result
    }
}
