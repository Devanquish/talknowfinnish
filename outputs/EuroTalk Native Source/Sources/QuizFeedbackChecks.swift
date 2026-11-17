import AppKit

extension CourseView {
    func runQuizFeedbackChecks() throws {
        func require(_ condition: Bool, _ message: String) throws {
            if !condition { throw NSError(domain: "QuizFeedbackCheck", code: 1,
                userInfo: [NSLocalizedDescriptionKey: message]) }
        }
        func wait(_ seconds: Double) { RunLoop.current.run(until: Date().addingTimeInterval(seconds)) }
        quizClockTesting = false
        for mode in 0...2 {
            for correct in [true, false] {
                show(mode == 0 ? "TForm_QuizEasy" : "TForm_QuizHard")
                gameGeneration += 1
                quizTimedMode = mode == 2; quizSpreadSize = 3
                quizCards = Array(quizPool.prefix(3)); quizRemaining = [0, 1, 2]
                quizTargetSlot = 0; gameScore = 2; gameBusy = false
                for slot in 1...3 {
                    root.find("DIBIS_Card\(slot)")?.properties["Visible"] = true
                    root.find("DIBIS_Card\(slot)")?.properties["ImageIndex"] = (slot-1)*3 + (mode == 1 ? 0 : 2)
                    root.find("DIBI_Pic\(slot)")?.properties["Visible"] = mode != 1
                }
                let slot = correct ? 0 : 1
                answerQuiz(slot)
                wait(mode == 1 ? 0.32 : 0.02)
                let marker = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")!
                let card = root.find("DIBIS_Card\(slot+1)")!
                try require(gameScore == 2, "Score must wait for the reaction")
                try require(marker.visible, "Reaction marker must be visible")
                try require(marker.number("Left") + marker.number("Width")/2 == card.number("Left") + card.number("Width")/2,
                            "Reaction marker must be centered on the selected card")
                try require(root.find("DIBIS_Head")?.number("ImageIndex") == (correct ? 10 : 8), "Reaction starts with original head frame")
                wait(0.21)
                try require(root.find("DIBIS_Head")?.number("ImageIndex") == (correct ? 11 : 9), "Reaction must animate beyond its first frame")
                wait(1.0)
                try require(!gameBusy && gameScore == (correct ? 3 : 1), "Reaction must finish and apply score once")
                try require(card.visible, "Answered cards stay on the table until Undeal")
                let faceUp = correct ? mode == 1 : mode != 1
                try require(root.find("DIBI_Pic\(slot+1)")?.visible == faceUp, "Original face-up state after answer")
                try require(quizRemaining.contains(slot) != correct, "Only correct answers leave the selectable set")
                try require(!marker.visible, "Reaction marker must be hidden after animation")
                gameGeneration += 1
            }
        }
        print("Quiz feedback checks passed: six answer routes, head frames, marker position, scoring and retained card faces.")
    }
}
