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
                try enter(); gameBusy = false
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
                gameGeneration += 1
                show("TForm_\(topic)Menu")
                try require(currentLearner?.bestScores[key] == 0,"An answered zero replaces the old score: \(form)")
            }
        }
        print("Game result checks passed: all 18 non-quiz routes preserve old scores after narration-only exits and save zero after an actual wrong answer.")
    }
}
