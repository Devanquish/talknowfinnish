import AppKit

extension CourseView {
    func runGameExitChecks() throws {
        func require(_ value: Bool, _ message: String) throws {
            if !value { throw NSError(domain:"GameExitCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        gameTesting = true
        defer { gameGeneration += 1; gameTesting = false }
        var checked = 0
        for topic in sections {
            for mode in ["Easy","Hard"] {
                section = topic
                show("TForm_\(topic)Menu")
                if topic == "Quiz" { selectQuizMenuSide(mode == "Hard" ? 1 : 0) }
                let buttonName = topic == "Quiz" ? "DIBBS_\(mode)9" : "DIBBS_\(mode)"
                guard let enter = root.find(buttonName) else {
                    throw NSError(domain:"GameExitCheck",code:2,userInfo:[NSLocalizedDescriptionKey:buttonName+" in "+screen])
                }
                activate(enter)
                try require(isNativeGame,"Menu enters a game: \(topic) \(mode)")
                let game = screen
                let scoreKey = topic == "Quiz" ? "\(game)-0" :
                    (["Words","Phrases"].contains(topic) ? "\(game)-\(topic)" : game)
                gameScore = 3
                gameHasAnswered = true // Fixture represents an already answered game.
                var staleCallbackRan = false
                later(0) { staleCallbackRan = true }
                audioQueue = ["pending-question"]
                audioCompletion = { staleCallbackRan = true }
                guard let quit = root.find("DIBButton_Quit") else { throw NSError(domain:"GameExitCheck",code:3) }
                gameBusy = false // Fixture is at the original input state.
                activate(quit)
                try require(screen == game && gameShowingResult,"Answered game exits through its result")
                completeGameFinale()
                try require(screen == "TForm_\(topic)Menu","Original stop destination: \(game)")
                try require(currentLearner?.bestScores[scoreKey] == 3,"Result saved in the correct topic/mode: \(game)")
                try require(audio == nil && audioQueue.isEmpty && audioCompletion == nil,"Exit clears old narration")
                RunLoop.current.run(until:Date(timeIntervalSinceNow:0.01))
                try require(!staleCallbackRan,"Exited game cannot advance later")
                // Normal completion also routes automatically, including shared
                // Words/Phrases and Food/Body/Shopping forms.
                activate(root.find(buttonName)!)
                gameGeneration += 1
                gameHasAnswered = true; gameScore = 4
                finishHardGame()
                try require(screen == game,"Result is presented before completion")
                completeGameFinale()
                try require(screen == "TForm_\(topic)Menu" && gameFinaleFinished,"Finale returns to its own menu")
                try require(currentLearner?.bestScores[scoreKey] == 4,"Finale preserves its completed result")
                // Leave before answering with a real, muted two-file queue.
                // Simulate a completion already dispatched and another arriving
                // after the next form has replaced the player.
                activate(root.find(buttonName)!)
                gameGeneration += 1
                gameTesting = false
                var oldRan = false
                gameAudio(["mfw1.aif","ffw1.aif"]) { oldRan = true }
                guard let old = audio, old.isPlaying, old.volume == 0 else {
                    throw NSError(domain:"ExitAudio."+game,code:4)
                }
                audioPlayerDidFinishPlaying(old,successfully:true)
                navigateBack()
                try require(screen == "TForm_"+topic+"Menu" && !old.isPlaying && old.delegate == nil &&
                            audio == nil && audioQueue.isEmpty,"Escape during queued prompt "+game)
                try require(currentLearner?.bestScores[scoreKey] == 4,"Unanswered exit overwrote "+scoreKey)
                gameTesting = true
                let wipeDeadline = Date().addingTimeInterval(2)
                while menuWipe != nil && Date() < wipeDeadline {
                    RunLoop.current.run(until:Date().addingTimeInterval(0.01))
                }
                try require(menuWipe == nil,"Menu did not unlock after Escape "+game)
                let nextIndex = (sections.firstIndex(of:topic)! + (mode == "Hard" ? 1 : 0)) % sections.count
                let nextTopic = sections[nextIndex]
                if nextTopic != topic {
                    navigateBack()
                    try require(screen == "TForm_Menu","Return to main before "+nextTopic)
                    activate(root.find("DIBIS_Sect\(nextIndex+1)")!)
                    try require(screen == "TForm_"+nextTopic+"Menu","Switch to "+nextTopic)
                }
                if nextTopic == "Quiz" { selectQuizMenuSide(mode == "Hard" ? 1 : 0) }
                let nextButton = "DIBBS_"+mode+(nextTopic == "Quiz" ? "9" : "")
                activate(root.find(nextButton)!)
                let newGame = screen
                try require(isNativeGame && section == nextTopic && newGame.hasSuffix(mode),"New game "+nextTopic)
                gameGeneration += 1
                gameTesting = false
                var newRan = false
                gameAudio(["ffw2.aif","mfw2.aif"]) { newRan = true }
                guard let fresh = audio, fresh.isPlaying, fresh.volume == 0 else {
                    throw NSError(domain:"ReentryAudio."+game,code:5)
                }
                let serial = audioGeneration
                audioPlayerDidFinishPlaying(old,successfully:false)
                RunLoop.current.run(until:Date(timeIntervalSinceNow:0.03))
                try require(!oldRan && !newRan && fresh === audio && audioGeneration == serial &&
                            fresh.isPlaying && audioQueue == ["mfw2.aif"] && speakingVoice == "f" &&
                            screen == newGame && !gameHasAnswered,"Stale player changed new prompt "+game)
                navigateBack()
                try require(screen == "TForm_"+nextTopic+"Menu" && !fresh.isPlaying,"Return after replay "+game)
                gameTesting = true
                checked += 1
            }
        }
        print("Game exit checks passed: \(checked) menu/game/return routes, score destinations, muted reentry and stale player cancellation. Original transition timing remains unverified.")
    }
}

extension CourseView {
    func checkMenuWipe() throws {
        for topic in sections {
            for mode in ["Easy","Hard"] {
                section = topic
                gameTesting = true
                show("TForm_"+topic+"Menu")
                let button = "DIBBS_"+mode+(topic == "Quiz" ? "1" : "")
                if topic == "Quiz" { selectQuizMenuSide(mode == "Hard" ? 1 : 0) }
                guard let entry = root.find(button) else { throw NSError(domain:topic+button,code:1) }
                activate(entry)
                gameGeneration += 1
                gameTesting = false
                guard isNativeGame else { throw NSError(domain:topic+mode,code:2) }
                completeGameFinale()
                guard let wipe = menuWipe, screen == "TForm_"+topic+"Menu",
                      let next = root.find(button), !canActivate(next) else { throw NSError(domain:screen+button,code:3) }
                activate(next)
                let deadline = Date().addingTimeInterval(2)
                while menuWipe != nil && Date() < deadline {
                    RunLoop.current.run(until:Date().addingTimeInterval(0.005))
                }
                let duration = ProcessInfo.processInfo.systemUptime-wipe.start
                guard screen == "TForm_"+topic+"Menu", menuWipe == nil, duration >= 0.5,
                      duration < 0.75 else { throw NSError(domain:topic+mode,code:4) }
                print("Menu wipe",topic,mode,duration)
                fflush(stdout)
            }
        }
        try checkWipeMask(forward:false)
        try checkWipeMask(forward:true)
    }

    private func checkWipeMask(forward:Bool) throws {
        let size = NSSize(width:1024,height:768)
        let old = NSImage(size:size)
        old.lockFocusFlipped(true)
        NSColor.white.setFill(); NSRect(origin:.zero,size:size).fill()
        old.unlockFocus()
        let frame = NSImage(size:size)
        frame.lockFocusFlipped(true)
        NSRect(origin:.zero,size:size).fill(using:.clear)
        drawMenuWipe(old,elapsed:0.25,forward:forward)
        frame.unlockFocus()
        guard let data = frame.tiffRepresentation, let rep = NSBitmapImageRep(data:data) else { throw NSError(domain:"Wipe image",code:5) }
        for (x,expected) in [(0,1.0),(486,1),(512,0.5),(538,0),(1023,0)] {
            let value = rep.colorAt(x:x*rep.pixelsWide/1024,y:200)?.alphaComponent ?? -1
            guard abs(value-(forward ? 1-expected : expected))<0.06 else { throw NSError(domain:"Wipe pixel \(value)",code:x) }
        }
    }
}

extension CourseView {
    func checkLessonWipes() throws {
        func click(_ key:String) throws {
            guard let button = root.find(key), canActivate(button) else { throw NSError(domain:screen+" missing "+key,code:1) }
            activate(button)
        }
        var count = 0
        func wait(_ forward:Bool,_ destination:String) throws {
            guard let wipe = menuWipe, wipe.effect == (forward ? .right : .left), screen == destination else {
                throw NSError(domain:"Wipe to "+destination+" got "+screen,code:2)
            }
            while menuWipe != nil && ProcessInfo.processInfo.systemUptime-wipe.start < 2 {
                guard audio?.isPlaying != true else { throw NSError(domain:"Early sound "+screen,code:3) }
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            guard menuWipe == nil && screen == destination else { throw NSError(domain:"Wipe blocked "+screen,code:4) }
            count += 1
        }
        show("TForm_Menu")
        for (index,topic) in sections.enumerated() {
            try click("DIBIS_Sect\(index+1)")
            let menu = "TForm_"+topic+"Menu"
            try wait(true,menu)
            if topic != "Quiz" {
                for part in ["Practice","Speak"] {
                    try click("DIBBS_"+part)
                    try wait(true,part == "Speak" ? "TForm_Speak" : "TForm_"+topic+part)
                    navigateBack()
                    try wait(false,menu)
                }
            }
            for level in ["Easy","Hard"] {
                if topic == "Quiz" { selectQuizMenuSide(level == "Hard" ? 1 : 0) }
                try click("DIBBS_"+level+(topic == "Quiz" ? "1" : ""))
                try wait(true,"TForm_"+(topic == "Phrases" ? "Words" : topic)+level)
                navigateBack()
                try wait(false,menu)
            }
            navigateBack()
            try wait(false,"TForm_Menu")
            print("Lesson wipes",topic,count); fflush(stdout)
        }
    }
}

extension CourseView {
    func checkPanelTransitions() throws {
        func follow(_ button:String,_ destination:String,_ effect:MenuEffect) throws {
            guard let node = root.find(button), canActivate(node) else {
                throw NSError(domain:screen+" missing "+button,code:1)
            }
            activate(node)
            if destination == "TForm_Award", awardScalePlayer != nil {
                throw NSError(domain:"Award before reveal",code:11)
            }
            if ["TForm_TypeName","TForm_ChooseName"].contains(destination), nameEntry?.isHidden != true {
                throw NSError(domain:"Field before transition",code:8)
            }
            guard screen == destination, menuWipe?.effect == effect else {
                throw NSError(domain:"Panel route "+button+" got "+screen,code:2)
            }
            let deadline = Date().addingTimeInterval(2)
            while menuWipe != nil && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            guard menuWipe == nil && screen == destination else { throw NSError(domain:destination,code:3) }
            if ["TForm_TypeName","TForm_ChooseName"].contains(destination) {
                guard nameEntry?.isHidden == false else { throw NSError(domain:"Name remained hidden",code:6) }
            } else if nameEntry != nil { throw NSError(domain:"Stale field",code:7) }
            print("Panel",button,destination,effect); fflush(stdout)
        }
        if CommandLine.arguments.contains("--login-transition-test") {
            for (file,expected) in [("",MenuEffect.radial),("[Defaults]\r\nFancy=1",.radial),
                                    ("[defaults]\r\n FANCY = 0\r\n",.right),
                                    ("[Defaults]\nFancy=invalid",.radial),
                                    ("[Defaults]\n[Name]\nFancy=0",.radial)] {
                let setting = MenuEffect.introEffect(config:file)
                guard MenuEffect.panel(from:"TForm_NewUser",to:"TForm_Menu",intro:setting) == expected,
                      MenuEffect.panel(from:"TForm_ChooseName",to:"TForm_Menu",intro:setting) == .right else {
                    throw NSError(domain:"Disc intro setting",code:20)
                }
            }
            try follow("DIBBS_Start","TForm_TypeName",.right)
            try follow("DIBBS_Exit","TForm_StartNew",.left)
            try follow("DIBBS_Start","TForm_TypeName",.right)
            nameEntry?.stringValue = "Ученица Ää"
            controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:nameEntry))
            try follow("DIBBS_Button","TForm_NewUser",.right)
            guard let help = root.find("DIBBS_Help") else { throw NSError(domain:"Intro help",code:13) }
            activate(help)
            (helpPanel?.contentView?.subviews.first as? OriginalStripButton)?.performClick(nil)
            guard let reveal = menuWipe, reveal.effect == introEffect,
                  let exitButton = root.find("DIBBS_Exit"), !canActivate(exitButton) else {
                throw NSError(domain:"Intro reveal missing or interactive",code:16)
            }
            while menuWipe != nil && ProcessInfo.processInfo.systemUptime-reveal.start < 3 {
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            let elapsed = ProcessInfo.processInfo.systemUptime-reveal.start
            guard elapsed >= introEffect.duration, menuWipe == nil, canActivate(exitButton) else {
                throw NSError(domain:"Intro reveal duration",code:17)
            }
            print("Intro reveal",introEffect,elapsed)
            guard screen == "TForm_Menu", currentLearner?.sessions == 1 else {
                throw NSError(domain:"First login",code:14)
            }
            try follow("DIBBS_Exit","TForm_StartNew",.left)
            try follow("DIBBS_Start","TForm_ChooseName",.right)
            try follow("DIBBS_Exit","TForm_StartNew",.left)
            try follow("DIBBS_Start","TForm_ChooseName",.right)
            try follow("DIBBS_Button","TForm_Menu",.right)
            guard learnerProfiles.count == 1, currentLearner?.name == "Ученица Ää", currentLearner?.sessions == 2 else {
                throw NSError(domain:"Returning login",code:15)
            }
            return
        }
        try follow("DIBBS_ChangeLang","TForm_Language",.outward)
        try follow("DIBBS_Exit","TForm_StartNew",.inward)
        try follow("DIBBS_Records","TForm_Records",.outward)
        try follow("DIBBS_Create","TForm_TypeName",.blend)
        try follow("DIBBS_Exit","TForm_Records",.blend)
        guard learnerProfiles.isEmpty else { throw NSError(domain:"Cancelled profile",code:9) }
        try follow("DIBBS_Create","TForm_TypeName",.blend)
        nameEntry?.stringValue = "Ученица Ää"
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:nameEntry))
        try follow("DIBBS_Button","TForm_Records",.blend)
        guard currentLearner?.name == "Ученица Ää", currentLearner?.sessions == 0 else {
            throw NSError(domain:"Saved profile",code:10)
        }
        try follow("DIBBS_Flag","TForm_Language",.blend)
        try follow("DIBBS_Exit","TForm_Records",.blend)
        try follow("DIBBS_Exit","TForm_StartNew",.inward)
        show("TForm_Menu")
        for (button,destination) in [("DIBBS_Language","TForm_Language"),("DIBBS_Actor","TForm_Actor")] {
            try follow(button,destination,.blend)
            try follow("DIBBS_Exit","TForm_Menu",.blend)
        }
        try follow("DIBBS_Award","TForm_Award",.outward)
        guard awardScalePlayer?.volume == 0 else { throw NSError(domain:"No muted award after reveal",code:12) }
        try follow("DIBBS_Exit","TForm_Menu",.inward)
        let size = NSSize(width:1024,height:768)
        let old = NSImage(size:size)
        old.lockFocusFlipped(true)
        NSColor.white.setFill(); NSRect(origin:.zero,size:size).fill()
        old.unlockFocus()
        for effect in [MenuEffect.inward,.outward,.blend] {
            let frame = NSImage(size:size)
            frame.lockFocusFlipped(true)
            NSRect(origin:.zero,size:size).fill(using:.clear)
            drawTransition(old,elapsed:0.25,effect:effect)
            frame.unlockFocus()
            guard let data = frame.tiffRepresentation, let rep = NSBitmapImageRep(data:data) else { throw NSError(domain:"Panel image",code:4) }
            for (x,y) in [(255,384),(256,384),(767,384),(768,384),(512,191),(512,192),(512,575),(512,576)] {
                let inside = (256..<768).contains(x) && (192..<576).contains(y)
                let expected:CGFloat = effect == .blend ? 0.5 : (inside == (effect == .inward) ? 1 : 0)
                let alpha = rep.colorAt(x:x*rep.pixelsWide/1024,y:y*rep.pixelsHigh/768)?.alphaComponent ?? -1
                guard abs(alpha-expected)<0.01 else { throw NSError(domain:"Panel mask \(effect) \(x) \(y) \(alpha)",code:5) }
            }
        }
        // At one second the boundary crosses the top at 64 and 960.
        // At 1.5 s it meets the sides at 160 and 608.
        for (elapsed,points) in [(0.0,[(512,16,1)]),
                                 (1.0,[(512,16,0),(512,752,0),(32,16,1),(992,752,1),(16,384,1)]),
                                 (1.5,[(8,128,0),(8,192,1),(1016,640,0),(1016,576,1)]),
                                 (2.0,[(16,384,0)])] {
            let frame = NSImage(size:size)
            frame.lockFocusFlipped(true)
            NSRect(origin:.zero,size:size).fill(using:.clear)
            drawTransition(old,elapsed:elapsed,effect:.radial)
            frame.unlockFocus()
            guard let data = frame.tiffRepresentation, let rep = NSBitmapImageRep(data:data) else {
                throw NSError(domain:"Intro mask image",code:18)
            }
            for (x,y,expected) in points {
                let alpha = rep.colorAt(x:x*rep.pixelsWide/1024,y:y*rep.pixelsHigh/768)?.alphaComponent
                guard alpha == CGFloat(expected) else { throw NSError(domain:"Intro mask at \(elapsed) \(x) \(y)",code:19) }
            }
        }
        print("Panel masks passed")
    }
}
