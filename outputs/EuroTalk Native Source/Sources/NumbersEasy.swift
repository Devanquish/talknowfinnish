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
            (root.find("DIBImageContainer1") ?? root).children.append(chip); numberChips.append(chip)
        }
        easyPause { self.nextNumbersEasyQuestion() }
    }
    func nextNumbersEasyQuestion() {
        // 00523410 NextEntry clears the four tiles even on the last
        // round, before 00523478 decides whether to open the safe.
        let positions: [(Double,Double)] = [(439,234),(542,234),(427,318),(554,318)]
        for i in 0..<4 {
            let item = root.find("DIBI_Item\(i+1)")
            item?.properties["Left"] = positions[i].0; item?.properties["Top"] = positions[i].1
            item?.properties["Visible"] = false
            item?.properties["Width"] = 43
            item?.properties["Height"] = 29
        }
        guard gameQuestion < 10 else { finishNumbersEasy(); return }
        let remaining = Array(1...20).filter { !gameAsked.contains($0) }
        let answerSlot = lessonRandom.draw(in:0..<4)
        gameAnswer = weightedNumber(remaining); gameAsked.insert(gameAnswer)
        gameChoices = lessonRandom.choices(pool:Array(1...20), answer:gameAnswer, slot:answerSlot, count:4)
        firstAttempt = true; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross"] { root.find(name)?.properties["Visible"] = false }
        for i in 0..<4 {
            if let image = numbersEasyAssets[String(gameChoices[i])] { replaceAsset(i+1,image) }
        }
        updateGameScore(); revealNumber(0)
    }
    func revealNumber(_ slot: Int) {
        guard slot < 4 else { shuffleNumbersEasy(); return }
        root.find("DIBI_Item\(slot+1)")?.properties["Visible"] = true
        easyVoice = easyVoice == "m" ? "f" : "m"; needsDisplay = true
        gameAudio(["\(easyVoice)sc\(gameChoices[slot]).aif"]) {
            self.easyPause { self.revealNumber(slot+1) }
        }
    }
    func shuffleNumbersEasy() {
        let originals: [(Double,Double)] = [(439,234),(542,234),(427,318),(554,318)]
        let destinations = self.lessonRandom.permutation(originals)
        animateNative(0.25, update: { progress in
            for slot in 0..<4 {
                let item = self.root.find("DIBI_Item\(slot+1)")
                item?.properties["Left"] = originals[slot].0+(destinations[slot].0-originals[slot].0)*progress
                item?.properties["Top"] = originals[slot].1+(destinations[slot].1-originals[slot].1)*progress
            }
        }, done: {})
        playNumberSpin { self.sayNumbersEasyQuestion() }
    }
    func playNumberSpin(_ done: @escaping () -> Void) {
        let spinner = root.find("DIBIS_Spin")
        spinner?.properties["Visible"] = true
        spinner?.properties["ImageIndex"] = 0
        var running = true
        func advance() {
            guard running else { return }
            spinner?.properties["ImageIndex"] = 1 - Int(spinner?.number("ImageIndex") ?? 0)
            self.needsDisplay = true
            self.later(0.1,advance)
        }
        if !gameTesting { later(0.1,advance) }
        gameAudio(["spin.wav"]) {
            running = false
            spinner?.properties["Visible"] = false
            self.needsDisplay = true
            done()
        }
    }
    func sayNumbersEasyQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        easyVoice = voice ?? (easyVoice == "m" ? "f" : "m")
        playNativeGameQuestion(["\(easyVoice)sc\(gameAnswer).aif"])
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
        mark?.centerFeedback(over: choice)
        mark?.properties["Visible"] = true; needsDisplay = true
        if correct {
            stageNumberChips(at: choice)
            playRightFeedback(voice: easyVoice, mark: mark) {
                self.awardNumberChips(5) {
                    self.gameQuestion += 1; self.nextNumbersEasyQuestion()
                }
            }
        } else {
            gameAudio(["\(easyVoice)sc\(gameChoices[slot]).aif"]) {
                mark?.properties["Visible"] = false
                self.gameAudio(["\(self.easyVoice)no\(self.effectRandom.draw(in:1..<5)).aif"]) {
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
    // 0052299c uses integer-centred placement and a small random horizontal offset.
    func placeNumberChip(_ chip: Element, on target: Element, level: Int) {
        chip.properties["Left"] = target.number("Left") + Double(Int(target.number("Width"))/2-Int(chip.number("Width"))/2-effectRandom.draw(in: -5..<5))
        chip.properties["Top"] = target.number("Top") + Double(Int(target.number("Height"))/2-Int(chip.number("Height"))/2-level*6)
        bringToFront(chip)
    }
    func stageNumberChips(at choice: Element) {
        let count = min(5,50-gameScore)
        for offset in 0..<count {
            let chip = numberChips[gameScore+count-1-offset]
            placeNumberChip(chip,on:choice,level:offset)
            chip.properties["Visible"] = true
        }
        if let mark = root.find("DIBI_Tick") {
            bringToFront(mark)
        }
        needsDisplay = true
    }
    func awardNumberChips(_ remaining: Int, done: @escaping () -> Void) {
        guard remaining > 0, gameScore < 50 else { done(); return }
        let chip = numberChips[gameScore]
        let heap = root.find("DIBI_Heap\((gameScore/10)%5+1)")
        let level = gameScore%10
        gameScore += 1; updateGameScore()
        if let heap = heap { placeNumberChip(chip,on:heap,level:level) }
        // IncScoreEntry positions the chip immediately; click.wav controls cadence.
        gameAudio(["click.wav"]) { self.awardNumberChips(remaining-1,done:done) }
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
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] {
            root.find(name)?.properties["Visible"] = false
        }
        let frames = [0,1,0,1,0,1,0,1,0,1,2,3,4,5]
        blendGameScene(0.5,change: {
            safe.properties["ImageIndex"] = 0
            safe.properties["Visible"] = true
        },done: {
            self.animateNative(1.4,update: { progress in
                safe.properties["ImageIndex"] = frames[min(frames.count-1,Int(progress*Double(frames.count)))]
            },done: {
                self.blendGameScene(2,change: {
                    for chip in self.numberChips { chip.properties["Visible"] = false }
                    safe.properties["ImageIndex"] = 6
                },done: {
                    self.blendGameScene(0.5,change: {
                        safe.properties["Visible"] = false
                    },done: { self.finishHardGame() })
                })
            })
        })
    }
}
