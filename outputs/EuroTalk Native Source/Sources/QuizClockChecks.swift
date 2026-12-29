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
        // TalkNow.exe 0054fcf4, indexed by number of cards on the table.
        try require(Self.quizCoverAngles == [0,42,73,99,127,162,203,238,265,290,320,359],
                    "Quiz cover angles differ from the Windows table")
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
        for form in ["TForm_QuizEasy","TForm_QuizHard"] {
            show(form); gameGeneration += 1
            quizCards = Array(quizPool.prefix(3)); quizRemaining = [0,1,2]
            quizTargetSlot = 0
            sayQuizTarget()
            try require(root.find("DIBIS_Drum")?.visible == true, "WaitUser shows the drum on "+form)
            func captureIdle(_ label: String) throws {
                guard let path = ProcessInfo.processInfo.environment["EUROTALK_IDLE_CAPTURES"] else { return }
                let folder = URL(fileURLWithPath:path, isDirectory:true)
                try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
                try exportSnapshot(to:folder.appendingPathComponent(form+"-"+label+".png").path)
            }
            try captureIdle("start")
            for (choice,frame) in [1,1,2,4,5,12,1].enumerated() {
                let name = choice == 6 ? "DIBIS_Drum" : "DIBIS_Head"
                playQuizIdle(choice,serial:quizTimerSerial)
                wait(0.15)
                try require(root.find(name)?.number("ImageIndex") == Double(frame), "Idle frame on "+form)
                try captureIdle(String(choice))
                sayQuizTarget()
                try require(root.find(name)?.number("ImageIndex") == 0, "Replay resets idle pose")
            }
            answerQuiz(0)
            try require(root.find("DIBIS_Drum")?.visible == false, "Answer hides drum")
            gameGeneration += 1
        }
        print("Quiz idle checks passed for all seven choices in both modes.")
        show("TForm_QuizHard")
        gameGeneration += 1 // Cancel the automatic initial deal.
        defer { gameGeneration += 1; quizClockTesting = false; gameTesting = false }
        let folder = URL(fileURLWithPath: "/tmp/eurotalk-clock-art")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for angle in [0.0, 90, 180, 359] {
            quizCoverAngle = angle
            try exportSnapshot(to: folder.appendingPathComponent("angle-\(Int(angle)).png").path)
        }
        quizSpreadSize = 4; quizCoverAngle = Self.quizCoverAngles[4]
        quizPreviewClock.reset(seconds: 4); quizPreviewCounting = true
        try require(displayedQuizCoverAngle == 127, "Memory preview begins at the dealt-card angle")
        quizPreviewClock.reset(seconds: 2)
        try require(displayedQuizCoverAngle == 63.5, "Memory preview uses the full spread duration")
        quizPreviewCounting = false
        quizTimedMode = true; quizSpreadSize = 7
        quizCards = Array(quizPool.prefix(3)); quizRemaining = [0, 1, 2]
        quizTargetSlot = 0; quizAnswerClock.reset(seconds: 0.3)
        sayQuizTarget()
        wait(0.1)
        let beforeRepeat = quizAnswerClock.remaining()
        sayQuizTarget()
        try require(quizAnswerClock.remaining() <= beforeRepeat, "Repeat replenished the timer")
        wait(0.9)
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
            wait(1.1)
            try require(!gameBusy && quizAnswerClock.remaining() < beforeAnswer,
                        "Answer must resume the existing budget")
            try require(gameScore == (correct ? 3 : 1), "Answer score changed incorrectly")
            quizAnswerClock.pause(); quizTimerSerial += 1
        }
        for hard in [false, true] {
            show(hard ? "TForm_QuizHard" : "TForm_QuizEasy")
            gameGeneration += 1
            quizSpreadSize = 3; quizCards = Array(quizPool.prefix(3))
            quizCoverAngle = Self.quizCoverAngles[3]
            for slot in 1...3 {
                root.find("DIBIS_Card\(slot)")?.properties["Visible"] = true
                root.find("DIBI_Pic\(slot)")?.properties["Visible"] = true
                root.find("DIBIS_Num\(slot)")?.properties["Visible"] = true
            }
            beginQuizUndeal()
            try require(root.find("DIBIS_RArm")?.number("ImageIndex") == 1,
                        "First card uses original right-arm pose")
            wait(0.12)
            try require(root.find("DIBIS_Card1")?.visible == false && root.find("DIBIS_Card2")?.visible == true,
                        "Cards must be removed sequentially")
            try require(root.find("DIBIS_Num3")?.visible == false && root.find("DIBIS_Num2")?.visible == true,
                        "Dealt-card counter must decrease sequentially")
            try require(quizCoverAngle == Self.quizCoverAngles[hard ? 3 : 2],
                        "Only Easy cover follows the decreasing dealt count")
            wait(0.52)
            try require(quizSpreadSize == 4 && root.find("DIBIS_Num1")?.visible == false,
                        "Undeal must finish before starting the next spread")
            try exportSnapshot(to: folder.appendingPathComponent(hard ? "hard-undealt.png" : "easy-undealt.png").path)
            gameGeneration += 1
        }
        print("Quiz clock checks passed: repeat, correct/wrong feedback, shared budget, timeout and stale callbacks.")
        print("Quiz undeal checks passed: original arm pose, ordered removal, number counter and Easy cover.")
        try runQuizFeedbackChecks()
    }
}

extension CourseView {
    func checkTimedSpreads(checkTransition: Bool) throws {
        func require(_ ok: Bool, _ message: String) throws {
            if !ok { throw NSError(domain: "QuizTimeout", code: quizSpreadSize,
                userInfo: [NSLocalizedDescriptionKey: "Spread \(quizSpreadSize): \(message)"]) }
        }
        func waitFor(_ message: String, _ condition: () -> Bool) throws {
            let end = Date().addingTimeInterval(22)
            while !condition() && Date() < end {
                RunLoop.current.run(until: Date().addingTimeInterval(0.02))
            }
            try require(condition(), message)
        }
        try require(playbackVolume == 0, "diagnostic mute missing")
        gameTesting = false
        quizCategory = 0
        show("TForm_QuizHard")
        gameGeneration += 1
        if checkTransition {
            quizSpreadSize = 6
            gameScore = 10
            gameHasAnswered = true
            startQuizRound()
            func faceUp() -> Set<Int> {
                Set((0..<11).filter { root.find("DIBI_Pic\($0+1)")?.visible == true })
            }
            try waitFor("no memory preview") { self.quizPreviewCounting }
            try require(faceUp() == Set(0..<6) && gameBusy, "incomplete preview")
            let preview = ProcessInfo.processInfo.systemUptime
            try waitFor("preview stuck") { !self.quizPreviewCounting }
            try require(ProcessInfo.processInfo.systemUptime - preview >= 5.9, "short memory preview")
            var solved = Set<Int>()
            for turn in 0..<5 {
                try waitFor("memory input locked") { !self.gameBusy }
                try require(faceUp() == solved && !quizClockHasStarted && !quizTimedMode &&
                            gameScore == 10+turn && quizRemaining == Set(0..<6).subtracting(solved),
                            "memory turn \(turn)")
                try require(solved.insert(quizTargetSlot).inserted, "duplicate target")
                answerQuiz(quizTargetSlot)
            }
            try waitFor("no change signal") {
                self.audio?.url?.lastPathComponent == "dingding.wav" && self.audio?.isPlaying == true
            }
            try require(quizTimedMode && quizSpreadSize == 7 && gameBusy && gameScore == 15 &&
                        faceUp().isEmpty && audio?.volume == 0, "change signal state")
            try waitFor("no timed question") { !self.gameBusy }
            try require(quizClockHasStarted && !quizPreviewCounting && faceUp() == Set(0..<7) &&
                        quizRemaining == Set(0..<7) && gameScore == 15, "first timed question")
            print("Quiz memory to timed transition passed")
            return
        }
        quizTimedMode = true
        quizSpreadSize = 7
        gameScore = 12
        gameHasAnswered = true
        let weights = quizAdaptiveWeights
        startQuizRound()
        for size in 7...11 {
            try waitFor("no question") { !self.gameBusy && self.quizClockHasStarted }
            try require(quizSpreadSize == size && quizRemaining.count == size, "unexpected deal")
            let target = quizTargetSlot
            let budget = Double(Int(Self.quizCoverAngles[size])*1000/31)/1000
            try require(abs(quizAnswerClock.remaining()-budget) < 0.2, "wrong initial budget")
            RunLoop.current.run(until: Date().addingTimeInterval(0.4))
            let left = quizAnswerClock.remaining()
            sayQuizTarget()
            try require(gameBusy && audio?.volume == 0, "repeat did not lock input silently")
            try waitFor("repeat stuck") { !self.gameBusy }
            try require(quizTargetSlot == target && abs(quizAnswerClock.remaining()-left) < 0.2, "repeat changed target or time")
            try waitFor("no timeout signal") { self.audio?.url?.lastPathComponent == "gong.wav" && self.audio?.isPlaying == true }
            try require(gameBusy && audio?.volume == 0 && displayedQuizCoverAngle < 1, "timeout state")
            answerQuiz(target)
            try waitFor("undeal stuck") { self.quizSpreadSize != size }
            try require(quizSpreadSize == size+1 && quizRemaining.isEmpty && gameScore == 12 && quizAdaptiveWeights == weights, "timeout changed progress")
            try require(quizShowingResult == (size == 11), "wrong result transition")
            print("Timed spread \(size) passed")
            fflush(stdout)
        }
    }
}

extension CourseView {
    func checkQuizDealTiming() throws {
        guard diagnosticLaunch, playbackVolume == 0 else { throw NSError(domain:"Muted test",code:1) }
        defer { quizDealProbe = nil; gameGeneration += 1; stopCourseAudio(); endQuizWait() }
        // Signed pose numbers from the Easy/Hard Windows arm tables.
        let poses = [1,-1,2,3,-2,4,-3,5,-4,6,-5]
        for hard in [false,true] {
            quizCategory = 0
            show(hard ? "TForm_QuizHard" : "TForm_QuizEasy")
            gameGeneration += 1
            quizSpreadSize = hard ? 11 : 10
            quizTimedMode = hard
            func now() -> Double { ProcessInfo.processInfo.systemUptime }
            func wait(_ condition: () -> Bool) throws {
                let deadline = now()+6
                while !condition() && now()<deadline {
                    RunLoop.current.run(until:Date().addingTimeInterval(0.005))
                }
                if !condition() { throw NSError(domain:"Deal timeout",code:quizSpreadSize) }
            }
            var durations = [Double]()
            var starts = [Int:Double](), finishes = [Int:Double]()
            quizDealProbe = { slot,done in
                if done { finishes[slot] = now() } else { starts[slot] = now() }
            }
            var prior = now()
            startQuizRound()
            for slot in 0..<quizSpreadSize {
                let suffix = String(slot+1)
                let back = root.find("DIBIS_Card"+suffix)!
                let face = root.find("DIBI_Pic"+suffix)!
                let num = root.find("DIBIS_Num"+suffix)!
                let right = root.find("DIBIS_RArm")!, left = root.find("DIBIS_LArm")!
                try wait { back.visible }
                guard let began = starts[slot] else { throw NSError(domain:"Missing deal entry",code:slot) }
                guard !face.visible, !num.visible, back.number("ImageIndex") == Double(slot*3),
                      right.number("ImageIndex") == Double(max(0,poses[slot])),
                      left.number("ImageIndex") == Double(max(0,-poses[slot])),
                      !hard || slot == 0 || began-prior >= 0.299 else {
                    throw NSError(domain:"Initial pose",code:slot)
                }
                try wait { back.number("ImageIndex") == Double(slot*3+1) }
                try wait { face.visible }
                guard let finish = finishes[slot] else { throw NSError(domain:"Missing deal exit",code:slot) }
                prior = finish
                durations.append(prior-began)
                guard prior-began >= 0.299, num.visible, back.number("ImageIndex") == Double(slot*3+2),
                      left.number("ImageIndex") == 0, right.number("ImageIndex") == 0,
                      quizCoverAngle == Self.quizCoverAngles[slot+1] else {
                    throw NSError(domain:"Deal exit",code:slot)
                }
                if !hard {
                    guard audio?.url?.lastPathComponent == quizCards[slot].sound, audio?.volume == 0 else {
                        throw NSError(domain:"Deal recording",code:slot)
                    }
                }
            }
            print("Deal",hard,durations); fflush(stdout)
        }
    }
}

extension CourseView {
    func checkMemoryTurns() throws {
        guard diagnosticLaunch, playbackVolume == 0 else { throw NSError(domain:"Mute required",code:1) }
        defer { stopCourseAudio(); endQuizWait(); gameGeneration += 1 }
        func now() -> Double { ProcessInfo.processInfo.systemUptime }
        func require(_ value:Bool,_ label:String) throws {
            if !value { throw NSError(domain:"Memory "+label,code:quizSpreadSize) }
        }
        func wait(_ condition: () -> Bool) throws {
            let end = now()+10
            while !condition() && now()<end { RunLoop.current.run(until:Date().addingTimeInterval(0.004)) }
            try require(condition(),"timeout")
        }
        quizCategory = 0
        for size in 2...6 {
            show("TForm_QuizHard"); gameGeneration += 1
            quizSpreadSize = size
            startQuizRound()
            try wait { self.quizPreviewCounting }
            let start = now()
            let faces = (1...size).map { root.find("DIBI_Pic"+String($0))! }
            let cards = (1...size).map { root.find("DIBIS_Card"+String($0))! }
            try require(faces.allSatisfy { $0.visible } && gameBusy,"preview")
            activate(cards[0])
            try require(!gameHasAnswered && quizRemaining.count == size,"early input")
            try wait { !self.quizPreviewCounting }
            let first = now()
            try require(first-start >= Double(size)-0.05 && quizCoverAngle == 0,"preview duration")
            for slot in 0..<size {
                try wait { !faces[slot].visible }
                try require(faces.indices.allSatisfy { faces[$0].visible == ($0 > slot) } && gameBusy,"turn order")
                try wait { cards[slot].number("ImageIndex") == Double(slot*3+1) }
                activate(cards[slot])
                try require(!gameHasAnswered && gameScore == 0,"turn input")
                try wait { cards[slot].number("ImageIndex") == Double(slot*3) }
            }
            let turned = now()
            try require(turned-first >= Double(size)*0.1-0.02,"turn duration")
            try require(audio?.url?.lastPathComponent == quizCards[quizTargetSlot].sound && audio?.volume == 0,"prompt")
            try wait { !self.gameBusy }
            try require(!quizClockHasStarted && !quizTimedMode && quizRemaining.count == size,"answer state")
            print("Memory",size,first-start,turned-first); fflush(stdout)
        }
    }
}
