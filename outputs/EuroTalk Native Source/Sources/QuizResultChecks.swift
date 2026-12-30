import AppKit

extension CourseView {
    func runQuizResultChecks() throws {
        func require(_ value: Bool, _ message: String) throws {
            if !value { throw NSError(domain:"QuizResultCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        gameTesting = true
        defer { gameGeneration += 1; gameTesting = false }
        learnerProfiles = []; currentProfileID = nil
        for hard in [false,true] {
            let form = "TForm_Quiz" + (hard ? "Hard" : "Easy")
            for category in 0...8 {
                quizCategory = category; show(form); gameGeneration += 1
                // Fixture: a previously completed result, then a fresh visit.
                gameHasAnswered = true; gameScore = 7; recordGameResult()
                show("TForm_QuizMenu"); show(form); gameGeneration += 1
                let key = "\(form)-\(category)"
                answerQuiz(-1)
                try require(!gameHasAnswered,"Invalid/blocked clicks are not answers")
                guard let quit = root.find("DIBButton_Quit") else { throw NSError(domain:"QuizResultCheck",code:2) }
                activate(quit)
                try require(currentLearner?.bestScores[key] == 7,"Opening and leaving preserves previous result")
                show(form); gameGeneration += 1
                quizCards = Array(quizPool.prefix(2)); quizRemaining = [0,1]
                quizTargetSlot = 0; gameBusy = false
                sayQuizTarget()
                try require(!gameHasAnswered,"Repeating a question is not an answer")
                answerQuiz(1)
                try require(gameHasAnswered,"Wrong answers still count as an attempted game")
                gameGeneration += 1 // Isolate persistence from the pending feedback animation.
                show("TForm_QuizMenu")
                try require(currentLearner?.bestScores[key] == 0,"An answered zero-score game replaces the old result")
            }
        }
        for hard in [false,true] {
            quizCategory = 0
            show(hard ? "TForm_QuizHard" : "TForm_QuizEasy")
            gameGeneration += 1
            gameHasAnswered = true
            gameBusy = false
            let layers = ["DIBIS_Card1", "DIBI_Pic1", "DIBIS_Card2", "DIBI_Pic2"]
            for name in layers { root.find(name)?.properties["Visible"] = name != "DIBI_Pic2" }
            requestQuizExit()
            try require(quizShowingResult && gameBusy, "Early quiz score blocks new answers")
            try checkResultClicks()
            for name in layers {
                try require(root.find(name)?.visible == (name != "DIBI_Pic2"), "Keep dealt card state "+name)
            }
            completeQuizFinale()
        }
        // Exercise pending exit during actual asynchronous right/wrong feedback.
        // Diagnostic audio completes synchronously, but card/actor animations run.
        for hard in [false,true] {
            for correct in [false,true] {
                let form = "TForm_Quiz" + (hard ? "Hard" : "Easy")
                quizCategory = 0; show(form); gameGeneration += 1
                quizCards = Array(quizPool.prefix(3)); quizRemaining = [0,1,2]
                quizTargetSlot = 0; gameBusy = false
                answerQuiz(correct ? 0 : 1)
                guard let quit = root.find("DIBButton_Quit") else { throw NSError(domain:"QuizResultCheck",code:3) }
                activate(quit)
                try require(quizQuitRequested && screen == form && !quizShowingResult,
                            "Exit waits for the active answer feedback")
                let deadline = Date().addingTimeInterval(4)
                while !quizShowingResult && Date() < deadline {
                    RunLoop.current.run(until:Date().addingTimeInterval(0.02))
                }
                try require(quizShowingResult && screen == form,"Deferred exit reaches score presentation")
                try checkResultClicks()
                try require(gameScore == (correct ? 1 : 0),"Accepted answer finishes before the result")
                let generation = gameGeneration
                activate(quit)
                try require(screen == form && gameGeneration == generation,"Repeated quit does not interrupt finale")
                completeQuizFinale()
                try require(screen == "TForm_QuizMenu","Finished routes back to Quiz menu")
                try require(currentLearner?.bestScores["\(form)-0"] == (correct ? 1 : 0),"Deferred result persisted")
            }
        }
        show("TForm_QuizMenu")
        learnerProfiles = []; currentProfileID = nil
        show("TForm_QuizEasy"); gameGeneration += 1
        show("TForm_QuizMenu")
        try require(learnerProfiles.isEmpty,"An untouched quiz must not create a learner record")
        print("Quiz result checks passed: all 18 category/difficulty routes preserve old scores on untouched exit; actual wrong answers save zero; repeat/invalid clicks do not count; right/wrong feedback defers exit through the finale in both games.")
    }
}
