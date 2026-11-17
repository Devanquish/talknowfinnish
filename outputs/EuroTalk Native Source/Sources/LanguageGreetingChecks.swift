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
        for id in [2,7] {
            for hour in [9,14,20] {
                let date = Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 17, hour: hour))!
                guard let url = sourceGreetingURL(for: id, at: date) else {
                    throw NSError(domain: "LanguageGreetingCheck", code: 2)
                }
                try require(url.lastPathComponent.hasPrefix("\(id)g"), "Selected-language recording")
                let player = try AVAudioPlayer(contentsOf: url)
                try require(player.duration > 0, "Original greeting must decode")
            }
        }
        try require(sourceGreetingURL(for: 999999) == nil, "Absent greeting must not fall back to Russian")
        selectSourceLanguage(2)
        show("TForm_Language")
        languageScrollRow = installedSourceIDs.firstIndex(of: 7)!
        lastClickPoint = NSPoint(x: 400, y: 405)
        selectLanguageRow()
        try require(selectedSourceLanguage == 7 && audio?.url == sourceGreetingURL(for: 7),
                    "Selecting a new row prepares its original greeting")
        let firstPlayer = audio
        selectLanguageRow()
        try require(audio === firstPlayer, "Repeated selection must not restart greeting")
        show("TForm_Menu")
        try require(audio == nil, "Leaving the chooser stops its greeting")
        print("Language greeting checks passed: noon/evening boundaries, six original recordings, selection, repeat guard, missing-file silence and navigation cancellation. Physical playback was not exercised.")
    }
}
