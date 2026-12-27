import AppKit

extension CourseView {
    func runQuizMenuChecks() throws {
        func require(_ condition: Bool, _ message: String) throws {
            if !condition { throw NSError(domain: "QuizMenuCheck", code: 1,
                userInfo: [NSLocalizedDescriptionKey: message]) }
        }
        gameTesting = true
        defer { gameGeneration += 1; gameTesting = false }
        show("TForm_QuizMenu")
        func checkTotal(_ expected:Int) throws {
            let label = root.find("Label_Total")
            try require(label?.visible == true && label?.string("Caption") == String(expected),
                        "Visible quiz total \(expected)")
        }
        func capture(_ name:String) throws {
            guard let path = ProcessInfo.processInfo.environment["EUROTALK_SCORE_CAPTURES"] else { return }
            let folder = URL(fileURLWithPath:path, isDirectory:true)
            try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
            try exportSnapshot(to:folder.appendingPathComponent(name+".png").path)
        }
        try checkTotal(0)
        try capture("initial")
        try require(root.find("Label_Easy1")?.visible == false,"Unplayed row hidden")
        var expectedTotal = 0
        try require(quizMenuSide == 1,"Initial hard side")
        for side in [0,1] {
            selectQuizMenuSide(side)
            let prefix = side == 0 ? "DIBIS_Easy" : "DIBIS_Hard"
            guard let deal = root.find(prefix+"Deal"), let head = root.find(prefix+"Head")
            else { throw NSError(domain:"QuizMenuStrips",code:1) }
            try require(deal.number("ImageIndex") == 5 && head.number("ImageIndex") == 0,"Reset pose")
            for reverse in [true,false] {
                quizMenuNext = 0
                quizMenuMotion = (0,0,reverse)
                for step in 0...9 {
                    advanceQuizMenu(now:Double(step)*2/9+0.01)
                    selectQuizMenuSide(side)
                    let expected = [0,0,0,1,2,3,4,5,5,5][reverse ? 9-step : step]
                    try require(deal.number("ImageIndex") == Double(expected),"Deal frame")
                    try require(head.number("ImageIndex") == (step == 0 || step == 9 ? 0 : 1),"Head frame")
                }
                advanceQuizMenu(now:2)
                try require(quizMenuMotion == nil && (2..<4.5).contains(quizMenuNext),"Menu rearm")
            }
            for choice in 1...6 {
                quizMenuNext = 0
                quizMenuMotion = (0,choice,false)
                advanceQuizMenu(now:0.15)
                try require(head.number("ImageIndex") == (choice <= 2 ? 1 : 2),"Idle choice")
            }
        }
        try require(root.find("DIBIS_EasyHead")?.number("ImageIndex") == 0,"Side change cancels motion")
        for hard in [false, true] {
            let mode = hard ? "Hard" : "Easy"
            for buttonIndex in 1...9 {
                show("TForm_QuizMenu")
                selectQuizMenuSide(hard ? 1 : 0)
                let category = buttonIndex == 9 ? 0 : buttonIndex
                guard let button = root.find("DIBBS_\(mode)\(buttonIndex)") else {
                    throw NSError(domain: "QuizMenuCheck", code: 2)
                }
                activate(button)
                gameGeneration += 1
                try require(screen == "TForm_Quiz\(mode)" && quizCategory == category,
                            "Quiz menu route must preserve its category tag")
                let categories = Set(quizPool.map { $0.category })
                try require(categories == (category == 0 ? Set(1...8) : Set([category])),
                            "Quiz pool must contain exactly the selected topics")
                let fullPool = Set(quizPool)
                startQuizRound(); gameGeneration += 1
                try require(Set(quizCards).isSubset(of: fullPool) && Set(quizCards).count == 2,
                            "First spread must draw from the selected catalog")
                let selectedIcon = (lists["DIBVIL_General"]?[7] as? [String: Any])?["file"] as? String
                let expectedIcon = quizCatalog[String(category)]?["icon"]?["file"] as? String
                try require(selectedIcon == expectedIcon && selectedIcon != nil, "Original selected-topic icon")
                gameScore = category == 0 ? 17 : 3
                expectedTotal += gameScore
                gameHasAnswered = true // The supplied score represents an answered game.
                recordGameResult()
                try require(currentLearner?.bestScores["TForm_Quiz\(mode)-\(category)"] == gameScore,
                            "Result must be recorded under the selected category")
                show("TForm_QuizMenu")
                try checkTotal(expectedTotal)
                try require(root.find("Label_\(mode)\(buttonIndex)")?.string("Caption") == String(gameScore),
                            "Quiz menu must display the result in its matching row")
            }
        }
        quizCategory = 0
        show("TForm_QuizHard"); gameGeneration += 1
        gameHasAnswered = true; gameScore = 0
        show("TForm_QuizMenu")
        try checkTotal(expectedTotal - 17)
        try require(root.find("Label_Hard9")?.visible == true &&
                    root.find("Label_Hard9")?.string("Caption") == "0","Played zero stays visible")
        try capture("replay")
        let learner = currentProfileID
        learnerProfiles.removeAll()
        currentProfileID = nil
        loadLearnerProfiles()
        try require(learner != nil && learnerProfiles.first?.id == learner, "Reload quiz learner")
        currentProfileID = learner
        show("TForm_Records")
        try require(root.find("Label_Score")?.string("Caption") == String(expectedTotal - 17),
                    "Records must reflect the latest quiz attempt")
        try capture("records")
        show("TForm_QuizMenu")
        try checkTotal(expectedTotal - 17)
        // Combine the actual quiz replay with 835 lesson points, then lose
        // one quiz point. Records and Award must cross Bronze together.
        try require(playbackVolume == 0 && expectedTotal - 17 == 65,"Muted threshold fixture")
        var lessons = [String]()
        for topic in sections.dropLast() {
            for mode in ["Easy","Hard"] {
                lessons.append(["Words","Phrases"].contains(topic) ? "TForm_Words"+mode+"-"+topic : "TForm_"+topic+mode)
            }
        }
        try require(Set(lessons).count == 18,"Lesson keys")
        for (i,key) in lessons.prefix(17).enumerated() {
            learnerProfiles[0].bestScores[key] = i == 16 ? 35 : 50
        }
        saveLearnerProfiles()
        for score in [900,899] {
            if score == 899 {
                quizCategory = 1
                show("TForm_QuizEasy")
                gameGeneration += 1
                gameHasAnswered = true
                gameScore = 2
                show("TForm_QuizMenu")
            }
            loadLearnerProfiles()
            show("TForm_QuizMenu")
            try checkTotal(score-835)
            show("TForm_Records")
            try require(root.find("Label_Score")?.string("Caption") == String(score) &&
                        root.find("DIBI_BigAward")?.visible == (score >= 900),"Records threshold at \(score)")
            show("TForm_Award")
            let deadline = Date().addingTimeInterval((awardScalePlayer?.duration ?? 0)+3)
            while awardScalePlayer?.isPlaying == true || audio == nil {
                try require(Date() < deadline,"Award timeout at \(score)")
                RunLoop.current.run(until:Date().addingTimeInterval(0.02))
            }
            try require(root.find("Label_Score")?.string("Caption") == String(score) &&
                        root.find("DIBBS_Print")?.enabled == (score >= 900),"Award threshold at \(score)")
            stopCourseAudio()
        }
        print("Quiz replay crossed Bronze from 900 to 899 in Records and Award")
        let priorLanguage = selectedSourceLanguage
        defer { selectedSourceLanguage = priorLanguage; sourceLanguageFiles.removeAll() }
        for language in [92,7,2,32,33] {
            selectedSourceLanguage = language
            sourceLanguageFiles.removeAll()
            let study = Set((1...44).filter { language != 92 || !(16...17).contains($0) })
            let expected = study.subtracting([4,5,6,7,11])
            for mode in ["Easy","Hard"] {
                section = "Words"
                show("TForm_Words" + mode)
                try require(Set(practiceOrder) == study && Set(wordsOrder) == expected && Set(gameChoices).isSubset(of:expected) && expected.contains(gameAnswer),"Filtered Words choices")
                for category in 0...8 {
                    section = "Quiz"; quizCategory = category
                    show("TForm_Quiz" + mode)
                    var reference = Set<QuizCard>()
                    for (offset, count) in [44,41,12,18,20,36,49,24].enumerated() {
                        let group = offset+1
                        if category != 0 && category != group { continue }
                        var ids = group == 1 ? expected : Set(1...count)
                        if category == 0 && language == 32 && group == 3 { ids.subtract([2,3,12]) }
                        if category == 0 && language == 33 && group == 4 { ids.subtract([3,6]) }
                        for id in ids { reference.insert(QuizCard(category:group,id:id)) }
                    }
                    try require(Set(quizPool) == reference && quizPool.count == reference.count,
                                "Quiz catalog language \(language) category \(category) \(mode)")
                    gameGeneration += 1
                    quizSpreadSize = mode == "Hard" ? 11 : 10
                    startQuizRound()
                    gameGeneration += 1
                    try require(quizCards.count == quizSpreadSize && Set(quizCards).count == quizSpreadSize &&
                        Set(quizPool + quizCards) == reference, "Filtered maximum spread")
                }
            }
        }
        print("Quiz menu checks passed: all 18 buttons, eight-topic mixed pools, icons, first spreads and matching score rows.")
    }
}
