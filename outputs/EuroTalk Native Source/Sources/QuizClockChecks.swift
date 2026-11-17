import AppKit

extension CourseView {
    func runQuizClockChecks() throws {
        func require(_ condition: Bool, _ message: String) throws {
            if !condition { throw NSError(domain: "QuizClockCheck", code: 1,
                userInfo: [NSLocalizedDescriptionKey: message]) }
        }
        func wait(_ seconds: Double) {
            RunLoop.current.run(until: Date().addingTimeInterval(seconds))
        }
        var clock = QuizAnswerClock()
        clock.reset(seconds: 5)
        clock.resume(now: 10)
        clock.pause(now: 12)
        try require(clock.remaining(now: 100) == 3, "Speech must not consume paused time")
        clock.resume(now: 100)
        clock.resume(now: 101)
        try require(clock.remaining(now: 102) == 1, "Resume must preserve the remaining budget")
        clock.pause(now: 110)
        try require(clock.remaining(now: 120) == 0, "Expired budget clamps to zero")

        gameTesting = true; quizClockTesting = true; quizCategory = 0
        show("TForm_QuizHard")
        gameGeneration += 1 // Cancel the automatic initial deal.
        defer { gameGeneration += 1; quizClockTesting = false; gameTesting = false }
        quizTimedMode = true; quizSpreadSize = 7
        quizCards = Array(quizPool.prefix(3)); quizRemaining = [0, 1, 2]
        quizTargetSlot = 0; quizAnswerClock.reset(seconds: 0.3)
        sayQuizTarget()
        wait(0.1)
        let beforeRepeat = quizAnswerClock.remaining()
        sayQuizTarget()
        try require(quizAnswerClock.remaining() <= beforeRepeat, "Repeat replenished the timer")
        wait(0.25)
        try require(quizSpreadSize == 8 && quizRemaining.isEmpty, "Timeout must advance exactly one spread")
        gameGeneration += 1 // Cancel scheduled next deal.
        wait(0.1)
        try require(quizSpreadSize == 8, "Stale timer advanced twice")

        for correct in [true, false] {
            quizSpreadSize = 7; quizRemaining = [0, 1, 2]; quizTargetSlot = 0
            quizAnswerClock.reset(seconds: 2); gameScore = 2
            sayQuizTarget(); wait(0.1)
            let beforeAnswer = quizAnswerClock.remaining()
            answerQuiz(correct ? 0 : 1)
            let paused = quizAnswerClock.remaining()
            wait(0.2)
            try require(quizAnswerClock.remaining() == paused, "Feedback consumed answer time")
            wait(correct ? 0.6 : 0.7)
            try require(!gameBusy && quizAnswerClock.remaining() < beforeAnswer,
                        "Answer must resume the existing budget")
            try require(gameScore == (correct ? 3 : 1), "Answer score changed incorrectly")
            quizAnswerClock.pause(); quizTimerSerial += 1
        }
        print("Quiz clock checks passed: repeat, correct/wrong feedback, shared budget, timeout and stale callbacks.")
    }
}
