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

extension CourseView {
    func checkHelpPages() throws {
        let saved = selectedSourceLanguage
        defer { selectedSourceLanguage = saved; sourceLanguageFiles.removeAll() }
        var decoded = 0, missing = 0, unusual = 0
        for id in installedSourceIDs {
            selectedSourceLanguage = id
            sourceLanguageFiles.removeAll()
            let folder = resources.appendingPathComponent("Original Disc Data/data/sources/\(id)source")
            guard let files = FileManager.default.enumerator(at:folder,includingPropertiesForKeys:nil) else {
                throw NSError(domain:"MissingSourceFolder",code:id)
            }
            var originals = [String:URL]()
            for case let file as URL in files where file.deletingLastPathComponent().lastPathComponent.lowercased() == "help" {
                originals[file.lastPathComponent.lowercased()] = file
            }
            for page in 1...39 {
                try autoreleasepool {
                    let name = "help\(page).png"
                    let image = helpContent(page:page)
                    guard let path = originals[name] else {
                        guard image == nil, id == 108, (10...16).contains(page) else { throw NSError(domain:"UnexpectedHelp-\(id)",code:page) }
                        missing += 1
                        return
                    }
                    guard let image, let original = NSBitmapImageRep(data:try Data(contentsOf:path)),
                          OriginalHelpView.contentFrame(image) == NSRect(x:61,y:71,width:original.pixelsWide,height:original.pixelsHigh),
                          image.cgImage(forProposedRect:nil,context:nil,hints:nil) != nil else {
                        throw NSError(domain:"HelpPage-\(id)",code:page)
                    }
                    if original.pixelsWide != 334 || original.pixelsHigh != 251 { unusual += 1 }
                    decoded += 1
                }
            }
            images = images.filter { !$0.key.hasPrefix("localized:\(id):") }
        }
        guard installedSourceIDs.count == 110, decoded == 4283, missing == 7, unusual == 6 else {
            throw NSError(domain:"HelpPageCoverage",code:decoded)
        }
        print("Help pages:",installedSourceIDs.count,"languages,",decoded,"decoded,",missing,"absent on disc,",unusual,"nonstandard dimensions")
    }
}

extension CourseView {
    func checkHelpRoutes() throws {
        guard diagnosticLaunch && playbackVolume == 0 else { throw NSError(domain:"HelpRoutes",code:1) }
        selectedSourceLanguage = 7
        sourceLanguageFiles.removeAll()
        gameTesting = true
        let canvas = NSImage(size:bounds.size)
        var count = 0
        func verify(_ form:String,_ page:Int) throws {
            show("TForm_"+form)
            canvas.lockFocusFlipped(true)
            displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
            canvas.unlockFocus()
            guard let (button,frame) = hitRegions.first(where:{ $0.0.string("OnClick").hasSuffix("HelpClick") }),
                  canActivate(button),
                  hitRegions.reversed().first(where:{ $0.1.contains(NSPoint(x:frame.midX,y:frame.midY)) && canActivate($0.0) })?.0 === button
            else { throw NSError(domain:"HelpButton-"+form,code:page) }
            activate(button)
            guard let view = helpPanel?.contentView as? OriginalHelpView,
                  let expected = helpContent(page:page)?.tiffRepresentation,
                  view.content.tiffRepresentation == expected else {
                throw NSError(domain:"HelpContent-"+form,code:page)
            }
            closeOriginalHelp()
            stopCourseAudio()
            count += 1
        }
        let topics = ["Words","Food","Colours","Phrases","Body","Numbers","Time","Shopping","Countries"]
        for (index,topic) in topics.enumerated() {
            section = topic
            try verify(topic+"Menu",3)
            try verify(topic+"Practice",10+index)
            let game = topic == "Phrases" ? "Words" : topic
            try verify(game+"Easy",[19,21,23,25,27,28,30,32,33][index])
            try verify(game+"Hard",[20,22,24,26,22,29,30,22,34][index])
            try verify("Speak",6)
        }
        for (form,page) in [("Start",1),("StartNew",1),("ChooseName",2),("Menu",4),
                            ("QuizMenu",7),("QuizEasy",8),("QuizHard",9),("NewUser",35),
                            ("Language",36),("Records",39)] {
            try verify(form,page)
        }
        for records in [false,true] {
            typeNameFromRecords = records
            try verify("TypeName",records ? 38 : 37)
        }
        print("Help panel routing passed for",count,"screen and topic combinations")
    }
}
