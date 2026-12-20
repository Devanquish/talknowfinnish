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
