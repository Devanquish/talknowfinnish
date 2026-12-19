import AppKit

extension CourseView {
    func checkFullScore() throws {
        guard diagnosticLaunch, learnerProfiles.isEmpty else { throw NSError(domain:"TestProfile",code:1) }
        courseVolume = 0
        gameTesting = true
        checkingFullScore = true
        defer { checkingFullScore = false; gameTesting = false; gameGeneration += 1 }
        var results = [String:Int]()
        var answers = 0
        func play(_ expected: Int, key: String, quiz: Bool) throws {
            let form = screen
            let deadline = Date().addingTimeInterval(30)
            let before = answers
            while !gameShowingResult && Date() < deadline {
                RunLoop.current.run(until: Date().addingTimeInterval(0.002))
                if gameShowingResult || gameBusy { continue }
                if quiz {
                    guard quizRemaining.contains(quizTargetSlot) else { continue }
                    answerQuiz(quizTargetSlot)
                    answers += 1
                    continue
                }
                let slot = gameChoices.firstIndex(of:gameAnswer) ?? -1
                guard slot >= 0 || ["TForm_ColoursHard","TForm_NumbersHard"].contains(form) else {
                    throw NSError(domain:key+" missing answer",code:gameAnswer)
                }
                switch form {
                case "TForm_WordsEasy": answerWordsEasy(slot)
                case "TForm_WordsHard": answerWordsHard(slot)
                case "TForm_FoodEasy": answerEasyGame(slot)
                case "TForm_FoodHard","TForm_BodyHard","TForm_ShoppingHard": answerHardGame(slot)
                case "TForm_BodyEasy": answerBodyEasy(slot)
                case "TForm_ShoppingEasy": answerShoppingEasy(slot)
                case "TForm_ColoursEasy": answerColoursEasy(slot)
                case "TForm_ColoursHard": answerColoursHard(gameAnswer)
                case "TForm_NumbersEasy": answerNumbersEasy(slot)
                case "TForm_NumbersHard": answerNumbersHard(gameAnswer)
                case "TForm_TimeEasy": answerTimeEasy(slot)
                case "TForm_TimeHard": answerTimeHard(slot)
                case "TForm_CountriesEasy": answerCountriesEasy(slot)
                case "TForm_CountriesHard": answerCountriesHard(slot)
                default: throw NSError(domain:"GameResultCheck",code:4)
                }
                answers += 1
            }
            results[key] = expected
            guard gameShowingResult, gameScore == expected, answers-before == (quiz ? expected : 10),
                  currentLearner?.bestScores == results else {
                throw NSError(domain:"\(key) score \(gameScore) answers \(answers-before) busy \(gameBusy)",code:gameQuestion)
            }
            completeGameFinale()
            print(key, gameScore, currentLearner?.total ?? -1)
            fflush(stdout)
        }
        for topic in sections where topic != "Quiz" {
            for mode in ["Easy","Hard"] {
                section = topic
                show("TForm_\(topic)Menu")
                guard let button = root.find("DIBBS_"+mode) else { throw NSError(domain:topic,code:1) }
                activate(button)
                let key = ["Words","Phrases"].contains(topic) ? "TForm_Words"+mode+"-"+topic : "TForm_"+topic+mode
                try play(50,key:key,quiz:false)
            }
        }
        for mode in ["Easy","Hard"] {
            for index in 1...9 {
                show("TForm_QuizMenu")
                selectQuizMenuSide(mode == "Hard" ? 1 : 0)
                guard let button = root.find("DIBBS_\(mode)\(index)") else { throw NSError(domain:mode,code:index) }
                activate(button)
                try play(mode == "Hard" ? 55 : 45,key:"TForm_Quiz\(mode)-\(index%9)",quiz:true)
            }
        }
        learnerProfiles.removeAll()
        currentProfileID = nil
        loadLearnerProfiles()
        guard answers == 1080, results.count == 36, currentLearner?.total == 1800,
              currentLearner?.bestScores == results else { throw NSError(domain:"Saved total",code:answers) }
        checkingFullScore = false
        gameTesting = false
        show("TForm_Award")
        let deadline = Date().addingTimeInterval((awardScalePlayer?.duration ?? 0)+4)
        while audio == nil && Date() < deadline {
            RunLoop.current.run(until:Date().addingTimeInterval(0.02))
        }
        guard let button = root.find("DIBBS_Print"), canActivate(button),
              root.find("Label_Score")?.string("Caption") == "1800",
              audio?.url?.lastPathComponent.lowercased() == "7wrdk.mp3" else {
            throw NSError(domain:"PerfectAward",code:1800)
        }
        let args = CommandLine.arguments
        if let i = args.firstIndex(of:"--full-score-test"), args.count > i+1 {
            let folder = URL(fileURLWithPath:args[i+1])
            try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
            try exportSnapshot(to:folder.appendingPathComponent("award.png").path)
            try JSONEncoder().encode(results).write(to:folder.appendingPathComponent("results.json"))
        }
        print("1080 answers, 36 saved results, 1800 points after reload")
    }
}
