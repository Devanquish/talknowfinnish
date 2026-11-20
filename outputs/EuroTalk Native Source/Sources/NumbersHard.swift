import AppKit

// TForm_NumbersHard 005184dc–00518bf0. The numbered roulette table and ten
// prizes are original form artwork; the answer is selected via PaintBox 1–20.
extension CourseView {
    func startNumbersHard() {
        section = "Numbers"; gameQuestion = 0; gameScore = 0; gameAsked = []
        gameBusy = true; easyVoice = "m"
        numberPrizeHomes = (1...10).map { number in
            guard let prize = root.find("DIBI_Prize\(number)") else { return [0,0] }
            return [prize.number("Left"),prize.number("Top")]
        }
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_Bottle", "DIBI_Cork", "DIBIS_Spin"] {
            root.find(name)?.properties["Visible"] = false
        }
        for number in 1...10 { root.find("DIBI_Prize\(number)")?.properties["Visible"] = false }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        easyPause { self.nextNumbersHardQuestion() }
    }
    func nextNumbersHardQuestion() {
        guard gameQuestion < 10 else { finishNumbersHard() ; return }
        let remaining = Array(1...20).filter { !gameAsked.contains($0) }
        gameAnswer = weightedNumber(remaining); gameAsked.insert(gameAnswer)
        firstAttempt = true; gameBusy = true
        root.find("DIBI_Tick")?.properties["Visible"] = false
        root.find("DIBI_Cross")?.properties["Visible"] = false
        root.find("DIBIS_Spin")?.properties["Visible"] = true
        updateGameScore(); needsDisplay = true
        gameAudio(["spin.wav"]) {
            self.root.find("DIBIS_Spin")?.properties["Visible"] = false
            self.sayNumbersHardQuestion()
        }
    }
    func weightedNumber(_ candidates: [Int]) -> Int {
        var ticket = Int.random(in: 0..<candidates.reduce(0) { $0 + (numberWeights[$1] ?? 100) })
        for id in candidates {
            ticket -= numberWeights[id] ?? 100
            if ticket < 0 { return id }
        }
        return candidates.last!
    }
    func sayNumbersHardQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        easyVoice = voice ?? (easyVoice == "m" ? "f" : "m")
        playNativeGameQuestion(["\(easyVoice)nu\(gameAnswer).aif"])
    }
    func answerNumbersHard(_ chosen: Int) {
        guard !gameBusy, gameQuestion < 10, (1...20).contains(chosen),
              let cell = root.find("PaintBox\(chosen)"),
              let prize = root.find("DIBI_Prize\(gameQuestion+1)") else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = chosen == gameAnswer
        if firstAttempt {
            let weight = numberWeights[gameAnswer] ?? 100
            numberWeights[gameAnswer] = correct ? max(1,weight*71/100) : min(800,weight*2)
            firstAttempt = false
        }
        let homeX = numberPrizeHomes[gameQuestion][0], homeY = numberPrizeHomes[gameQuestion][1]
        let cellX = cell.number("Left") + (cell.number("Width")-prize.number("Width"))/2
        let cellY = cell.number("Top") + cell.number("Height") - prize.number("Height")
        prize.properties["Left"] = cellX; prize.properties["Top"] = cellY
        prize.properties["Visible"] = true; needsDisplay = true
        gameAudio(["click.wav"]) {
            if correct {
                let mark = self.root.find("DIBI_Tick")
                mark?.properties["Left"] = cell.number("Left")
                mark?.properties["Top"] = cell.number("Top") - 40
                mark?.properties["Visible"] = true
                self.playRightFeedback(voice: self.easyVoice, mark: mark) {
                    self.animateNative(0.5, update: { progress in
                        prize.properties["Left"] = cellX+(homeX-cellX)*progress
                        prize.properties["Top"] = cellY+(homeY-cellY)*progress
                    }, done: {
                        self.incrementGamePoints(5) {
                            self.gameQuestion += 1; self.nextNumbersHardQuestion()
                        }
                    })
                }
            } else {
                let mark = self.root.find("DIBI_Cross")
                mark?.properties["Left"] = cell.number("Left")
                mark?.properties["Top"] = cell.number("Top") - 40
                mark?.properties["Visible"] = true
                self.gameAudio(["\(self.easyVoice)nu\(chosen).aif"]) {
                    // NoEntry (00518998) applies the penalty before its audio ends.
                    self.gameScore = max(0,self.gameScore-2); self.updateGameScore()
                    self.gameAudio(["\(self.easyVoice)no\(Int.random(in:1...4)).aif"]) {
                        self.easyPause {
                            // NoExit (005189b8) hides the prize after ExtraTime500.
                            mark?.properties["Visible"] = false
                            prize.properties["Visible"] = false
                            prize.properties["Left"] = homeX; prize.properties["Top"] = homeY
                            self.sayNumbersHardQuestion()
                        }
                    }
                }
            }
        }
    }
    func finishNumbersHard() {
        gameBusy = true
        root.find("DIBI_Bottle")?.properties["Visible"] = true
        root.find("DIBI_Cork")?.properties["Visible"] = true
        gameAudio(["pop.wav"]) {
            self.root.find("DIBI_Bottle")?.properties["Visible"] = false
            self.root.find("DIBI_Cork")?.properties["Visible"] = false
            self.finishHardGame()
        }
    }
}
