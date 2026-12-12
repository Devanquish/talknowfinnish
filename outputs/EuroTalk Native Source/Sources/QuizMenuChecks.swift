import AppKit

extension CourseView {
    func runQuizMenuChecks() throws {
        func require(_ condition: Bool, _ message: String) throws {
            if !condition { throw NSError(domain: "QuizMenuCheck", code: 1,
                userInfo: [NSLocalizedDescriptionKey: message]) }
        }
        gameTesting = true
        defer { gameGeneration += 1; gameTesting = false }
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
                gameHasAnswered = true // The supplied score represents an answered game.
                recordGameResult()
                try require(currentLearner?.bestScores["TForm_Quiz\(mode)-\(category)"] == gameScore,
                            "Result must be recorded under the selected category")
                show("TForm_QuizMenu")
                try require(root.find("Label_\(mode)\(buttonIndex)")?.string("Caption") == String(gameScore),
                            "Quiz menu must display the result in its matching row")
            }
        }
        let priorLanguage = selectedSourceLanguage
        defer { selectedSourceLanguage = priorLanguage; sourceLanguageFiles.removeAll() }
        for language in [92,7,2] {
            selectedSourceLanguage = language
            sourceLanguageFiles.removeAll()
            let expected = Set((1...44).filter { language != 92 || !(16...17).contains($0) })
            for mode in ["Easy","Hard"] {
                section = "Words"
                show("TForm_Words" + mode)
                try require(Set(wordsOrder) == expected && Set(gameChoices).isSubset(of:expected) && expected.contains(gameAnswer),"Filtered Words choices")
                for category in [1,0] {
                    section = "Quiz"; quizCategory = category
                    show("TForm_Quiz" + mode)
                    let words = Set(quizPool.filter { $0.category == 1 }.map { $0.id })
                    try require(words == expected && Set(quizPool) == Set(quizCatalogForCurrentCategory()),"Filtered Quiz start and refill")
                    if category == 0 {
                        try require(quizPool.contains { $0.category == 2 && $0.id == 16 },"Food remains available")
                    }
                }
            }
        }
        print("Quiz menu checks passed: all 18 buttons, eight-topic mixed pools, icons, first spreads and matching score rows.")
    }
}
