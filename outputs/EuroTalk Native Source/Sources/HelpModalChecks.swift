import AppKit

extension CourseView {
    func runHelpModalChecks() throws {
        gameTesting = true
        defer { gameGeneration += 1; gameTesting = false; closeOriginalHelp() }
        let originalSource = selectedSourceLanguage
        defer { selectedSourceLanguage = originalSource; sourceLanguageFiles.removeAll() }
        selectedSourceLanguage = 108; sourceLanguageFiles.removeAll()
        for page in 10...16 {
            guard helpContent(page:page) == nil else {
                throw NSError(domain:"HelpModalCheck",code:3,userInfo:[NSLocalizedDescriptionKey:"Missing source108 page \(page) must not become Russian"])
            }
        }
        guard helpContent(page:17) != nil else { throw NSError(domain:"HelpModalCheck",code:4) }
        selectedSourceLanguage = 7; sourceLanguageFiles.removeAll()
        guard helpContent(page:10) != nil else { throw NSError(domain:"HelpModalCheck",code:5) }
        show("TForm_FoodEasy")
        gameGeneration += 1
        let question = gameQuestion, score = gameScore
        showHelp()
        guard let panel = helpPanel, let screen = window?.screen ?? NSScreen.main else {
            throw NSError(domain:"HelpModalCheck",code:1)
        }
        var error: String?
        var checked = false
        var animationCallbackRan = false
        DispatchQueue.main.asyncAfter(deadline:.now()+0.05) { animationCallbackRan = true }
        let closeTimer = Timer(timeInterval:0.15,repeats:false) { _ in
            if NSApp.modalWindow !== panel || panel.sheetParent != nil {
                error = "Help must be a separate modal window"
            } else if abs(panel.frame.midX-screen.frame.midX)>1 || abs(panel.frame.midY-screen.frame.midY)>1 || panel.frame.size != NSSize(width:455,height:381) {
                error = "Original screen-centred 455x381 geometry"
            }
            guard let close = panel.contentView?.subviews.first as? OriginalStripButton else {
                error = "Missing original close button"; self.closeOriginalHelp(); checked = true; return
            }
            close.performClick(nil)
            checked = true
        }
        RunLoop.main.add(closeTimer, forMode: .modalPanel)
        let deadline = Date().addingTimeInterval(3)
        while !checked && Date() < deadline {
            RunLoop.current.run(until:Date().addingTimeInterval(0.02))
        }
        guard checked, animationCallbackRan, error == nil, helpPanel == nil, NSApp.modalWindow == nil,
              gameQuestion == question, gameScore == score, self.screen == "TForm_FoodEasy" else {
            throw NSError(domain:"HelpModalCheck",code:2,userInfo:[NSLocalizedDescriptionKey:error ?? "Help close changed game or left modality active"])
        }
        for topic in sections where topic != "Quiz" {
            section = topic; show("TForm_\(topic)Practice")
            if topic == "Food" { selectFood(1) }
            else { selectPractice(0) }
            sequential = true
            let playing = audio, generation = audioGeneration
            guard playing?.isPlaying == true else { throw NSError(domain:"HelpModalCheck",code:6) }
            showHelp()
            guard !sequential, helpPanel != nil, audio === playing,
                  audioGeneration == generation, audio?.isPlaying == true else {
                throw NSError(domain:"HelpModalCheck",code:7,userInfo:[NSLocalizedDescriptionKey:"Practice help stops sequence without interrupting audio: \(topic)"])
            }
            closeOriginalHelp(); stopCourseAudio()
        }
        print("Help modal checks passed: actual modal loop, original screen-centred geometry, close button preserved course state, and no Russian substitution for seven missing source108 help pages; nine practice sections stop auto-advance while preserving live audio.")
    }
}
