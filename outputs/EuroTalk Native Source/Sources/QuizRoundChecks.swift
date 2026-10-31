import AppKit

extension CourseView {
    func runQuizFinaleChecks(to folder:URL) throws {
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        gameTesting = true; quizCategory = 0
        for hard in [false,true] {
            let label = hard ? "Hard" : "Easy"
            show("TForm_Quiz"+label)
            gameScore = hard ? 55 : 45
            updateQuizScore()
            quizSpreadSize = hard ? 12 : 11
            finishQuiz()
            guard let parent = root.find("DIBImageContainer1"),
                  let score = root.find("DIBI_Score"), parent.children.last === score else {
                throw NSError(domain:"QuizFinaleCheck",code:1,userInfo:[NSLocalizedDescriptionKey:"Original score-front stacking"])
            }
            try exportSnapshot(to:folder.appendingPathComponent(label.lowercased()+"-perfect.png").path)
        }
        gameTesting = false
        print("Quiz finale checks passed: score artwork is in front of the host in both games.")
    }
    func runQuizRoundChecks(to folder:URL) throws {
        func require(_ value:Bool,_ message:String) throws {
            if !value { throw NSError(domain:"QuizRoundCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        gameTesting = true; quizCategory = 0
        for hard in [false,true] {
            let label = hard ? "Hard" : "Easy"
            let finalSpread = hard ? 11 : 10
            show("TForm_Quiz"+label)
            var answers:[Int:Int] = [:]
            var observedSpread = 0
            let deadline = Date().addingTimeInterval(240)
            while quizSpreadSize <= finalSpread && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.025))
                if quizSpreadSize != observedSpread {
                    observedSpread = quizSpreadSize
                    FileHandle.standardOutput.write(Data(("Quiz "+label+" spread "+String(observedSpread)+"\n").utf8))
                }
                if !gameBusy, quizRemaining.count > 1 {
                    let spread = quizSpreadSize
                    answers[spread,default:0] += 1
                    answerQuiz(quizTargetSlot)
                }
            }
            try require(quizSpreadSize > finalSpread,"Complete "+label+" quiz before deadline")
            for spread in 2...finalSpread {
                try require(answers[spread] == spread-1,"Original answer count for "+label+" spread "+String(spread))
            }
            let expected = hard ? 55 : 45
            try require(gameScore == expected,"Original perfect-game score "+String(expected))
            try require(root.find("DIBI_Score")?.visible == true,"Final result screen displayed")
            let recording = hard ? "applause.wav" : "msc45.aif"
            try require(FileManager.default.fileExists(atPath:resources.appendingPathComponent("audio/"+recording).path),"Original perfect-score recording exists")
            try exportSnapshot(to:folder.appendingPathComponent(label.lowercased()+"-perfect.png").path)
            FileHandle.standardOutput.write(Data(("Quiz "+label+" passed: "+String(expected)+" answers/points.\n").utf8))
        }
        gameTesting = false
    }
}
