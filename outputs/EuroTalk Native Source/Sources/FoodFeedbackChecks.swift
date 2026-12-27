import AppKit

extension CourseView {
    func runFoodFeedbackChecks() throws {
        func require(_ ok: Bool, _ message: String) throws {
            if !ok { throw NSError(domain:"FoodFeedbackCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        defer { stopCourseAudio(); gameGeneration += 1; gameTesting = false }
        func fixture() {
            gameTesting = true; show("TForm_FoodEasy")
            gameGeneration += 1; gameScore = 3; gameTesting = false
        }
        func endRecording() throws {
            guard let player = audio else { throw NSError(domain:"FoodFeedbackCheck",code:2) }
            player.stop(); audioPlayerDidFinishPlaying(player,successfully:true)
            let deadline = Date().addingTimeInterval(8)
            while audio === player && audioCompletion != nil && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            try require(audio !== player || audioCompletion == nil,"Audio/movie completion reaches next state")
        }
        fixture()
        answerEasyGame(gameChoices.firstIndex(where:{$0 != gameAnswer})!)
        try require(root.find("DIBI_Cross")?.visible == true && gameScore == 3,"Wrong-word phase keeps cross and old score")
        try endRecording()
        try require(root.find("DIBI_Cross")?.visible == false && gameScore == 1 && audio?.url?.lastPathComponent.contains("no") == true,"No phase starts with hidden cross and deducted score")
        try endRecording()
        try require(gameBusy,"No retains its post-audio pause")
        fixture()
        answerEasyGame(gameChoices.firstIndex(of:gameAnswer)!)
        try endRecording()
        try require(root.find("DIBI_Tick")?.visible == true,"Tick remains during Right ExtraTime")
        RunLoop.current.run(until:Date().addingTimeInterval(0.2))
        try require(root.find("DIBI_Tick")?.visible == true,"Tick must not disappear before the half-second delay")
        RunLoop.current.run(until:Date().addingTimeInterval(0.4))
        try require(root.find("DIBI_Tick")?.visible == false && gameScore == 3,"Tick disappears before doors/fly/score sequence")
        stopCourseAudio(); gameGeneration += 1
        gameTesting = false; show("TForm_FoodEasy")
        try require(gameBusy && easyCollected.isEmpty,"Initial half-second delay precedes first question")
        RunLoop.current.run(until:Date().addingTimeInterval(0.6))
        try require(easyCollected.count == 1,"First question starts after initial delay")
        print("Food feedback checks passed: wrong-word/no score boundary, cross/tick visibility, Right ExtraTime and initial pause. Audio completion boundaries were invoked explicitly.")
    }
}

extension CourseView {
    func checkFoodPot() throws {
        func check(_ ok: Bool, _ why: String) throws {
            if !ok { throw NSError(domain:"FoodPot",code:1,userInfo:[NSLocalizedDescriptionKey:why]) }
        }
        try check(diagnosticLaunch && playbackVolume == 0, "Silent diagnostics required")
        gameTesting = true
        show("TForm_FoodEasy")
        gameGeneration += 1
        gameTesting = false
        defer { stopCourseAudio(); gameGeneration += 1 }
        // Enter the transition through the last correct answer so that startup
        // work and the final shelf animation finish before sampling the blend.
        easyCollected = Array(([41] + Array(1...40)).filter { $0 != gameAnswer }.prefix(9)) + [gameAnswer]
        gameQuestion = 9
        guard let slot = gameChoices.firstIndex(of:gameAnswer) else { throw NSError(domain:"FoodSlot",code:1) }
        answerEasyGame(slot)
        let deadline = Date().addingTimeInterval(15)
        while gameBlendImage == nil && Date() < deadline {
            RunLoop.current.run(until:Date().addingTimeInterval(0.005))
        }
        let speakers = ["EtCM_MaleSpeaker","EtCM_FemaleSpeaker"]
        let start = ProcessInfo.processInfo.systemUptime - gameBlendProgress*0.5
        try check(gameBlendImage != nil && speakers.allSatisfy { root.find($0)?.visible == false }, "Transition start")
        var moving = Set<Int>(), hidden = Set<Int>()
        let folder = ProcessInfo.processInfo.environment["EUROTALK_POT_AUDIT"]
        var frames = [String:NSImage]()
        var halfway = false
        let end = Date().addingTimeInterval(60)
        while !gameShowingResult && Date() < end {
            RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            let elapsed = ProcessInfo.processInfo.systemUptime-start
            if gameBlendImage != nil {
                if folder != nil {
                    if frames["start"] == nil { frames["start"] = gameBlendImage }
                    if (0.35...0.65).contains(gameBlendProgress) { frames["middle"] = gameBlendImage }
                    frames["end"] = gameBlendImage
                }
                if (0.25...0.75).contains(gameBlendProgress) { halfway = true }
                continue
            }
            if gameShowingResult { break }
            try check(elapsed >= 0.49 && speakers.allSatisfy { root.find($0)?.visible == true }, "Presenter restore")
            for i in 1...10 {
                guard let item = root.find("DIBI_Drop\(i)") else { throw NSError(domain:"Drop",code:i) }
                if !item.visible { hidden.insert(i); continue }
                guard let angle = item.properties["NativeRotation"] as? Double else { continue }
                try check(i == hidden.count+1, "Drop order \(i)")
                let r = angle * Double.pi/180
                let h = easyCollected[i-1] == 41 ? 107.0 : 130.0
                let height = 125*abs(sin(r)) + h*abs(cos(r))
                try check(abs(item.number("Height")-height) < 1, "Rotated height \(i)")
                moving.insert(i)
            }
        }
        try check(halfway && moving.count == 10 && hidden.count == 10 && gameShowingResult, "blend \(halfway) moving \(moving.sorted()) hidden \(hidden.sorted()) finale \(gameShowingResult)")
        if let folder {
            for (name, image) in frames {
                try image.tiffRepresentation?.write(to:URL(fileURLWithPath:folder+"/"+name+".tiff"))
            }
        }
        print("Food cauldron blend, both presenters, 10 sequential drops including FD41 and finale passed")
    }
}
