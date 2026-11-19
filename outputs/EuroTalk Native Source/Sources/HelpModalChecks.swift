import AppKit

extension CourseView {
    func runHelpModalChecks() throws {
        gameTesting = true
        defer { gameGeneration += 1; gameTesting = false; closeOriginalHelp() }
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
        print("Help modal checks passed: actual modal loop, original screen-centred geometry, close button and preserved course state.")
    }
}
