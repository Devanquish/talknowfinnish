import AppKit

// TForm_TimeHard 0051e1d8–0051e904. The 36 answer-to-sprite indices come
// directly from the TalkNow.exe table at VA 0054ffa4.
extension CourseView {
    private var timeHardFrames: [Int] {
        [0,0,3,6,9,12,15,18,21,24,27,30,33,13,7,16,4,19,22,1,25,28,31,23,26,10,29,34,14,32,20,35,17,2,5,8,11]
    }
    func startTimeHard() {
        section = "Time"; gameQuestion = 0; gameScore = 0; gameAsked = []
        timeHardEarned = []; gameBusy = true; easyVoice = "m"
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score"] { root.find(name)?.properties["Visible"] = false }
        for i in 1...10 { root.find("DIBI_Clock\(i)")?.properties["Visible"] = false }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        nextTimeHardQuestion()
    }
    func nextTimeHardQuestion() {
        guard gameQuestion < 10 else { finishHardGame(); return }
        let unused = Array(1...36).filter { !gameAsked.contains($0) }
        gameAnswer = weightedTime(unused); gameAsked.insert(gameAnswer)
        gameChoices = Array((1...36).filter { $0 != gameAnswer }.shuffled().prefix(3)) + [gameAnswer]
        gameChoices.shuffle(); firstAttempt = true; gameBusy = true
        root.find("DIBI_Tick")?.properties["Visible"] = false
        root.find("DIBI_Cross")?.properties["Visible"] = false
        updateGameScore()
        var longest = 0.0
        for slot in 0..<4 {
            guard let hand = root.find("DIBIS_Hands\(slot+1)") else { continue }
            let from = Int(hand.number("ImageIndex")), to = timeHardFrames[gameChoices[slot]]
            let duration = Double(abs(to-from))*0.01
            longest = max(longest,duration)
            animateNative(max(0.01,duration), update: { fraction in
                hand.properties["ImageIndex"] = from + Int(Double(to-from)*fraction)
            }, done: { hand.properties["ImageIndex"] = to })
        }
        later(longest+0.05) { self.sayTimeHardQuestion() }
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
        mark?.properties["Left"] = hand.number("Left") + (hand.number("Width")-(mark?.number("Width") ?? 0))/2
        mark?.properties["Top"] = hand.number("Top") + (hand.number("Height")-(mark?.number("Height") ?? 0))/2
        mark?.properties["Visible"] = true; needsDisplay = true
        if correct {
            gameAudio(["\(easyVoice)yes\(Int.random(in:1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.collectTimeClock(from: hand)
            }
        } else {
            gameAudio(["\(easyVoice)t\(gameChoices[slot]).aif", "\(easyVoice)no\(Int.random(in:1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.gameScore = max(0,self.gameScore-2); self.updateGameScore()
                self.easyPause { self.sayTimeHardQuestion() }
            }
        }
    }
    func collectTimeClock(from hand: Element) {
        let itemNumber = gameQuestion+1
        guard let clock = root.find("DIBI_Clock\(itemNumber)") else { return }
        timeHardEarned.append(gameAnswer)
        clock.properties["Left"] = hand.number("Left") + (hand.number("Width")-clock.number("Width"))/2
        clock.properties["Top"] = hand.number("Top") + (hand.number("Height")-clock.number("Height"))/2
        clock.properties["Visible"] = true
        let ordered = timeHardEarned.sorted()
        let moves: [(Element,Double,Double,Double,Double)] = ordered.enumerated().compactMap { index, id in
            guard let round = gameAskedOrderForClock(id), let item = root.find("DIBI_Clock\(round)") else { return nil }
            let targetX = Double((index+1)*531/(ordered.count+1)+240) - item.number("Width")/2
            let targetY = 536-item.number("Height")
            return (item,item.number("Left"),item.number("Top"),targetX,targetY)
        }
        animateNative(0.2, update: { progress in
            for (item,fromX,fromY,toX,toY) in moves {
                item.properties["Left"] = fromX+(toX-fromX)*progress
                item.properties["Top"] = fromY+(toY-fromY)*progress
            }
        }, done: {
            self.incrementGamePoints(5) {
                self.gameQuestion += 1; self.nextTimeHardQuestion()
            }
        })
    }
    func gameAskedOrderForClock(_ id: Int) -> Int? {
        guard let index = timeHardEarned.firstIndex(of:id) else { return nil }
        return index+1
    }
}
