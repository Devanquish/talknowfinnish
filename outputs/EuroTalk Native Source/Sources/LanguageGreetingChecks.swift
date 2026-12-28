import AppKit
import AVFoundation

extension CourseView {
    func runLanguageGreetingChecks() throws {
        func require(_ condition: Bool, _ message: String) throws {
            if !condition { throw NSError(domain: "LanguageGreetingCheck", code: 1,
                userInfo: [NSLocalizedDescriptionKey: message]) }
        }
        for (seconds, suffix) in [(0,"m"),(43199,"m"),(43200,"a"),(64799,"a"),(64800,"e"),(86399,"e")] {
            try require(Self.greetingSuffix(secondsSinceMidnight: seconds) == suffix, "Original greeting time boundary")
        }
        for id in installedSourceIDs {
            for (seconds,expected) in [(0,"gm"),(43199,"gm"),(43200,"ga"),(64799,"ga"),(64800,"ge"),(86399,"ge")] {
                let hour = seconds / 3600
                let date = Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 17, hour: hour, minute: seconds/60%60, second: seconds%60))!
                guard let url = sourceGreetingURL(for: id, at: date) else {
                    throw NSError(domain: "LanguageGreetingCheck", code: 2)
                }
                try require(url.deletingPathExtension().lastPathComponent.lowercased() == "\(id)"+expected, "Wrong greeting for \(id) at second \(seconds)")
                let player = try AVAudioPlayer(contentsOf: url)
                try require(player.duration > 0, "Original greeting must decode")
            }
        }
        try require(sourceGreetingURL(for: 999999) == nil, "Absent greeting must not fall back to Russian")
        selectSourceLanguage(2)
        show("TForm_Language")
        scrollLanguages(by: installedSourceIDs.firstIndex(of: 7)! - languageScrollRow)
        lastClickPoint = NSPoint(x: 400, y: 405)
        selectLanguageRow()
        try require(selectedSourceLanguage == 7 && audio?.url == sourceGreetingURL(for: 7),
                    "Selecting a new row prepares its original greeting")
        let firstPlayer = audio
        selectLanguageRow()
        try require(audio === firstPlayer, "Repeated selection must not restart greeting")
        // The chooser only prepares players in diagnostics. Start the selected
        // player at zero volume so switching rows must stop an active greeting.
        try require(playbackVolume == 0 && firstPlayer?.volume == 0 && firstPlayer?.play() == true,
                    "Muted greeting must start")
        for id in [2,102,7] {
            let previous = audio
            scrollLanguages(by:installedSourceIDs.firstIndex(of:id)! - languageScrollRow)
            lastClickPoint = NSPoint(x:410,y:CGFloat(407+30*(installedSourceIDs.firstIndex(of:id)!-languageScrollRow)))
            selectLanguageRow()
            try require(previous?.isPlaying == false && previous?.delegate == nil &&
                        selectedSourceLanguage == id && audio?.url == sourceGreetingURL(for:id) &&
                        audio?.volume == 0 && audio?.play() == true,"Switching live greeting for \(id)")
            let current = audio
            selectLanguageRow()
            try require(audio === current && current?.isPlaying == true,"Reselection interrupted greeting")
        }
        let finalGreeting = audio
        show("TForm_Menu")
        try require(finalGreeting?.isPlaying == false,"Greeting left running after menu exit")
        try require(audio == nil, "Leaving the chooser stops its greeting")
        for id in installedSourceIDs {
            selectSourceLanguage(id)
            for suffix in ["help1","help2","help3","wdone"] {
                if id == 153 && suffix == "help2" { continue }
                guard let url = sourceInstructionAudio("7\(suffix).mp3") else {
                    throw NSError(domain:"LanguageGreetingCheck",code:3)
                }
                try require(url.lastPathComponent.lowercased() == "\(id)\(suffix).mp3", "Instruction belongs to selected language")
                let player = try AVAudioPlayer(contentsOf:url)
                try require(player.duration > 0,"Original instruction decodes")
            }
        }
        selectSourceLanguage(102)
        try require(sourceInstructionAudio("7help1.mp3")?.lastPathComponent == "102Help1.mp3", "Preserve actual mixed-case file name")
        selectSourceLanguage(60)
        for number in 1...3 {
            try require(sourceInstructionAudio("7help\(number).mp3") == nil,"Missing instructions must not use Russian")
        }
        stopCourseAudio()
        var continued = false
        audioQueue = ["7help1.mp3","7help2.mp3"]
        audioCompletion = { continued = true }
        playNextAudio()
        try require(audio == nil && audioQueue.isEmpty && continued,"Silent missing instructions still complete their queue")
        selectSourceLanguage(153)
        try require(sourceInstructionAudio("7help2.mp3") == nil && sourceInstructionAudio("7help3.mp3") != nil,
                    "Missing instruction does not suppress other available recordings")
        selectSourceLanguage(7)
        print("Instruction checks passed: instructions and praise checked for all installed languages; absent language 60 and partial language 153 remain silent without Russian fallback.")
        print("Language greeting checks passed: noon/evening boundaries, all installed greeting files, selection, repeat guard, missing-file silence and navigation cancellation. Physical playback was not exercised.")
    }
}
