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
        show("TForm_QuizMenu")
        learnerProfiles = []; currentProfileID = nil
        show("TForm_QuizEasy"); gameGeneration += 1
        show("TForm_QuizMenu")
        try require(learnerProfiles.isEmpty,"An untouched quiz must not create a learner record")
        print("Quiz result checks passed: all 18 category/difficulty routes preserve old scores on untouched exit; actual wrong answers save zero; repeat/invalid clicks do not count.")
    }
}
