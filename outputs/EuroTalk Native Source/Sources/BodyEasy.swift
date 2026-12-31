import AppKit

// TForm_BodyEasy 0051bcc0–0051c864. The ten original specimen jars build the
// creature one part at a time; the original Frank AVI is decoded to PNG frames.
extension CourseView {
    func startBodyEasy() {
        section = "Body"; gameQuestion = 0; gameScore = 0; gameAsked = []
        gameBusy = true; easyVoice = "m"
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_Trunk", "DIBIS_Spark", "EtCM_Frank"] {
            root.find(name)?.properties["Visible"] = false
        }
        for i in 1...10 { root.find("DIBI_Part\(i)")?.properties["Visible"] = false }
        // The skeleton PaintBoxes select the voices. Keep the form's media
        // controls hidden: their frames extend 19 and 18 px onto the stage.
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = false }
        easyPause { self.nextBodyEasyQuestion() }
    }
    func weightedBody(_ candidates: [Int]) -> Int {
        var ticket = lessonRandom.draw(in: 0..<candidates.reduce(0) { $0 + (bodyWeights[$1] ?? 100) })
        for id in candidates {
            ticket -= bodyWeights[id] ?? 100
            if ticket < 0 { return id }
        }
        return candidates.last!
    }
    func nextBodyEasyQuestion() {
        // 0051c4a4 clears the choices before NextExit, including round ten.
        let positions = [312.0,412,512,612]
        for i in 0..<4 {
            let item = root.find("DIBI_Item\(i+1)")
            item?.properties["Left"] = positions[i]; item?.properties["Top"] = 119
            item?.properties["Visible"] = false
        }
        guard gameQuestion < 10 else { finishBodyEasy(); return }
        let unused = Array(1...10).filter { !gameAsked.contains($0) }
        let answerSlot = lessonRandom.draw(in:0..<4)
        gameAnswer = weightedBody(unused); gameAsked.insert(gameAnswer)
        gameChoices = lessonRandom.choices(pool:Array(1...10), answer:gameAnswer, slot:answerSlot, count:4)
        firstAttempt = true; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross"] { root.find(name)?.properties["Visible"] = false }
        for i in 0..<4 {
            if let image = bodyEasyAssets[String(gameChoices[i])] { replaceAsset(i+3,image) }
        }
        updateGameScore(); revealBodyJar(0)
    }
    func revealBodyJar(_ slot: Int) {
        guard slot < 4 else { shuffleBodyJars(); return }
        root.find("DIBI_Item\(slot+1)")?.properties["Visible"] = true
        easyVoice = easyVoice == "m" ? "f" : "m"; needsDisplay = true
        gameAudio(["\(easyVoice)fg\(gameChoices[slot]).aif"]) {
            self.easyPause { self.revealBodyJar(slot+1) }
        }
    }
    func shuffleBodyJars() {
        let positions = [312.0,412,512,612]
        let targets = self.lessonRandom.permutation(positions)
        animateNative(0.25, update: { progress in
            for slot in 0..<4 {
                self.root.find("DIBI_Item\(slot+1)")?.properties["Left"] = positions[slot]+(targets[slot]-positions[slot])*progress
            }
        }, done: { self.sayBodyEasyQuestion() })
    }
    func sayBodyEasyQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        easyVoice = voice ?? (easyVoice == "m" ? "f" : "m")
        playNativeGameQuestion(["\(easyVoice)fg\(gameAnswer).aif"])
    }
    func answerBodyEasy(_ slot: Int) {
        guard !gameBusy, gameQuestion < 10, gameChoices.indices.contains(slot),
              let jar = root.find("DIBI_Item\(slot+1)") else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = gameChoices[slot] == gameAnswer
        if firstAttempt {
            let weight = bodyWeights[gameAnswer] ?? 100
            bodyWeights[gameAnswer] = correct ? max(1,weight*71/100) : min(800,weight*2)
            firstAttempt = false
        }
        let mark = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")
        mark?.centerFeedback(over: jar)
        mark?.properties["Visible"] = true; needsDisplay = true
        if correct {
            playRightFeedback(voice:easyVoice,mark:mark) {
                jar.properties["Visible"] = false
                self.root.find("DIBI_Part\(self.gameAnswer)")?.properties["Visible"] = true
                if self.gameAnswer == 2 { self.root.find("DIBI_Trunk")?.properties["Visible"] = true }
                self.incrementGamePoints(5) { self.gameQuestion += 1; self.nextBodyEasyQuestion() }
            }
        } else {
            playWrongFeedback(word:"\(easyVoice)fg\(gameChoices[slot]).aif",voice:easyVoice,mark:mark) {
                self.sayBodyEasyQuestion()
            }
        }
    }

    // SparkEntry 0051c550 registers a 100 ms timer for the two-row strip.
    func startBodySpark(_ spark: Element) {
        spark.properties["Visible"] = true
        spark.properties["ImageIndex"] = 0
        needsDisplay = true
        func advance() {
            guard spark.visible else { return }
            spark.properties["ImageIndex"] = 1 - Int(spark.number("ImageIndex"))
            self.needsDisplay = true
            self.later(0.1,advance)
        }
        later(0.1,advance)
    }

    // FrankEntry 0051c600 plays the entire movie, including its PCM track.
    func playBodyMovie(_ frank: Element, completion: @escaping () -> Void) {
        frank.properties["Visible"] = true
        frankStarted = ProcessInfo.processInfo.systemUptime
        needsDisplay = true
        let finish = {
            frank.properties["Visible"] = false
            self.frankStarted = nil
            self.needsDisplay = true
            completion()
        }
        if gameTesting { later(Double(max(1,frankFrameCount))/frankFPS, finish) }
        else { gameAudio(["body-frank.wav"], then: finish) }
    }

    func finishBodyEasy() {
        gameBusy = true
        guard let spark = root.find("DIBIS_Spark"), let frank = root.find("EtCM_Frank") else {
            finishHardGame(); return
        }
        startBodySpark(spark)
        gameAudio(["sparkfx.wav"]) {
            spark.properties["Visible"] = false
            self.playBodyMovie(frank) { self.finishHardGame() }
        }
    }
}
