import AppKit

// TForm_CountriesEasy 00515f98–00516824. The four CY flags and 24 map images
// are extracted from the original disc; DIBI_Screen uses its original OffsetY.
extension CourseView {
    func startCountriesEasy() {
        section = "Countries"; gameQuestion = 0; gameScore = 0; gameAsked = []
        easyVoice = "m"; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_Map"] {
            root.find(name)?.properties["Visible"] = false
        }
        root.find("DIBI_Screen")?.properties["OffsetY"] = 235
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        nextCountriesEasyQuestion()
    }
    func weightedCountry(_ candidates: [Int]) -> Int {
        var ticket = Int.random(in: 0..<candidates.reduce(0) { $0 + (countriesWeights[$1] ?? 100) })
        for id in candidates {
            ticket -= countriesWeights[id] ?? 100
            if ticket < 0 { return id }
        }
        return candidates.last!
    }
    func nextCountriesEasyQuestion() {
        guard gameQuestion < 10 else { finishHardGame(); return }
        let unused = (1...24).filter { !gameAsked.contains($0) }
        gameAnswer = weightedCountry(unused); gameAsked.insert(gameAnswer)
        gameChoices = Array((1...24).filter { $0 != gameAnswer }.shuffled().prefix(3)) + [gameAnswer]
        gameChoices.shuffle(); firstAttempt = true; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Map"] { root.find(name)?.properties["Visible"] = false }
        let xPositions = [138.0,342,546,750]
        for slot in 0..<4 {
            let flag = root.find("DIBI_Flag\(slot+1)")
            flag?.properties["Left"] = xPositions[slot]
            flag?.properties["Top"] = 169
            flag?.properties["Visible"] = false
            flag?.properties["Tag"] = slot+1
            if let image = countriesEasyAssets[String(gameChoices[slot])]?["flag"] { replaceAsset(slot+3,image) }
            root.find("DIBBS_Button\(slot+1)")?.properties["Tag"] = slot+1
        }
        if let image = countriesEasyAssets[String(gameAnswer)]?["map"] { replaceAsset(7,image) }
        updateGameScore(); revealCountry(0)
    }
    func revealCountry(_ slot: Int) {
        guard slot < 4 else { lowerCountryScreen(); return }
        root.find("DIBI_Flag\(slot+1)")?.properties["Visible"] = true
        easyVoice = easyVoice == "m" ? "f" : "m"; needsDisplay = true
        gameAudio(["\(easyVoice)cy\(gameChoices[slot]).aif"]) {
            self.easyPause { self.revealCountry(slot+1) }
        }
    }
    func lowerCountryScreen() {
        guard let screen = root.find("DIBI_Screen") else { return }
        let positions = [138.0,342,546,750]
        let destinations = Array(0..<4).shuffled()
        for sourceSlot in 0..<4 {
            root.find("DIBBS_Button\(destinations[sourceSlot]+1)")?.properties["Tag"] = sourceSlot+1
        }
        animateNative(0.5, update: { fraction in
            screen.properties["OffsetY"] = Int((1 - fraction) * 235)
            for sourceSlot in 0..<4 {
                let target = positions[destinations[sourceSlot]]
                self.root.find("DIBI_Flag\(sourceSlot+1)")?.properties["Left"] = positions[sourceSlot] + (target - positions[sourceSlot]) * min(1,fraction*2)
            }
        }, done: {
            self.root.find("DIBI_Map")?.properties["Visible"] = true
            self.sayCountryQuestion()
        })
    }
    func sayCountryQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        easyVoice = voice ?? (easyVoice == "m" ? "f" : "m")
        playNativeGameQuestion(["\(easyVoice)cy\(gameAnswer).aif"])
    }
    func answerCountriesEasy(_ slot: Int) {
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
            mark.properties["Left"] = choice.number("Left") + (choice.number("Width") - mark.number("Width"))/2
            mark.properties["Top"] = choice.number("Top") + (choice.number("Height") - mark.number("Height"))/2
            mark.properties["Visible"] = true
        }
        needsDisplay = true
        if correct {
            gameAudio(["\(easyVoice)yes\(Int.random(in:1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.incrementGamePoints(5) {
                    self.easyPause { self.raiseCountryScreen() }
                }
            }
        } else {
            gameAudio(["\(easyVoice)cy\(gameChoices[slot]).aif", "\(easyVoice)no\(Int.random(in:1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.gameScore = max(0,self.gameScore-2); self.updateGameScore()
                self.easyPause { self.sayCountryQuestion() }
            }
        }
    }
    func raiseCountryScreen() {
        guard let screen = root.find("DIBI_Screen") else { return }
        for slot in 1...4 { root.find("DIBI_Flag\(slot)")?.properties["Visible"] = false }
        root.find("DIBI_Map")?.properties["Visible"] = false
        animateNative(0.5, update: { fraction in
            screen.properties["OffsetY"] = Int(fraction*235)
        }, done: {
            self.gameQuestion += 1
            self.nextCountriesEasyQuestion()
        })
    }
}
