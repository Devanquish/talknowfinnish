import AppKit

// TForm_TimeEasy 0051d0cc–0051d7a4. The ten arm reveal positions below were
// recovered from TalkNow.exe's table at VA 0054ff7c (0 is a sentinel).
extension CourseView {
    private var watchRevealWidths: [Double] { [407,474,542,607,673,740,807,875,939,990] }
    func startTimeEasy() {
        section = "Time"; gameQuestion = 0; gameScore = 0; gameAsked = []
        gameBusy = true; easyVoice = "f"
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_ThumbUp"] {
            root.find(name)?.properties["Visible"] = false
        }
        root.find("DIBI_BigArm")?.properties["NativeClipWidth"] = 0.0
        root.find("EtCM_FemaleSpeaker")?.properties["Visible"] = true
        easyPause { self.nextTimeEasyQuestion() }
    }
    func nextTimeEasyQuestion() {
        guard gameQuestion < 10 else { finishTimeEasy(); return }
        let unused = Array(1...12).filter { !gameAsked.contains($0) }
        let answerSlot = lessonRandom.draw(in:0..<4)
        gameAnswer = weightedTime(unused); gameAsked.insert(gameAnswer)
        gameChoices = lessonRandom.choices(pool:Array(1...12), answer:gameAnswer, slot:answerSlot, count:4)
        firstAttempt = true; gameBusy = true
        root.find("DIBI_Tick")?.properties["Visible"] = false
        root.find("DIBI_Cross")?.properties["Visible"] = false
        updateGameScore()
        moveClockHands(gameChoices.map { ($0-1)*3 }) { self.sayTimeEasyQuestion() }
    }
    // Both StartQuestion states advance on ettEndAnim, after the last hand stops.
    func moveClockHands(_ targets: [Int], done: @escaping () -> Void) {
        let moves: [(Element,Int,Int)] = targets.enumerated().compactMap { slot, target in
            guard let hand = root.find("DIBIS_Hands\(slot+1)") else { return nil }
            let start = Int(hand.number("ImageIndex"))
            return start == target ? nil : (hand,start,target)
        }
        var pending = moves.count
        guard pending > 0 else { done(); return }
        for (hand,start,target) in moves {
            animateNative(Double(abs(target-start))*0.01, update: { fraction in
                hand.properties["ImageIndex"] = start + Int(Double(target-start)*fraction)
            }, done: {
                hand.properties["ImageIndex"] = target
                pending -= 1
                if pending == 0 { done() }
            })
        }
    }
    func weightedTime(_ candidates: [Int]) -> Int {
        var ticket = lessonRandom.draw(in: 0..<candidates.reduce(0) { $0 + (timeWeights[$1] ?? 100) })
        for id in candidates {
            ticket -= timeWeights[id] ?? 100
            if ticket < 0 { return id }
        }
        return candidates.last!
    }
    func sayTimeEasyQuestion() {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        playNativeGameQuestion(["ft\(gameAnswer).aif"])
    }
    func answerTimeEasy(_ slot: Int) {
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
            playRightFeedback(voice: "f", mark: mark) {
                guard let arm = self.root.find("DIBI_BigArm") else { return }
                let start = arm.number("NativeClipWidth")
                let end = self.watchRevealWidths[self.gameQuestion]
                self.animateNative(0.2, update: { fraction in
                    arm.properties["NativeClipWidth"] = start+(end-start)*fraction
                }, done: {
                    self.incrementGamePoints(5) {
                        self.gameQuestion += 1; self.nextTimeEasyQuestion()
                    }
                })
            }
        } else {
            playWrongFeedback(word: "ft\(gameChoices[slot]).aif", voice: "f", mark: mark) {
                self.sayTimeEasyQuestion()
            }
        }
    }
    func finishTimeEasy() {
        gameBusy = true
        guard let thumb = root.find("DIBI_ThumbUp") else { finishHardGame(); return }
        func blink(_ count: Int) {
            thumb.properties["Visible"] = true; self.needsDisplay = true
            self.later(0.4) {
                // Third ThumbsUp exits directly to ShowScore, without ThumbsDown.
                if count == 1 { self.finishHardGame(); return }
                thumb.properties["Visible"] = false; self.needsDisplay = true
                self.later(0.4) { blink(count-1) }
            }
        }
        blink(3)
    }
}
