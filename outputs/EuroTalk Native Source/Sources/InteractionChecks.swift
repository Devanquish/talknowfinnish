import AppKit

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
        let savedVolume = courseVolume
        for form in ["TForm_Menu", "TForm_Language", "TForm_Actor"] {
            show(form)
            try require(volumeGrabOffset == nil, "Navigation cancels slider drag")
            updateVolumeSlider(0.5)
            beginVolumeDrag(at: sliderMinimumX + 81)
            dragVolume(to: sliderMinimumX + 81)
            try require(courseVolume == 0.5 && volumeGrabOffset == 6, "Preserve slider grab point on "+form)
            for x in 0...150 {
                dragVolume(to: sliderMinimumX + CGFloat(x + 6))
                let left = root.find("DIBI_Slider")?.properties["Left"] as? Double
                try require(left == Double(sliderMinimumX) + Double(x) && courseVolume == Float(x)/150, "Slider position on "+form)
            }
            dragVolume(to: sliderMinimumX - 20)
            try require(courseVolume == 1, "Ignore out-of-range movement")
        }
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
        root.properties["Enabled"] = false
        try require(!canActivate(record),"Disabled ancestor blocks child actions")
        root.properties["Enabled"] = true
        back.properties["Visible"] = false
        activate(back)
        try require(screen == "TForm_FoodPractice","Hidden back button is inert")
        back.properties["Visible"] = true
        show("TForm_Menu")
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
        show("TForm_Speak"); selectSpeakStrip(4); keyDown(with:escape)
        try require(screen == "TForm_FoodMenu" && currentLearner?.bestScores["TForm_Speak-Food"] == 0,"Escape saves Speak participation")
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
