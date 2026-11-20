import AppKit

// TForm_NumbersEasy 005229f4–0052365c. All twenty answer tiles, five original
// chip designs and the safe sprite are read from the original disc.
extension CourseView {
    func startNumbersEasy() {
        section = "Numbers"; gameQuestion = 0; gameScore = 0; gameAsked = []
        gameBusy = true; easyVoice = "m"
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBIS_Safe", "DIBIS_Spin"] {
            root.find(name)?.properties["Visible"] = false
        }
        for i in 1...4 { root.find("DIBI_Item\(i)")?.properties["Visible"] = false }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        numberChips = []
        for i in 0..<50 {
            let chip = Element(["name":"NativeChip\(i+1)","className":"TDIBImage",
                                "properties":["Left":0,"Top":0,"Width":52,"Height":32,"Visible":false,
                                              "DIBImageList":"DIBVIL_General","IndexMain.DIBIndex":7+i%5],
                                "children":[]])
            root.children.append(chip); numberChips.append(chip)
        }
        easyPause { self.nextNumbersEasyQuestion() }
    }
    func nextNumbersEasyQuestion() {
        guard gameQuestion < 10 else { finishNumbersEasy(); return }
        let remaining = Array(1...20).filter { !gameAsked.contains($0) }
        gameAnswer = weightedNumber(remaining); gameAsked.insert(gameAnswer)
        gameChoices = Array((1...20).filter { $0 != gameAnswer }.shuffled().prefix(3)) + [gameAnswer]
        gameChoices.shuffle(); firstAttempt = true; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross"] { root.find(name)?.properties["Visible"] = false }
        let positions: [(Double,Double)] = [(439,234),(542,234),(427,318),(554,318)]
        for i in 0..<4 {
            let item = root.find("DIBI_Item\(i+1)")
            item?.properties["Left"] = positions[i].0; item?.properties["Top"] = positions[i].1
            item?.properties["Visible"] = false
            if let image = numbersEasyAssets[String(gameChoices[i])] { replaceAsset(i+1,image) }
        }
        updateGameScore(); revealNumber(0)
    }
    func revealNumber(_ slot: Int) {
        guard slot < 4 else { shuffleNumbersEasy(); return }
        root.find("DIBI_Item\(slot+1)")?.properties["Visible"] = true
        easyVoice = easyVoice == "m" ? "f" : "m"; needsDisplay = true
        gameAudio(["\(easyVoice)nu\(gameChoices[slot]).aif"]) {
            self.easyPause { self.revealNumber(slot+1) }
        }
    }
    func shuffleNumbersEasy() {
        let originals: [(Double,Double)] = [(439,234),(542,234),(427,318),(554,318)]
        let destinations = originals.shuffled()
        root.find("DIBIS_Spin")?.properties["Visible"] = true
        gameAudio(["spin.wav"]) {
            self.animateNative(0.25, update: { progress in
                for slot in 0..<4 {
                    let item = self.root.find("DIBI_Item\(slot+1)")
                    item?.properties["Left"] = originals[slot].0+(destinations[slot].0-originals[slot].0)*progress
                    item?.properties["Top"] = originals[slot].1+(destinations[slot].1-originals[slot].1)*progress
                }
            }, done: {
                self.root.find("DIBIS_Spin")?.properties["Visible"] = false
                self.sayNumbersEasyQuestion()
            })
        }
    }
    func sayNumbersEasyQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        easyVoice = voice ?? (easyVoice == "m" ? "f" : "m")
        playNativeGameQuestion(["\(easyVoice)nu\(gameAnswer).aif"])
    }
    func answerNumbersEasy(_ slot: Int) {
        guard !gameBusy, gameQuestion < 10, gameChoices.indices.contains(slot),
              let choice = root.find("DIBI_Item\(slot+1)") else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = gameChoices[slot] == gameAnswer
        if firstAttempt {
            let weight = numberWeights[gameAnswer] ?? 100
            numberWeights[gameAnswer] = correct ? max(1,weight*71/100) : min(800,weight*2)
            firstAttempt = false
        }
        let mark = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")
        mark?.properties["Left"] = choice.number("Left") + (choice.number("Width")-(mark?.number("Width") ?? 0))/2
        mark?.properties["Top"] = choice.number("Top") + (choice.number("Height")-(mark?.number("Height") ?? 0))/2
        mark?.properties["Visible"] = true; needsDisplay = true
        if correct {
            stageNumberChips(at: choice)
            playRightFeedback(voice: easyVoice, mark: mark) {
                self.awardNumberChips(5) {
                    self.gameQuestion += 1; self.nextNumbersEasyQuestion()
                }
            }
        } else {
            gameAudio(["\(easyVoice)nu\(gameChoices[slot]).aif"]) {
                mark?.properties["Visible"] = false
                self.gameAudio(["\(self.easyVoice)no\(Int.random(in:1...4)).aif"]) {
                    // NoExit begins chip deductions after No ExtraTime500.
                    self.easyPause {
                        self.deductNumberChips(min(2,self.gameScore)) {
                            self.sayNumbersEasyQuestion()
                        }
                    }
                }
            }
        }
    }
    func stageNumberChips(at choice: Element) {
        for offset in 0..<min(5,50-gameScore) {
            let chip = numberChips[gameScore+offset]
            chip.properties["Left"] = choice.number("Left") + (choice.number("Width")-chip.number("Width"))/2
            chip.properties["Top"] = choice.number("Top") - Double(offset*6)
            chip.properties["Visible"] = true
        }
        needsDisplay = true
    }
    func awardNumberChips(_ remaining: Int, done: @escaping () -> Void) {
        guard remaining > 0, gameScore < 50 else { done(); return }
        let chip = numberChips[gameScore]
        let heap = root.find("DIBI_Heap\((gameScore/10)%5+1)")
        let targetX = (heap?.number("Left") ?? 150) + ((heap?.number("Width") ?? 52)-chip.number("Width"))/2
        let targetY = (heap?.number("Top") ?? 270) - Double((gameScore%10)*6)
        let startX = chip.number("Left"), startY = chip.number("Top")
        animateNative(0.18, update: { progress in
            chip.properties["Left"] = startX+(targetX-startX)*progress
            chip.properties["Top"] = startY+(targetY-startY)*progress
        }, done: {
            self.gameScore += 1; self.updateGameScore()
            self.gameAudio(["click.wav"]) { self.awardNumberChips(remaining-1,done:done) }
        })
    }
    func deductNumberChips(_ remaining: Int, done: @escaping () -> Void) {
        guard remaining > 0, gameScore > 0 else { done(); return }
        gameScore -= 1; numberChips[gameScore].properties["Visible"] = false
        updateGameScore()
        gameAudio(["click.wav"]) { self.deductNumberChips(remaining-1,done:done) }
    }
    func finishNumbersEasy() {
        gameBusy = true
        guard let safe = root.find("DIBIS_Safe") else { finishHardGame(); return }
        safe.properties["Visible"] = true
        animateNative(1.4, update: { progress in
            safe.properties["ImageIndex"] = min(6,Int(progress*7))
        }, done: {
            for chip in self.numberChips { chip.properties["Visible"] = false }
            safe.properties["Visible"] = false
            self.finishHardGame()
        })
    }
}
