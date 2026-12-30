import AppKit

extension CourseView {
    func runGameResultChecks() throws {
        func require(_ value: Bool, _ message: String) throws {
            if !value { throw NSError(domain:"GameResultCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        gameTesting = true
        defer { gameGeneration += 1; gameTesting = false }
        for topic in sections where topic != "Quiz" {
            for mode in ["Easy","Hard"] {
                func enter() throws {
                    section = topic; show("TForm_\(topic)Menu")
                    guard let button = root.find("DIBBS_\(mode)") else { throw NSError(domain:"GameResultCheck",code:2) }
                    activate(button); gameGeneration += 1
                }
                try enter()
                let form = screen
                let key = ["Words","Phrases"].contains(topic) ? "\(form)-\(topic)" : form
                gameHasAnswered = true; gameScore = 7; recordGameResult()
                try enter()
                try require(!gameHasAnswered,"Fresh game clears answer flag")
                gameBusy = false
                if let repeatButton = root.find("DIBButton_Play") { activate(repeatButton) }
                try require(!gameHasAnswered,"Question narration is not an answer: \(form)")
                guard let quit = root.find("DIBButton_Quit") else { throw NSError(domain:"GameResultCheck",code:3) }
                activate(quit)
                try require(currentLearner?.bestScores[key] == 7,"Untouched exit preserves prior score: \(form)")
                try enter()
                // Exercise the real AVAudioPlayer prompt, then use silent
                // feedback so this 18-route check does not play 18 reactions.
                gameTesting = false
                playNativeGameQuestion(["msc0.aif"])
                try require(!gameBusy && audio?.isPlaying == true,"Answers available during real prompt audio: \(form)")
                try require(audio?.volume == 0, "Diagnostic prompt must be silent")
                gameTesting = true
                let slot = gameChoices.firstIndex(where: { $0 != gameAnswer }) ?? 0
                switch form {
                case "TForm_WordsEasy": answerWordsEasy(slot)
                case "TForm_WordsHard": answerWordsHard(slot)
                case "TForm_FoodEasy": answerEasyGame(slot)
                case "TForm_FoodHard","TForm_BodyHard","TForm_ShoppingHard": answerHardGame(slot)
                case "TForm_BodyEasy": answerBodyEasy(slot)
                case "TForm_ShoppingEasy": answerShoppingEasy(slot)
                case "TForm_ColoursEasy": answerColoursEasy(slot)
                case "TForm_ColoursHard": answerColoursHard(gameAnswer % 12 + 1)
                case "TForm_NumbersEasy": answerNumbersEasy(slot)
                case "TForm_NumbersHard": answerNumbersHard(gameAnswer % 20 + 1)
                case "TForm_TimeEasy": answerTimeEasy(slot)
                case "TForm_TimeHard": answerTimeHard(slot)
                case "TForm_CountriesEasy": answerCountriesEasy(slot)
                case "TForm_CountriesHard": answerCountriesHard(slot)
                default: throw NSError(domain:"GameResultCheck",code:4)
                }
                try require(gameHasAnswered,"Accepted answer enables result saving: \(form)")
                try require(audio == nil && audioCompletion == nil,"Answer cancels prompt and its callback: \(form)")
                guard let answeredQuit = root.find("DIBButton_Quit") else { throw NSError(domain:"GameResultCheck",code:5) }
                let pictureHard = mode == "Hard" && ["Body","Shopping","Food"].contains(topic)
                let sceneNames = ["EtCM_MaleSpeaker","EtCM_FemaleSpeaker","EtCM_Frank",
                                  "DIBI_Camera","DIBI_Drawer","DIBI_Map","DIBI_Arm","DIBI_Big"] +
                    ["DIBI_Item","DIBI_Flag","DIBI_Colour","DIBImage"].flatMap { prefix in
                        (1...10).map { prefix + String($0) }
                    }
                let visibleScene = sceneNames.filter { root.find($0)?.visible == true }
                activate(answeredQuit)
                let deadline = Date().addingTimeInterval(8)
                while !gameShowingResult && Date() < deadline {
                    RunLoop.current.run(until:Date().addingTimeInterval(0.02))
                }
                try require(gameShowingResult && screen == form,"Answered exit reaches result: \(form)")
                try checkResultClicks()
                for name in visibleScene {
                    try require(root.find(name)?.visible == true,"Early exit hid \(name) on \(form)")
                }
                if pictureHard {
                    for i in 1...8 {
                        try require(root.find("DIBBS_\(i)")?.visible == false,"Picture Hard strip \(i) on \(form)")
                    }
                }
                if let path = ProcessInfo.processInfo.environment["EUROTALK_RESULT_CAPTURES"] {
                    let folder = URL(fileURLWithPath:path, isDirectory:true)
                    try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
                    try exportSnapshot(to:folder.appendingPathComponent("\(topic)-\(mode).png").path)
                }
                if form == "TForm_WordsEasy" {
                    try require(root.find("DIBI_Cover")?.visible == true, "Early exit keeps answer panel")
                    for i in 5...8 {
                        try require(root.find("DIBI_Word\(i)")?.visible == true, "Keep answers behind score")
                    }
                }
                activate(answeredQuit)
                try require(screen == form,"Repeated exit preserves finale: \(form)")
                completeGameFinale()
                try require(screen == "TForm_\(topic)Menu","Finale returns to selected section")
                let badge = mode + "Score"
                try require(root.find("DIBI_" + badge)?.visible == true &&
                            root.find("Label_" + badge)?.visible == true &&
                            root.find("Label_" + badge)?.string("Caption") == "0",
                            "Section menu shows zero on its score disc: \(form)")
                try require(currentLearner?.bestScores[key] == 0,"An answered zero replaces the old score: \(form)")
            }
        }
        // Real question/reaction audio keeps the pending exit until SayWord.
        section = "Food"; show("TForm_FoodEasy"); gameGeneration += 1
        gameTesting = false
        sayEasyQuestion()
        let wrongSlot = gameChoices.firstIndex(where: { $0 != gameAnswer })!
        answerEasyGame(wrongSlot)
        requestNativeGameExit()
        try require(gameQuitRequested && gameBusy && !gameShowingResult,"Exit waits through actual spoken feedback")
        let deadline = Date().addingTimeInterval(15)
        while !gameShowingResult && Date() < deadline {
            RunLoop.current.run(until:Date().addingTimeInterval(0.02))
        }
        try require(gameShowingResult && screen == "TForm_FoodEasy","Actual feedback reaches pending-exit result")
        stopCourseAudio(); gameGeneration += 1
        completeGameFinale(); gameTesting = true
        print("Game result checks passed: all 18 non-quiz routes preserve old scores after narration-only exits and save zero after an actual wrong answer; all accept answers during real prompt playback; Food exit waits for actual spoken feedback.")
    }
}

extension CourseView {
    func checkResultClicks() throws {
        let canvas = NSImage(size:bounds.size)
        canvas.lockFocusFlipped(true)
        displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
        canvas.unlockFocus()
        let form = screen, question = gameQuestion, score = gameScore
        let saved = currentLearner?.bestScores, generation = gameGeneration, sound = audioGeneration
        var tested = Set<String>()
        for (_,rect) in hitRegions where !rect.isEmpty {
            let p = NSPoint(x:origin.x+rect.midX*canvasScale,y:origin.y+rect.midY*canvasScale)
            guard bounds.contains(p) else { continue }
            func event(_ type:NSEvent.EventType) throws -> NSEvent {
                guard let e = NSEvent.mouseEvent(with:type,location:convert(p,to:nil),modifierFlags:[],
                    timestamp:ProcessInfo.processInfo.systemUptime,windowNumber:window?.windowNumber ?? 0,
                    context:nil,eventNumber:1,clickCount:1,pressure:1) else { throw NSError(domain:"Result event",code:1) }
                return e
            }
            let down = try event(.leftMouseDown)
            guard let node = hit(down), !node.name.contains("Help"), !node.name.contains("Quit"),
                  tested.insert(node.name).inserted else { continue }
            mouseDown(with:down)
            mouseUp(with:try event(.leftMouseUp))
            guard screen == form, gameQuestion == question, gameScore == score, gameBusy,
                  gameShowingResult || quizShowingResult, currentLearner?.bestScores == saved,
                  gameGeneration == generation, audioGeneration == sound else {
                throw NSError(domain:"Result changed "+form+" "+node.name,code:2)
            }
        }
        guard !tested.isEmpty else { throw NSError(domain:"No result controls "+form,code:3) }
        print("Result clicks",section,form,tested.count)
        fflush(stdout)
    }
}

extension CourseView {
    func checkScoreFlip() throws {
        gameTesting = true
        section = "Food"
        show("TForm_FoodEasy")
        gameGeneration += 1
        gameScore = 41
        finishHardGame()
        guard let score = root.find("DIBI_Score"), score.visible else { throw NSError(domain:"Score missing",code:1) }
        let folder = diagnosticDirectory.appendingPathComponent("flip")
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        for (tick,w,h,back) in [(0,0,0,false),(125,38,27,false),(250,76,0,false),
                                  (375,114,81,true),(500,152,152,true),(625,190,135,true),
                                  (750,228,0,false),(875,266,189,false),(1000,305,305,false)] {
            let pose = Self.scorePose(milliseconds:tick)
            guard pose.rect == NSRect(x:(1024-w)/2,y:(768-h)/2,width:w,height:h), pose.back == back else {
                throw NSError(domain:"Score pose \(pose)",code:tick)
            }
            let image = NSImage(size:NSSize(width:1024,height:768))
            image.lockFocusFlipped(true)
            render(score,offset:.zero,scoreTick:tick)
            image.unlockFocus()
            guard let tiff = image.tiffRepresentation, let rep = NSBitmapImageRep(data:tiff),
                  let data = rep.representation(using:.png,properties:[:]) else { throw NSError(domain:"Score image",code:tick) }
            try data.write(to:folder.appendingPathComponent("\(tick).png"))
        }
        print("Score frames:",folder.path)
    }
}
