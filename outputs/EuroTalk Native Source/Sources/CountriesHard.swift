import AppKit

// TForm_CountriesHard 0051f3f0–0051fc14. Pin targets are the exact 24 pairs
// in TalkNow.exe at 00550030; all art and audio are taken from the disc.
extension CourseView {
    func startCountriesHard() {
        section = "Countries"; gameQuestion = 0; gameScore = 0; gameAsked = []
        easyVoice = "m"; gameBusy = true
        // The serialized bottom mask otherwise paints over the replay button.
        if let replay = root.find("DIBButton_Play") { bringToFront(replay) }
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_Arm"] {
            root.find(name)?.properties["Visible"] = false
        }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        easyPause { self.nextCountriesHardQuestion() }
    }
    func nextCountriesHardQuestion() {
        guard gameQuestion < 10 else { finishHardGame(); return }
        let unused = (1...24).filter { !gameAsked.contains($0) }
        let answerSlot = lessonRandom.draw(in:0..<4)
        gameAnswer = weightedCountry(unused); gameAsked.insert(gameAnswer)
        gameChoices = lessonRandom.choices(pool:Array(1...24), answer:gameAnswer, slot:answerSlot, count:4)
        firstAttempt = true; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross"] { root.find(name)?.properties["Visible"] = false }
        for slot in 0..<4 {
            if let image = countriesEasyAssets[String(gameChoices[slot])]?["flag"] { replaceAsset(slot+2,image) }
            root.find("DIBI_Flag\(slot+1)")?.properties["Visible"] = true
        }
        updateGameScore(); sayCountryHardQuestion()
    }
    func sayCountryHardQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        easyVoice = voice ?? (easyVoice == "m" ? "f" : "m")
        playNativeGameQuestion(["\(easyVoice)cy\(gameAnswer).aif"])
    }
    func answerCountriesHard(_ slot: Int) {
        guard !gameBusy, gameQuestion < 10, gameChoices.indices.contains(slot),
              let choice = root.find("DIBI_Flag\(slot+1)") else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = gameChoices[slot] == gameAnswer
        if firstAttempt {
            let weight = countriesWeights[gameAnswer] ?? 100
            countriesWeights[gameAnswer] = correct ? max(1,weight*71/100) : min(800,weight*2)
            firstAttempt = false
        }
        let mark = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")
        if let mark = mark {
            mark.centerFeedback(over: choice)
            mark.properties["Visible"] = true
        }
        needsDisplay = true
        if correct {
            playRightFeedback(voice: easyVoice, mark: mark) {
                self.animateCountryPin()
            }
        } else {
            playWrongFeedback(word: "\(easyVoice)cy\(gameChoices[slot]).aif", voice: easyVoice, mark: mark) {
                self.sayCountryHardQuestion()
            }
        }
    }
    func animateCountryPin() {
        guard let pin = root.find("DIBI_Pin\(gameQuestion+1)"),
              let arm = root.find("DIBI_Arm"),
              let target = countryPins[String(gameAnswer)], target.count == 2 else { return }
        let pinX = pin.number("Left"), pinY = pin.number("Top")
        let targetX = Double(target[0]), targetY = Double(target[1])
        let armX = pinX-94
        arm.properties["IndexMain.DIBIndex"] = 7
        arm.properties["Left"] = armX; arm.properties["Top"] = 680
        arm.properties["Visible"] = true
        animateNative(0.2, update: { fraction in
            arm.properties["Top"] = 680 + (pinY-680)*fraction
        }, done: {
            pin.properties["Visible"] = false
            arm.properties["IndexMain.DIBIndex"] = 6
            self.animateNative(0.5, update: { fraction in
                arm.properties["Left"] = armX + (targetX-94-armX)*fraction
                arm.properties["Top"] = pinY + (targetY-pinY)*fraction
            }, done: {
                pin.properties["Left"] = targetX; pin.properties["Top"] = targetY
                pin.properties["Visible"] = true
                arm.properties["IndexMain.DIBIndex"] = 7
                self.animateNative(0.5, update: { fraction in
                    arm.properties["Top"] = targetY + (680-targetY)*fraction
                }, done: {
                    arm.properties["Visible"] = false
                    self.incrementGamePoints(5) {
                        self.easyPause {
                            for slot in 1...4 { self.root.find("DIBI_Flag\(slot)")?.properties["Visible"] = false }
                            self.gameQuestion += 1; self.nextCountriesHardQuestion()
                        }
                    }
                })
            })
        })
    }
}
