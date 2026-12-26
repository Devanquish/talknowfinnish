import AppKit
import AVFoundation

extension CourseView {
    var installedSourceIDs: [Int] {
        let path = resources.appendingPathComponent("Original Disc Data/data/sources/sources.TXT")
        guard let data = try? String(contentsOf:path,encoding:.utf8) else { return [7] }
        return data.split(whereSeparator: { $0.isWhitespace }).compactMap { Int($0) }
    }
    private func positionLanguageList(_ pixels:Int, selected:Int) {
        languagePixelOffset = pixels
        let top = 392 + selected*30 - pixels
        let cursor = root.find("DIBI_Cursor")
        cursor?.properties["Visible"] = selected >= 0 && top < 605 && top+30 > 392
        cursor?.properties["Top"] = top
        needsDisplay = true
    }

    func configureLanguageList() {
        root.find("DIBI_Label")?.properties["Visible"] = true
        let ids = installedSourceIDs
        root.find("DIBBS_Up")?.properties["Enabled"] = languageScrollRow > 0
        root.find("DIBBS_Down")?.properties["Enabled"] = languageScrollRow + 7 < ids.count
        positionLanguageList(languageScrollRow*30,selected:ids.firstIndex(of:selectedSourceLanguage) ?? -1)
    }

    func revealSelectedLanguage() {
        // FormCreate 00506ca8 starts at the selected row unless fewer than
        // seven rows remain. Do not retain the last viewport on re-entry.
        let ids = installedSourceIDs
        languageScrollRow = min(ids.firstIndex(of:selectedSourceLanguage) ?? 0,max(0,ids.count-7))
        configureLanguageList()
    }

    func scrollLanguages(by direction:Int) {
        languageMotionSerial += 1
        languageScrollRow = min(max(0,languageScrollRow+direction),max(0,installedSourceIDs.count-7))
        configureLanguageList()
    }

    func beginLanguageScroll(_ direction:Int) {
        languageScrollDirection = direction
        languageScrollSerial += 1
        let hold = languageScrollSerial
        let ids = installedSourceIDs
        // 00507184 reduces each 400 ms step by 100 ms down to 100 ms.
        // MouseUp ends repetition but allows the current step to finish.
        func step(_ milliseconds:Int) {
            let from = languagePixelOffset
            let previous = languageScrollRow
            scrollLanguages(by:direction)
            guard previous != languageScrollRow else { return }
            let motion = languageMotionSerial
            let target = languageScrollRow*30
            let selected = ids.firstIndex(of:selectedSourceLanguage) ?? -1
            let start = ProcessInfo.processInfo.systemUptime
            func tick() {
                guard screen == "TForm_Language", languageMotionSerial == motion else { return }
                let elapsed = ProcessInfo.processInfo.systemUptime - start
                let t = min(1,elapsed*1000/Double(milliseconds))
                positionLanguageList(from+Int((Double(target-from)*t).rounded()),selected:selected)
                if t < 1 {
                    DispatchQueue.main.asyncAfter(deadline:.now()+0.015) { tick() }
                } else if hold == languageScrollSerial && languageScrollDirection == direction {
                    step(max(100,milliseconds-100))
                }
            }
            tick()
        }
        step(400)
    }

    func endLanguageScroll() {
        languageScrollDirection = 0; languageScrollSerial += 1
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
        let row = Int(lastClickPoint.y - 392 + CGFloat(languagePixelOffset)) / 30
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
        audio = player; player.volume = playbackVolume; player.delegate = self
        if !diagnosticLaunch { _ = player.play() }
    }
    func selectSourceLanguage(_ id:Int) {
        guard id != selectedSourceLanguage else { return }
        let folder = resources.appendingPathComponent("Original Disc Data/data/sources/\(id)source")
        guard FileManager.default.fileExists(atPath:folder.path) else {
            notice("Sorry, this language is not available in this version."); return
        }
        stopPracticeAudio()
        languageMotionSerial += 1
        selectedSourceLanguage = id
        coursePreferences.set(id,forKey:"SourceLanguageID")
        sourceLanguageFiles.removeAll()
        images = images.filter { !$0.key.hasPrefix("localized:") }
        configureLanguageList()
    }
    func localizedSourceImage(_ asset:[String:Any], fallback:NSImage?, allowMissingFallback: Bool = true) -> NSImage? {
        // TalkNow keeps the target disc underneath the localized Learn label.
        if (asset["source"] as? String)?.lowercased() == "sources/7source/general/cdfront.png" {
            let key = "target:13:cdfront"
            if let cached = images[key] { return cached }
            let url = resources.appendingPathComponent("Original Disc Data/data/sources/13source/general/cdfront.png")
            guard let disc = NSImage(contentsOf:url) else { return fallback }
            images[key] = disc
            return disc
        }
        guard selectedSourceLanguage != 7, let source = asset["source"] as? String,
              source.hasPrefix("sources/7source/") else { return fallback }
        let relative = String(source.dropFirst("sources/7source/".count)).lowercased()
        let key = "localized:\(selectedSourceLanguage):" + (asset["file"] as? String ?? source)
        if let cached = images[key] { return cached }
        if sourceLanguageFiles.isEmpty {
            let folder = resources.appendingPathComponent("Original Disc Data/data/sources/\(selectedSourceLanguage)source").resolvingSymlinksInPath()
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
            // Both bitmaps use the packed, premultiplied RGBA layout above.
            // Compare the four bytes directly instead of creating NSColor
            // objects for every pixel of each word or full-size help page.
            if let originalBytes = template.bitmapData,
               originalBytes[(template.pixelsHigh-1)*template.bytesPerRow+3] == 0,
               let pixels = bitmap.bitmapData {
                let key = pixels.advanced(by:(bitmap.pixelsHigh-1)*bitmap.bytesPerRow)
                let r = key[0], g = key[1], b = key[2], a = key[3]
                for y in 0..<bitmap.pixelsHigh {
                    let row = pixels.advanced(by:y*bitmap.bytesPerRow)
                    for x in stride(from:0,to:bitmap.pixelsWide*4,by:4) {
                        if row[x] == r && row[x+1] == g && row[x+2] == b && row[x+3] == a {
                            row[x] = 0; row[x+1] = 0; row[x+2] = 0; row[x+3] = 0
                        }
                    }
                }
            }
        }
        let result = NSImage(size:NSSize(width:cg.width,height:cg.height))
        result.addRepresentation(bitmap); images[key] = result
        return result
    }
}
