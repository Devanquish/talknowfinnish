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
        try require(root.find("DIBIS_Light20")?.visible == false,
                    "Body quiz must not mark Phrases complete")
        try require(root.find("DIBIS_Light25")?.visible == true && root.find("DIBIS_Light30")?.visible == true,
                    "Body and Numbers quiz results must light their own menu rows")
        print("Quiz learning checks passed: weighted draws, first attempts, category isolation, bounds, persisted weights and fresh round pools.")
        print("Quiz menu mapping checks passed: Body and Numbers indicators, no Phrases quiz.")
    }
}
