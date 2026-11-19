import AppKit

// State reconstruction from TForm_ColoursEasy methods 0051a400–0051ae64.
// All artwork and spoken words come from the original disc.
extension CourseView {
    func startColoursEasy() {
        section = "Colours"; gameQuestion = 0; gameScore = 0; gameAsked = []
        easyVoice = "m"; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_Picture", "DIBI_Brush"] {
            root.find(name)?.properties["Visible"] = false
        }
        for voice in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(voice)?.properties["Visible"] = true }
        nextColoursQuestion()
    }
    func weightedColour(_ candidates: [Int]) -> Int {
        var ticket = Int.random(in:0..<candidates.reduce(0) { $0+(coloursWeights[$1] ?? 100) })
        for id in candidates {
            ticket -= coloursWeights[id] ?? 100
            if ticket < 0 { return id }
        }
        return candidates.last!
    }
    func nextColoursQuestion() {
        guard gameQuestion < 10 else { finishHardGame(); return }
        let unused = (1...12).filter { !gameAsked.contains($0) }
        gameAnswer = weightedColour(unused.isEmpty ? Array(1...12) : unused)
        gameAsked.insert(gameAnswer)
        gameChoices = Array((1...12).filter { $0 != gameAnswer }.shuffled().prefix(3)) + [gameAnswer]
        gameChoices.shuffle(); firstAttempt = true; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Brush", "DIBI_Picture"] { root.find(name)?.properties["Visible"] = false }
        let positions: [(Double,Double)] = [(526,448),(398,449),(454,539),(326,539)]
        for slot in 0..<4 {
            guard let node = root.find("DIBI_Colour\(slot+1)") else { continue }
            node.properties["Left"] = positions[slot].0; node.properties["Top"] = positions[slot].1
            node.properties["Visible"] = false
            if let image = coloursEasyAssets[String(gameChoices[slot])]?["colour"] { replaceAsset(slot+2,image) }
        }
        updateGameScore(); revealColour(0)
    }
    func revealColour(_ slot: Int) {
        guard slot < 4 else { shuffleColours(); return }
        root.find("DIBI_Colour\(slot+1)")?.properties["Visible"] = true
        easyVoice = easyVoice == "m" ? "f" : "m"
        needsDisplay = true
        gameAudio(["\(easyVoice)co\(gameChoices[slot]).aif"]) {
            self.easyPause { self.revealColour(slot+1) }
        }
    }
    func shuffleColours() {
        let original: [(Double,Double)] = [(526,448),(398,449),(454,539),(326,539)]
        let destinations = original.shuffled()
        animateNative(0.25, update: { progress in
            for slot in 0..<4 {
                let node = self.root.find("DIBI_Colour\(slot+1)")
                node?.properties["Left"] = original[slot].0+(destinations[slot].0-original[slot].0)*progress
                node?.properties["Top"] = original[slot].1+(destinations[slot].1-original[slot].1)*progress
            }
        }, done: { self.sayColoursQuestion() })
    }
    func sayColoursQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        easyVoice = voice ?? (easyVoice == "m" ? "f" : "m")
        playNativeGameQuestion(["\(easyVoice)co\(gameAnswer).aif"])
    }
    func answerColoursEasy(_ slot: Int) {
        guard !gameBusy, gameQuestion < 10, gameChoices.indices.contains(slot) else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let chosen = gameChoices[slot], correct = chosen == gameAnswer
        if firstAttempt {
            let weight = coloursWeights[gameAnswer] ?? 100
            coloursWeights[gameAnswer] = correct ? max(1,weight*71/100) : min(800,weight*2)
            firstAttempt = false
        }
        guard let choice = root.find("DIBI_Colour\(slot+1)") else { return }
        let mark = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")
        if let mark = mark {
            mark.properties["Left"] = choice.number("Left") + (choice.number("Width") - mark.number("Width")) / 2
            mark.properties["Top"] = choice.number("Top") + (choice.number("Height") - mark.number("Height")) / 2
        }
        mark?.properties["Visible"] = true; needsDisplay = true
        if correct {
            // Paint1/Paint2/Paint3: load brush and matching car, then move the
            // brush onto the car over 500 ms before the five score increments.
            gameAudio(["\(easyVoice)yes\(Int.random(in:1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.easyPause { self.paintColour(choice:choice) }
            }
        } else {
            gameAudio(["\(easyVoice)co\(chosen).aif", "\(easyVoice)no\(Int.random(in:1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.gameScore = max(0,self.gameScore-2); self.updateGameScore()
                self.easyPause { self.sayColoursQuestion() }
            }
        }
    }
    func paintColour(choice: Element) {
        guard let brush = root.find("DIBI_Brush"), let car = root.find("DIBI_Picture") else { return }
        if let image = coloursEasyAssets[String(gameAnswer)]?["brush"] { replaceAsset(8,image) }
        if let image = coloursEasyAssets[String(gameAnswer)]?["car"] { replaceAsset(1,image) }
        brush.properties["IndexMain.DIBIndex"] = 6
        let startX = choice.number("Left") + choice.number("Width")/2 - brush.number("Width")/2
        let startY = choice.number("Top") + choice.number("Height")/2 - brush.number("Height")/2
        let endX = car.number("Left") + car.number("Width")/2 - brush.number("Width")/2
        let endY = car.number("Top") + car.number("Height")/2 - brush.number("Height")/2
        brush.properties["Left"] = startX; brush.properties["Top"] = startY
        brush.properties["Visible"] = true; needsDisplay = true
        easyPause {
            brush.properties["IndexMain.DIBIndex"] = 7
            self.easyPause {
                brush.properties["IndexMain.DIBIndex"] = 8
                self.animateNative(0.5, update: { fraction in
                    brush.properties["Left"] = startX+(endX-startX)*fraction
                    brush.properties["Top"] = startY+(endY-startY)*fraction
                }, done: {
                    brush.properties["Visible"] = false; car.properties["Visible"] = true
                    self.incrementGamePoints(5) {
                        self.easyPause {
                            car.properties["Visible"] = false
                            self.gameQuestion += 1; self.nextColoursQuestion()
                        }
                    }
                })
            }
        }
    }
}
