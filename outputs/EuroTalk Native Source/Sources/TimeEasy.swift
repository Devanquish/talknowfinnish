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
        nextTimeEasyQuestion()
    }
    func nextTimeEasyQuestion() {
        guard gameQuestion < 10 else { finishTimeEasy(); return }
        let unused = Array(1...12).filter { !gameAsked.contains($0) }
        gameAnswer = weightedTime(unused); gameAsked.insert(gameAnswer)
        gameChoices = Array((1...12).filter { $0 != gameAnswer }.shuffled().prefix(3)) + [gameAnswer]
        gameChoices.shuffle(); firstAttempt = true; gameBusy = true
        root.find("DIBI_Tick")?.properties["Visible"] = false
        root.find("DIBI_Cross")?.properties["Visible"] = false
        updateGameScore()
        var longest = 0.0
        for i in 0..<4 {
            guard let hand = root.find("DIBIS_Hands\(i+1)") else { continue }
            let from = Int(hand.number("ImageIndex"))
            let to = (gameChoices[i]-1)*3
            let duration = Double(abs(to-from))*0.01
            longest = max(longest,duration)
            animateNative(max(0.01,duration), update: { fraction in
                hand.properties["ImageIndex"] = from + Int(Double(to-from)*fraction)
            }, done: {
                hand.properties["ImageIndex"] = to
            })
        }
        later(longest+0.05) { self.sayTimeEasyQuestion() }
    }
    func weightedTime(_ candidates: [Int]) -> Int {
        var ticket = Int.random(in: 0..<candidates.reduce(0) { $0 + (timeWeights[$1] ?? 100) })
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
        mark?.properties["Left"] = hand.number("Left") + (hand.number("Width")-(mark?.number("Width") ?? 0))/2
        mark?.properties["Top"] = hand.number("Top") + (hand.number("Height")-(mark?.number("Height") ?? 0))/2
        mark?.properties["Visible"] = true; needsDisplay = true
        if correct {
            gameAudio(["fyes\(Int.random(in:1...4)).aif"]) {
                mark?.properties["Visible"] = false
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
            gameAudio(["ft\(gameChoices[slot]).aif", "fno\(Int.random(in:1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.gameScore = max(0,self.gameScore-2); self.updateGameScore()
                self.easyPause { self.sayTimeEasyQuestion() }
            }
        }
    }
    func finishTimeEasy() {
        gameBusy = true
        guard let thumb = root.find("DIBI_ThumbUp") else { finishHardGame(); return }
        func blink(_ count: Int) {
            if count == 0 { thumb.properties["Visible"] = false; self.finishHardGame(); return }
            thumb.properties["Visible"] = true; self.needsDisplay = true
            self.later(0.3) {
                thumb.properties["Visible"] = false; self.needsDisplay = true
                self.later(0.3) { blink(count-1) }
            }
        }
        blink(3)
    }
}
