import AppKit

// TForm_TimeHard 0051e1d8–0051e904. The 36 answer-to-sprite indices come
// directly from the TalkNow.exe table at VA 0054ffa4.
extension CourseView {
    private var timeHardFrames: [Int] {
        [0,0,3,6,9,12,15,18,21,24,27,30,33,13,7,16,4,19,22,1,25,28,31,23,26,10,29,34,14,32,20,35,17,2,5,8,11]
    }
    func startTimeHard() {
        section = "Time"; gameQuestion = 0; gameScore = 0; gameAsked = []
        gameBusy = true; easyVoice = "m"
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score"] { root.find(name)?.properties["Visible"] = false }
        for i in 1...10 { root.find("DIBI_Clock\(i)")?.properties["Visible"] = false }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        easyPause { self.nextTimeHardQuestion() }
    }
    func nextTimeHardQuestion() {
        guard gameQuestion < 10 else { finishHardGame(); return }
        let unused = Array(1...36).filter { !gameAsked.contains($0) }
        let answerSlot = lessonRandom.draw(in:0..<4)
        gameAnswer = weightedTime(unused); gameAsked.insert(gameAnswer)
        gameChoices = lessonRandom.choices(pool:Array(1...36), answer:gameAnswer, slot:answerSlot, count:4)
        firstAttempt = true; gameBusy = true
        root.find("DIBI_Tick")?.properties["Visible"] = false
        root.find("DIBI_Cross")?.properties["Visible"] = false
        updateGameScore()
        moveClockHands(gameChoices.map { timeHardFrames[$0] }) { self.sayTimeHardQuestion() }
    }
    func sayTimeHardQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        easyVoice = voice ?? (easyVoice == "m" ? "f" : "m")
        playNativeGameQuestion(["\(easyVoice)t\(gameAnswer).aif"])
    }
    func answerTimeHard(_ slot: Int) {
        guard !gameBusy, gameQuestion < 10, gameChoices.indices.contains(slot),
              let hand = root.find("DIBIS_Hands\(slot+1)") else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = gameChoices[slot] == gameAnswer
        if firstAttempt {
            let weight = timeWeights[gameAnswer] ?? 100
            timeWeights[gameAnswer] = correct ? max(1,weight*71/100) : min(800,weight*2)
            firstAttempt = false
        }
        let mark = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")
        mark?.centerFeedback(over: hand)
        mark?.properties["Visible"] = true; needsDisplay = true
        if correct {
            playRightFeedback(voice: easyVoice, mark: mark) {
                self.collectTimeClock()
            }
        } else {
            playWrongFeedback(word: "\(easyVoice)t\(gameChoices[slot]).aif", voice: easyVoice, mark: mark) {
                self.sayTimeHardQuestion()
            }
        }
    }
    func collectTimeClock() {
        let itemNumber = gameQuestion+1
        guard let clock = root.find("DIBI_Clock\(itemNumber)") else { return }
        // ShowClockEntry 0051e774 inserts the round at (previousCount+1) div 2.
        // Chronological odd rounds grow from the left, even rounds from the right.
        let ordered = Array(stride(from:1,through:itemNumber,by:2)) +
                      Array(stride(from:itemNumber - itemNumber%2,through:2,by:-2))
        let moves: [(Element,Double,Double,Double,Double)] = ordered.enumerated().compactMap { index, round in
            guard let item = root.find("DIBI_Clock\(round)") else { return nil }
            let targetX = Double((index+1)*531/(ordered.count+1)+240 - Int(item.number("Width"))/2)
            let targetY = 536-item.number("Height")
            return (item,item.number("Left"),item.number("Top"),targetX,targetY)
        }
        animateNative(0.2, update: { progress in
            for (item,fromX,fromY,toX,toY) in moves {
                item.properties["Left"] = fromX+(toX-fromX)*progress
                item.properties["Top"] = fromY+(toY-fromY)*progress
            }
        }, done: {
            // ShowClockExit 0051e834 reveals the new clock after the row settles.
            clock.properties["Visible"] = true
            self.needsDisplay = true
            self.incrementGamePoints(5) {
                self.gameQuestion += 1; self.nextTimeHardQuestion()
            }
        })
    }
    func checkTimeRounds(in folder:URL) throws {
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer { stopCourseAudio(); gameTesting = false; gameGeneration += 1 }
        func check(_ ok:Bool,_ what:String) throws {
            if !ok { throw NSError(domain:"TimeRounds",code:gameQuestion,userInfo:[NSLocalizedDescriptionKey:what]) }
        }
        let table = practiceTables["time"]!
        // Minute-hand directions read from ClockHandStrip.png. Frames within
        // each hour are not necessarily in the Practice menu's minute order.
        let minutes = [0,40,15, 0,20,30, 0,10,45, 0,15,20, 0,5,30, 0,15,55,
                       0,25,45, 0,30,5, 0,45,10, 0,50,20, 0,55,40, 0,25,50]
        let ids = minutes.enumerated().map { frame,minute -> Int in
            let start = (frame/3)*6
            return stride(from:start,to:start+6,by:2).first { table[$0] == minute }.map { table[$0+1] } ?? 0
        }
        try check(Set(ids) == Set(1...36) && ids.enumerated().allSatisfy { timeHardFrames[$0.element] == $0.offset },"All clock frames match Practice")
        for hard in [false,true] {
            gameTesting = true
            let mode = hard ? "Hard" : "Easy"
            section = "Time"; show("TForm_TimeMenu")
            activate(root.find("DIBBS_\(mode)")!)
            var expected = [Int]()
            for round in 1...10 {
                try check(gameQuestion == round-1 && !gameBusy && gameChoices.count == 4,"Ready for next time")
                try exportSnapshot(to:folder.appendingPathComponent(mode+"-\(round).png").path)
                for (slot,id) in gameChoices.enumerated() {
                    let hand = root.find("DIBIS_Hands\(slot+1)")!
                    let frame = Int(hand.number("ImageIndex"))
                    try check(hand.visible && ids.indices.contains(frame) && ids[frame] == id,"Hand and question mismatch")
                    let rect = hitRegions.first { $0.0 === hand }!.1
                    let point = NSPoint(x:rect.midX,y:rect.midY)
                    try check(hitRegions.reversed().first { $0.1.contains(point) && canActivate($0.0) }?.0 === hand,"Clock obscured")
                }
                gameTesting = false
                if hard { sayTimeHardQuestion() } else { sayTimeEasyQuestion() }
                try check(audio?.url?.lastPathComponent == "\(easyVoice)t\(gameAnswer).aif","Time prompt recording")
                let sample = gameChoices + [gameAnswer]
                try JSONEncoder().encode(sample).write(to:folder.appendingPathComponent(mode+"-\(round).json"))
                stopCourseAudio(); gameTesting = true
                let slot = gameChoices.firstIndex(of:gameAnswer)!
                activate(root.find("DIBIS_Hands\(slot+1)")!)
                try check(gameScore == round*5,"Score")
                if hard {
                    expected.insert(round,at:round/2)
                    for (index,n) in expected.enumerated() {
                        let clock = root.find("DIBI_Clock\(n)")!
                        let centre = Int(clock.number("Left")) + Int(clock.number("Width"))/2
                        try check(clock.visible && centre == 240 + 531*(index+1)/(round+1) &&
                                  clock.number("Top")+clock.number("Height") == 536,"Clock row \(round) item \(n)")
                    }
                }
            }
        }
        gameTesting = false; show("TForm_TimeHard"); gameGeneration += 1
        collectTimeClock()
        let clock = root.find("DIBI_Clock1")!
        try check(!clock.visible && gameScore == 0,"Reward hidden during motion")
        RunLoop.current.run(until:Date().addingTimeInterval(0.3))
        try check(clock.visible && gameScore > 0,"Reward visible on completion")
        print("Time checks passed: 36 frames, 80 clock choices, 20 prompts, 55 reward positions and delayed reveal.")
    }
}
