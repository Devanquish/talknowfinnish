import AppKit

extension CourseView {
    func runQuizLearningChecks() throws {
        func require(_ condition: Bool, _ message: String) throws {
            if !condition { throw NSError(domain: "QuizLearningCheck", code: 1,
                userInfo: [NSLocalizedDescriptionKey: message]) }
        }
        let weights = [1, 100, 800]
        var frequencies = [0, 0, 0]
        for ticket in 0..<weights.reduce(0, +) {
            frequencies[Self.quizWeightedIndex(weights, ticket: ticket)] += 1
        }
        try require(frequencies == weights, "Each word must occupy exactly its weight in the draw")
        try require(Self.quizTopics[4] == "Body" && Self.quizTopics[5] == "Numbers" && !Self.quizTopics.contains("Phrases"),
                    "Original category table skips Phrases and maps sc to Numbers")
        gameTesting = true; quizCategory = 1
        show("TForm_QuizEasy"); gameGeneration += 1
        defer { gameGeneration += 1; gameTesting = false }
        quizCards = [QuizCard(category: 1, id: 1), QuizCard(category: 2, id: 1)]
        quizTargetSlot = 0; quizAdaptiveWeights = [:]; quizAttemptRecorded = false
        recordQuizAttempt(correct: false)
        try require(quizWeight(quizCards[0]) == 200 && quizWeight(quizCards[1]) == 100,
                    "Mistakes update the requested word, not another category")
        recordQuizAttempt(correct: true)
        try require(quizWeight(quizCards[0]) == 200, "Retries must not change the first-attempt result")
        quizAttemptRecorded = false; recordQuizAttempt(correct: true)
        try require(quizWeight(quizCards[0]) == 142, "Successful first attempt applies original integer reduction")
        quizAdaptiveWeights[1] = [1: 800]; quizAttemptRecorded = false
        recordQuizAttempt(correct: false)
        try require(quizWeight(quizCards[0]) == 800, "Upper weight limit")
        quizAdaptiveWeights[1] = [1: 1]; quizAttemptRecorded = false
        recordQuizAttempt(correct: true)
        try require(quizWeight(quizCards[0]) == 1, "Lower weight limit")

        let savedProfiles = learnerProfiles, savedID = currentProfileID
        defer { learnerProfiles = savedProfiles; currentProfileID = savedID }
        let now = Date()
        learnerProfiles = [LearnerProfile(id: "quiz-learning-check", name: "Check", createdAt: now,
                                         lastUsed: now, sessions: 1, bestScores: [:])]
        currentProfileID = learnerProfiles[0].id
        quizAdaptiveWeights = [1: [1: 142], 2: [1: 200]]
        saveQuizAdaptiveWeights(at: 0)
        let url = diagnosticDirectory.appendingPathComponent("quiz-learning-check.json")
        try LearnerStore.save(learnerProfiles, to: url)
        learnerProfiles = try LearnerStore.load(url)
        try require(restoredAdaptiveWeights(for: "Words")[1] == 142 && restoredAdaptiveWeights(for: "Food")[1] == 200,
                    "Quiz learning must persist in the matching lesson categories")

        let total = quizCatalogForCurrentCategory().count
        quizSpreadSize = 3
        for _ in 0..<2 {
            startQuizRound(); gameGeneration += 1
            try require(Set(quizCards).count == 3 && quizPool.count == total-3,
                        "Every spread starts from the full catalog without duplicate cards")
        }
        learnerProfiles[0].bestScores = ["TForm_QuizEasy-4": 1, "TForm_QuizHard-5": 1]
        show("TForm_Menu")
        let topics = ["Words","Food","Colours","Phrases","Body","Numbers","Time","Shopping","Countries"]
        for (row,topic) in topics.enumerated() {
            let light = "DIBIS_Light"+String(row*5+5)
            try require(root.find(light)?.visible == false,"Quiz cannot mark a print job")
            finishStudyPrint(success:false,topic:topic,learnerID:currentProfileID)
            try require(currentLearner?.bestScores["TForm_Print-"+topic] == nil,"Cancelled print")
            finishStudyPrint(success:true,topic:topic,learnerID:currentProfileID)
            configureMenuProgressLights()
            try require(root.find(light)?.visible == true,"Print indicator "+topic)
            show("TForm_"+topic+"Menu")
            try require(root.find("DIBI_PrintTick")?.visible == true,"Print tick "+topic)
            try require(root.find("DIBI_EasyScore")?.visible == false && root.find("DIBI_HardScore")?.visible == false,"Unplayed games "+topic)
            show("TForm_Menu")
        }
        let saved = try LearnerStore.load(learnerStoreURL)
        try require(saved.first?.total == 2 && saved.first?.bestScores.count == 11,"Print marks persist without adding points")
        for lamp in 1...45 {
            try require(root.find("DIBIS_Light"+String(lamp))?.visible == (lamp%5 == 0),"Only print lights should be on")
        }
        if let folder = ProcessInfo.processInfo.environment["EUROTALK_LAMP_AUDIT"] {
            for lamp in 1...45 {
                root.find("DIBIS_Light"+String(lamp))?.properties["Visible"] = true
            }
            try exportSnapshot(to: folder + "/lights.png")
        }
        // A mistake in a lesson must affect the same word in a mixed Quiz.
        // Confirm that the updated Quiz result survives disk reload back into Hard.
        learnerProfiles = [LearnerProfile(id:"transfer",name:"Transfer",createdAt:now,
                                          lastUsed:now,sessions:1,bestScores:[:])]
        currentProfileID = "transfer"
        let transferTopics = ["Words","Food","Colours","Body","Numbers","Time","Shopping","Countries"]
        let handlers: [(Int) -> Void] = [answerWordsEasy,answerEasyGame,answerColoursEasy,answerBodyEasy,
                                         answerNumbersEasy,answerTimeEasy,answerShoppingEasy,answerCountriesEasy]
        for (index,topic) in transferTopics.enumerated() {
            section = topic
            show("TForm_"+topic+"Menu")
            guard let easy = root.find("DIBBS_Easy") else { throw NSError(domain:topic,code:1) }
            activate(easy)
            let id = gameAnswer
            guard let wrong = gameChoices.firstIndex(where:{ $0 != id }) else {
                throw NSError(domain:topic+" distractor",code:2)
            }
            handlers[index](wrong)
            try require(gameHasAnswered,"Wrong answer accepted in "+topic)
            show("TForm_QuizMenu")
            try require(restoredAdaptiveWeights(for:topic) == [id:200],"Lesson mistake in "+topic)
            quizCategory = 0
            show("TForm_QuizEasy")
            gameGeneration += 1
            let target = QuizCard(category:index+1,id:id)
            try require(quizPool.contains(target) && quizWeight(target) == 200,"Mixed Quiz transfer "+topic)
            quizCards = [target] + Array(quizPool.filter { $0 != target }.prefix(2))
            quizRemaining = [0,1,2]
            quizTargetSlot = 0
            quizAttemptRecorded = false
            gameBusy = false
            answerQuiz(0)
            try require(gameHasAnswered && quizWeight(target) == 142,"Quiz correction in "+topic)
            show("TForm_QuizMenu")
            learnerProfiles.removeAll()
            loadLearnerProfiles()
            section = topic
            show("TForm_"+topic+"Menu")
            guard let hard = root.find("DIBBS_Hard") else { throw NSError(domain:topic,code:3) }
            activate(hard)
            let active = [wordsWeights,self.weights,coloursWeights,bodyWeights,numberWeights,timeWeights,
                          shoppingWeights,countriesWeights][index]
            try require(active == [id:142],"Restored Quiz learning in "+topic+" Hard")
            show("TForm_Menu")
        }
        print("Easy mistake to mixed Quiz correction to reloaded Hard passed for eight topics.")
        print("Quiz learning checks passed: weighted draws, first attempts, category isolation, bounds, persisted weights and fresh round pools.")
        print("All 45 lamps passed simulated print completion, cancellation and quiz isolation checks.")
    }
}
