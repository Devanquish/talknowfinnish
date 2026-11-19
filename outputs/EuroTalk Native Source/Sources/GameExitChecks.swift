import AppKit

extension CourseView {
    func runGameExitChecks() throws {
        func require(_ value: Bool, _ message: String) throws {
            if !value { throw NSError(domain:"GameExitCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        gameTesting = true
        defer { gameGeneration += 1; gameTesting = false }
        var checked = 0
        for topic in sections {
            for mode in ["Easy","Hard"] {
                section = topic
                show("TForm_\(topic)Menu")
                if topic == "Quiz" { selectQuizMenuSide(mode == "Hard" ? 1 : 0) }
                let buttonName = topic == "Quiz" ? "DIBBS_\(mode)9" : "DIBBS_\(mode)"
                guard let enter = root.find(buttonName) else {
                    throw NSError(domain:"GameExitCheck",code:2,userInfo:[NSLocalizedDescriptionKey:buttonName+" in "+screen])
                }
                activate(enter)
                try require(isNativeGame,"Menu enters a game: \(topic) \(mode)")
                let game = screen
                let scoreKey = topic == "Quiz" ? "\(game)-0" :
                    (["Words","Phrases"].contains(topic) ? "\(game)-\(topic)" : game)
                gameScore = 3
                gameHasAnswered = true // Fixture represents an already answered game.
                var staleCallbackRan = false
                later(0) { staleCallbackRan = true }
                audioQueue = ["pending-question"]
                audioCompletion = { staleCallbackRan = true }
                guard let quit = root.find("DIBButton_Quit") else { throw NSError(domain:"GameExitCheck",code:3) }
                if topic == "Quiz" { gameBusy = false }
                activate(quit)
                if topic == "Quiz" {
                    try require(screen == game && quizShowingResult,"Answered Quiz exits through its result")
                    completeQuizFinale()
                }
                try require(screen == "TForm_\(topic)Menu","Original stop destination: \(game)")
                try require(currentLearner?.bestScores[scoreKey] == 3,"Result saved in the correct topic/mode: \(game)")
                try require(audio == nil && audioQueue.isEmpty && audioCompletion == nil,"Exit clears old narration")
                RunLoop.current.run(until:Date(timeIntervalSinceNow:0.01))
                try require(!staleCallbackRan,"Exited game cannot advance later")
                // Normal completion also routes automatically, including shared
                // Words/Phrases and Food/Body/Shopping forms.
                activate(root.find(buttonName)!)
                gameGeneration += 1
                gameHasAnswered = true; gameScore = 4
                finishHardGame()
                try require(screen == game,"Result is presented before completion")
                completeGameFinale()
                try require(screen == "TForm_\(topic)Menu" && gameFinaleFinished,"Finale returns to its own menu")
                try require(currentLearner?.bestScores[scoreKey] == 4,"Finale preserves its completed result")
                checked += 1
            }
        }
        print("Game exit checks passed: \(checked) menu/game/return routes, score destinations, narration cleanup and stale callback cancellation. Original transition timing remains unverified.")
    }
}
