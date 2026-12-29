import AppKit
import AVFoundation

extension CourseView {
    func captureButtonStates(to folder:URL) throws {
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        section = "Food"; show("TForm_FoodPractice"); selectFood(1,play:false)
        guard let record = root.find("DIBButton_Record") else { throw NSError(domain:"ButtonStateCheck",code:1) }
        for state in ["normal","hover","pressed","disabled"] {
            record.properties["Enabled"] = state != "disabled"
            hovered = state == "hover" || state == "disabled" ? record.name : nil
            pressed = state == "pressed" || state == "disabled" ? record.name : nil
            try exportSnapshot(to:folder.appendingPathComponent(state+".png").path)
        }
        hovered = nil; pressed = nil
        print("Captured actual renderer output for four original button-strip states.")
    }
    func runInteractionChecks() throws {
        func require(_ value:Bool,_ message:String) throws {
            if !value { throw NSError(domain:"InteractionCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        show("TForm_WordsMenu")
        let canvas = NSImage(size:bounds.size)
        canvas.lockFocusFlipped(true)
        displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
        canvas.unlockFocus()
        func pointer(_ type:NSEvent.EventType, _ x:CGFloat, _ y:CGFloat) throws -> NSEvent {
            let location = convert(NSPoint(x:origin.x+x*canvasScale,y:origin.y+y*canvasScale),to:nil)
            guard let event = NSEvent.mouseEvent(with:type,location:location,modifierFlags:[],timestamp:0,
                    windowNumber:window?.windowNumber ?? 0,context:nil,eventNumber:1,clickCount:1,pressure:1)
            else { throw NSError(domain:"InteractionCheck",code:2) }
            return event
        }
        for (name,x,y) in [("DIBButton_Help",44.0,728.0),("DIBButton_Quit",978.0,728.0),("DIBBS_Practice",440.0,274.0)] {
            mouseMoved(with:try pointer(.mouseMoved,x,y))
            mouseDown(with:try pointer(.leftMouseDown,x,y))
            mouseDragged(with:try pointer(.leftMouseDragged,170,710))
            try require(pressed == name,"Pressed artwork retained during drag for "+name)
            mouseUp(with:try pointer(.leftMouseUp,170,710))
            try require(pressed == nil && hovered != name && helpPanel == nil && screen == "TForm_WordsMenu",
                        "Release outside cancels activation and stale hover for "+name)
        }
        show("TForm_BodyPractice")
        func redrawBody() {
            canvas.lockFocusFlipped(true)
            displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
            canvas.unlockFocus()
        }
        func bodyOverlays() -> [Int] {
            (1...18).filter { root.find("DIBImage\($0)")?.visible == true }
        }
        for id in 1...18 {
            redrawBody()
            let name = "DIBButtonStrip\(id)"
            guard let frame = hitRegions.first(where:{ $0.0.name == name })?.1 else {
                throw NSError(domain:"BodyHit-"+name,code:1)
            }
            let old = practiceSelectedID
            let previousAudio = audio
            mouseMoved(with:try pointer(.mouseMoved,frame.midX,frame.midY))
            redrawBody()
            try require(hovered == name && bodyOverlays() == [id] && practiceSelectedID == old && audio === previousAudio,
                        "Body preview without selection "+name)
            mouseMoved(with:try pointer(.mouseMoved,2,2))
            try require(bodyOverlays() == (old.map { [$0] } ?? []),"Body restore "+name)
            mouseMoved(with:try pointer(.mouseMoved,frame.midX,frame.midY))
            redrawBody()
            mouseDown(with:try pointer(.leftMouseDown,frame.midX,frame.midY))
            mouseUp(with:try pointer(.leftMouseUp,frame.midX,frame.midY))
            mouseExited(with:try pointer(.mouseMoved,2,2))
            try require(practiceSelectedID == id && bodyOverlays() == [id] &&
                        audio?.url?.lastPathComponent == "\(easyVoice)fg\(id).aif","Body selection "+name)
        }
        print("Body previews, selection and audio passed for all 18 controls.")
        let savedActors = (selectedMaleActor, selectedFemaleActor)
        chooseActor(voice:"m",number:2)
        chooseActor(voice:"f",number:2)
        show("TForm_Actor")
        func pick(_ index:Int) throws {
            canvas.lockFocusFlipped(true)
            displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
            canvas.unlockFocus()
            try require(images["chooseact-2thumbs.png"] != nil, "Two-pair portrait background missing")
            for x in [218,689] {
                let center = CGFloat(x+(index-1)*109)
                mouseDown(with:try pointer(.leftMouseDown,center,520))
                mouseUp(with:try pointer(.leftMouseUp,center,520))
            }
            try require(selectedMaleActor == index && selectedFemaleActor == index, "Actor thumbnail hit regions")
        }
        for index in [1,2,1] {
            if index == 2 { try pick(2); try pick(1) }
            try pick(index)
            for side in ["L","R"] {
                try require(root.find("DIBI_"+side+"Pic1")?.visible == true &&
                            root.find("DIBI_"+side+"Pic2")?.visible == true, "Both portrait layers visible")
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.27))
            for (side,voice,left,person) in [("L","m",165.0,"male"),("R","f",644.0,"female")] {
                guard let picture = root.find("DIBI_\(side)Pic\(index)") else { throw NSError(domain:"Portrait",code:1) }
                try require(picture.visible && picture.number("Left") == left && picture.number("Top") == 101 &&
                    picture.number("Width") == 213 && picture.number("Height") == 255 &&
                    root.find("DIBI_\(side)Pic\(3-index)")?.visible == false, "Portrait destination "+side)
                try require(asset(picture)?["source"] as? String == "video\(voice)/\(person)\(index)/actor.png" &&
                    actors[voice] === actors[voice+String(index)], "Portrait and actor binding "+side)
            }
            if let folder = ProcessInfo.processInfo.environment["EUROTALK_ACTOR_AUDIT"] {
                try exportSnapshot(to: folder+"/actor-\(index).png")
            }
        }
        chooseActor(voice:"m",number:savedActors.0)
        chooseActor(voice:"f",number:savedActors.1)
        print("Actor selection, rapid reversal, portraits and video bindings passed.")
        let savedVolume = courseVolume
        for form in ["TForm_Menu", "TForm_Language", "TForm_Actor"] {
            show(form)
            try require(volumeGrabOffset == nil, "Navigation cancels slider drag")
            updateVolumeSlider(0.5)
            let minimum: CGFloat = form == "TForm_Menu" ? 432 : 427
            guard let slider = root.find("DIBI_Slider") else { throw NSError(domain:"Slider",code:1) }
            let y = CGFloat(slider.number("Top")) + 11
            func redraw() {
                canvas.lockFocusFlipped(true)
                displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
                canvas.unlockFocus()
            }
            redraw()
            mouseDown(with:try pointer(.leftMouseDown,minimum+81,y))
            try require(courseVolume == 0.5 && abs((volumeGrabOffset ?? -1)-6) < 0.001, "Preserve slider grab point on "+form)
            for x in 0...150 {
                mouseDragged(with:try pointer(.leftMouseDragged,minimum+CGFloat(x+6),y))
                try require(slider.number("Left") == Double(minimum)+Double(x) && courseVolume == Float(x)/150 &&
                            playbackVolume == 0, "Silent slider position on "+form+" at "+String(x))
            }
            mouseDragged(with:try pointer(.leftMouseDragged,minimum-20,y))
            try require(courseVolume == 1, "Ignore out-of-range movement")
            mouseUp(with:try pointer(.leftMouseUp,minimum-20,y))
            try require(volumeGrabOffset == nil && pressed == nil, "Release outside slider on "+form)
            redraw()
            mouseDown(with:try pointer(.leftMouseDown,minimum+154,y))
            mouseDragged(with:try pointer(.leftMouseDragged,minimum+4,y))
            try require(courseVolume == 0 && volumeGrabOffset != nil, "Grab at maximum on "+form)
            // Leave this last drag active to exercise cancellation on navigation.
        }
        print("Slider mouse events passed at 151 positions on Menu, Language and Actor.")
        guard diagnosticLaunch else { throw NSError(domain:"PracticeReplay",code:4) }
        updateVolumeSlider(0)
        for topic in ["Food","Words","Phrases","Colours","Body","Numbers","Time","Shopping","Countries"] {
            section = topic
            show("TForm_"+topic+"Practice")
            if topic == "Food" { selectFood(1,play:false) } else { selectPractice(0,play:false) }
            // Simulate the interval before the permission callback returns.
            let pending = practiceCaptureGeneration
            if topic == "Food" { playFood(["f"]) } else { playPractice(["f"]) }
            try require(practiceCaptureGeneration != pending && speakingVoice == "f",
                        "Speaker cancels pending capture in "+topic)
            guard let url = practiceRecordingURL() else { throw NSError(domain:"PracticeReplay",code:5) }
            try FileManager.default.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true)
            try FileManager.default.copyItem(at:resources.appendingPathComponent("audio/bading.wav"),to:url)
            playPracticeRecording()
            guard let replay = practicePlayer else { throw NSError(domain:"PracticeReplay",code:6) }
            if topic == "Food" { playFood(["m"]) } else { playPractice(["m"]) }
            try require(!replay.isPlaying && practicePlayer == nil && speakingVoice == "m", "Speaker interrupts replay in "+topic)
            playPracticeRecording()
            try require(audio == nil && speakingVoice == nil && practicePlayer != nil, "Replay interrupts speaker in "+topic)
            stopPracticeCapture()
            try FileManager.default.removeItem(at:url)
        }
        print("Practice replay and native speaker interruption passed in nine topics.")
        updateVolumeSlider(savedVolume)
        section = "Food"; show("TForm_FoodPractice")
        guard let record = root.find("DIBButton_Record"), let back = root.find("DIBButton_Quit") else {
            throw NSError(domain:"InteractionCheck",code:2)
        }
        try require(!canActivate(record),"Record is disabled before choosing a word")
        let accessibility = CourseButtonAccessibility(); accessibility.course = self; accessibility.node = record
        try require(!accessibility.accessibilityPerformPress(),"Accessibility cannot activate disabled button")
        selectFood(1,play:false)
        try require(canActivate(record),"Record is enabled after selecting a word")
        guard diagnosticLaunch, let file = practiceRecordingURL() else { throw NSError(domain:"PracticeReplay",code:1) }
        try FileManager.default.createDirectory(at:file.deletingLastPathComponent(),withIntermediateDirectories:true)
        try FileManager.default.copyItem(at:resources.appendingPathComponent("audio/bading.wav"),to:file)
        updateVolumeSlider(0)
        playPracticeRecording()
        guard let old = practicePlayer else { throw NSError(domain:"PracticeReplay",code:2) }
        playPracticeRecording()
        guard let current = practicePlayer else { throw NSError(domain:"PracticeReplay",code:3) }
        current.pause()
        audioPlayerDidFinishPlaying(old,successfully:true)
        RunLoop.current.run(until:Date().addingTimeInterval(current.duration + 0.1))
        try require(practicePlayer === current && root.find("DIBI_Playback")?.visible == true, "Paused recording survives elapsed duration and stale completion")
        try require(current.play(), "Resume practice replay")
        let deadline = Date().addingTimeInterval(current.duration + 2)
        while practicePlayer != nil && Date() < deadline { RunLoop.current.run(until:Date().addingTimeInterval(0.01)) }
        try require(practicePlayer == nil && root.find("DIBI_Playback")?.visible == false, "Playback indicator follows actual completion")
        playPracticeRecording()
        selectFood(2,play:false)
        try require(practicePlayer == nil && root.find("DIBI_Playback")?.visible == false, "Changing word stops playback")
        try FileManager.default.removeItem(at:file)
        updateVolumeSlider(savedVolume)
        selectFood(1,play:false)
        root.properties["Enabled"] = false
        try require(!canActivate(record),"Disabled ancestor blocks child actions")
        root.properties["Enabled"] = true
        back.properties["Visible"] = false
        activate(back)
        try require(screen == "TForm_FoodPractice","Hidden back button is inert")
        back.properties["Visible"] = true
        show("TForm_Menu")
        canvas.lockFocusFlipped(true)
        displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
        canvas.unlockFocus()
        let icons = (1...10).compactMap { root.find("DIBIS_Sect\($0)") }
        try require(icons.count == 10,"All topic icons available")
        func captureMenu(_ label: String) throws {
            guard let path = ProcessInfo.processInfo.environment["EUROTALK_MENU_CAPTURES"] else { return }
            let folder = URL(fileURLWithPath:path, isDirectory:true)
            try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
            try exportSnapshot(to:folder.appendingPathComponent(label+".png").path)
        }
        for (width,count,stride) in [(1199,10,120),(1200,10,120),(203,4,51),(176,4,44),(119,1,119)] {
            try require(OriginalButtonStrip.horizontalStride(width:width,columns:count) == stride,
                        "Horizontal cell stride for \(width) pixels")
        }
        menuIdleNext = 100
        for (now,frame) in [(99.99,0),(100.0,0),(100.25,4),(100.5,8),(100.99,8),
                            (101.0,8),(101.05,8),(101.25,4),(101.5,0)] {
            advanceMenuIdleAnimation(now:now)
            if now == 100 || now == 100.25 || now == 100.5 { try captureMenu("flip-\(frame)") }
            try require(icons.allSatisfy { $0.number("ImageIndex") == Double(frame) },
                        "Menu flip frame at \(now)")
        }
        try require(menuIdleNext >= 102 && menuIdleNext < 107,"Menu repeat interval")
        mouseMoved(with:try pointer(.mouseMoved,513,187))
        try require(hovered == "DIBIS_Sect1","First topic hover")
        try captureMenu("hover")
        advanceMenuIdleAnimation(now:menuIdleNext + 10)
        try require(menuIdleAnimationStarted == nil,"Hover suspends idle animation")
        mouseMoved(with:try pointer(.mouseMoved,170,710))
        try require(hovered == nil && menuIdleNext > ProcessInfo.processInfo.systemUptime + 4.8,
                    "Movement restarts five-second menu delay")
        print("Menu timing checks passed for all ten icons, hover and restart.")
        activate(back)
        try require(screen == "TForm_Menu" && !canActivate(back),"Previous screen button is inert")

        gameTesting = true; show("TForm_FoodEasy"); gameTesting = false
        var updates = 0
        var completed = false
        animateNative(0.05,update:{ _ in updates += 1 },done:{ completed = true })
        let beforeLeaving = updates
        show("TForm_Menu")
        RunLoop.current.run(until:Date().addingTimeInterval(0.15))
        try require(updates == beforeLeaving && !completed,"Leaving game cancels pending animation")
        let escape = NSEvent.keyEvent(with:.keyDown,location:.zero,modifierFlags:[],timestamp:0,windowNumber:0,context:nil,characters:"\u{1b}",charactersIgnoringModifiers:"\u{1b}",isARepeat:false,keyCode:53)!
        show("TForm_FoodPractice"); keyDown(with:escape)
        try require(screen == "TForm_FoodMenu","Escape uses practice return route")
        languageReturnScreen = "TForm_StartNew"; show("TForm_Language"); cancelOperation(nil)
        try require(screen == "TForm_StartNew","Escape returns to original language caller")
        let now = Date()
        learnerProfiles = [LearnerProfile(id:"keyboard-check",name:"Keyboard check",createdAt:now,lastUsed:now,sessions:1,bestScores:[:])]
        currentProfileID = "keyboard-check"; section = "Food"
        let topics = ["Words","Food","Colours","Phrases","Body","Numbers","Time","Shopping","Countries"]
        for (index,topic) in topics.enumerated() {
            let form = "TForm_"+topic+"Practice"
            show(form)
            for actor in ["EtCM_MaleSpeaker","EtCM_FemaleSpeaker"] {
                guard let speaker = root.find(actor), canActivate(speaker) else { throw NSError(domain:"PracticeActor."+topic,code:1) }
                activate(speaker)
                try require(practiceSelectedID == nil && speakingVoice == nil,"No implicit selection in "+topic)
            }
            keyDown(with:escape)
            try require(screen == "TForm_"+topic+"Menu" && currentLearner?.bestScores[form] == nil,"No credit for empty practice "+topic)
            try require(root.find("DIBI_PracticeTick")?.visible == false,"Practice tick false on "+screen)
            show(form)
            if topic == "Food" { selectFood(1,play:false) } else { selectPractice(0,play:false) }
            try require(currentLearner?.bestScores[form] == nil,"Defer practice credit until exit "+topic)
            if topic == "Numbers" {
                activate(root.find("EtCM_FemaleSpeaker")!)
                try require(audio?.url?.lastPathComponent == "fsc0.aif","Zero remains a valid selection")
            }
            activate(root.find("DIBButton_Quit")!)
            try require(screen == "TForm_"+topic+"Menu" && currentLearner?.bestScores[form] == 0,"Practice credit "+topic)
            try require(root.find("DIBI_PracticeTick")?.visible == true,"Practice tick true on "+screen)
            show("TForm_Menu")
            try require(root.find("DIBIS_Light"+String(index*5+1))?.visible == true,"Practice light "+topic)
        }
        let stored = try LearnerStore.load(learnerStoreURL)
        try require(stored.first?.bestScores.count == topics.count && stored.first?.total == 0,"Nine persisted participation marks without points")
        print("Practice credit passed for nine topics, empty exits, zero, lamps and saved results.")
        for (index,topic) in topics.enumerated() {
            section = topic
            let key = "TForm_Speak-"+topic
            for action in ["selection","listen","cue","record"] {
                show("TForm_Speak")
                selectSpeakStrip(4)
                if action == "listen" { activate(root.find("DIBBS_Listen")!) }
                if action == "cue" || action == "record" {
                    activate(root.find("DIBBS_Record")!)
                    guard let cue = speakPlayer, cue.url?.lastPathComponent == "click.wav" else {
                        throw NSError(domain:"MissingRecordCue",code:index)
                    }
                    if action == "record" {
                        cue.stop()
                        audioPlayerDidFinishPlaying(cue,successfully:true)
                        var stops = 0
                        speakBusy = true
                        finishSpeakCapture = { stops += 1 }
                        updateSpeakAnimation()
                        try require(root.find("DIBI_RedLight")?.visible == true &&
                                    root.find("DIBIS_Reels")?.visible == false,"Capture indicators "+topic)
                        mouseDown(with:try pointer(.leftMouseDown,978,728))
                        mouseUp(with:try pointer(.leftMouseUp,978,728))
                        try require(stops == 1 && finishSpeakCapture == nil && screen == "TForm_Speak",
                                    "Finish recording without activating Quit "+topic)
                        selectSpeakStrip(8)
                        try require(root.find("DIBI_RedLight")?.visible == false,"Clear record lamp "+topic)
                    }
                }
                try require(currentLearner?.bestScores[key] == nil,"Speak credit before quit "+topic)
                keyDown(with:escape)
                let credited = action == "record"
                try require(screen == "TForm_"+topic+"Menu" && currentLearner?.bestScores[key] == (credited ? 0 : nil),
                            "Speak credit after "+action+" "+topic)
                try require(root.find("DIBI_SpeakTick")?.visible == credited,"Speak tick "+topic)
                show("TForm_Menu")
                try require(root.find("DIBIS_Light"+String(index*5+2))?.visible == credited,"Speak light "+topic)
            }
        }
        let afterSpeak = try LearnerStore.load(learnerStoreURL)
        try require(afterSpeak.first?.bestScores.count == 18 && afterSpeak.first?.total == 0,"Saved Speak marks")
        print("Speak progress passed for 36 exits across nine topics")
        show("TForm_Menu"); keyDown(with:escape)
        try require(screen == "TForm_Menu","Escape at root menu is inert")
        var deletion:Bool?
        let placeholder = NSImage(size:NSSize(width:244,height:206))
        let dialog = OriginalDeleteDialogView(background:placeholder,lid:placeholder,tick:placeholder,cross:placeholder) { deletion = $0 }
        dialog.keyDown(with:escape)
        try require(dialog.resolved && deletion == false,"Escape cancels deletion")
        section = "Food"; show("TForm_FoodPractice"); selectFood(1,play:false)
        sequential = true; playFood(["m","f"])
        var audioContinued = false
        audioCompletion = { audioContinued = true }
        guard let sequence = root.find("DIBButton_Seq") else { throw NSError(domain:"InteractionCheck",code:3) }
        activate(sequence)
        try require(!sequential && audio == nil && audioQueue.isEmpty && audioCompletion == nil &&
                    speakingVoice == nil && actors["m"]?.mode == "Idle","Sequence stop resets sound and actor")
        RunLoop.current.run(until:Date().addingTimeInterval(0.1))
        try require(!audioContinued,"Stopped audio never runs its completion")
        playFood(["f"]); show("TForm_Menu")
        try require(audio == nil && speakingVoice == nil && actors["f"]?.mode == "Idle","Navigation resets active voice")
        gameTesting = true
        section = "Food"; show("TForm_FoodHard")
        let pictureHardHelp = helpContent()?.tiffRepresentation
        try require(pictureHardHelp != nil,"Original picture-hard help exists")
        section = "Body"; show("TForm_BodyHard")
        try require(helpContent()?.tiffRepresentation == pictureHardHelp,"Body Hard uses shared picture-hard instructions")
        section = "Shopping"; show("TForm_ShoppingHard")
        try require(helpContent()?.tiffRepresentation == pictureHardHelp,"Shopping Hard uses shared picture-hard instructions")
        gameTesting = false
        print("Interaction checks passed: button guards, animation cancellation, Escape return routes, Speak progress, deletion cancellation and shared picture-hard help.")
    }
}
