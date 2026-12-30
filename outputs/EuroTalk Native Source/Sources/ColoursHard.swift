import AppKit

// TForm_ColoursHard 0051021c–005108b8: ten cars, two already in the gallery,
// original covered/uncovered photographs, camera effect and five-point score.
extension CourseView {
    func startColoursHard() {
        section = "Colours"; gameQuestion = 0; gameScore = 0; gameBusy = true
        gameAsked = []; gameOrder = []
        // 0051021c ends with male off, female on. Her click replays the prompt.
        root.find("EtCM_MaleSpeaker")?.properties["Visible"] = false
        root.find("EtCM_FemaleSpeaker")?.properties["Visible"] = true
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_Big", "DIBI_Camera"] {
            root.find(name)?.properties["Visible"] = false
        }
        for i in 1...12 { root.find("DIBImage\(i)")?.properties["Visible"] = false }
        var available = Array(1...12)
        for _ in 0..<10 {
            let answer = weightedColour(available)
            gameOrder.append(answer); available.removeAll { $0 == answer }
        }
        while !available.isEmpty {
            let id = weightedColour(available)
            available.removeAll { $0 == id }
            root.find("DIBImage\(id)")?.properties["Visible"] = true
        }
        nextColoursHardQuestion()
    }
    func nextColoursHardQuestion() {
        guard gameQuestion < gameOrder.count else { finishHardGame(); return }
        gameAnswer = gameOrder[gameQuestion]; firstAttempt = true; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Camera"] { root.find(name)?.properties["Visible"] = false }
        if let car = coloursHardAssets[String(gameAnswer)]?["carCovered"] { replaceAsset(13,car) }
        if let big = root.find("DIBI_Big") {
            big.properties["Left"] = 321; big.properties["Top"] = 97
            big.properties["Width"] = 367; big.properties["Height"] = 248
            big.properties["Visible"] = true
        }
        updateGameScore(); needsDisplay = true
        easyPause { self.sayColoursHardQuestion() }
    }
    func sayColoursHardQuestion() {
        guard gameQuestion < gameOrder.count else { return }
        gameBusy = true
        playNativeGameQuestion(["fco\(gameAnswer).aif"])
    }
    func answerColoursHard(_ choice: Int) {
        guard !gameBusy, gameQuestion < gameOrder.count, (1...12).contains(choice),
              let button = root.find("DIBButton\(choice)") else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = choice == gameAnswer
        if firstAttempt {
            let weight = coloursWeights[gameAnswer] ?? 100
            coloursWeights[gameAnswer] = correct ? max(1,weight*71/100) : min(800,weight*2)
            firstAttempt = false
        }
        let mark = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")
        mark?.centerFeedback(over: button)
        mark?.properties["Visible"] = true; needsDisplay = true
        if correct {
            photographColour(from: button)
        } else {
            playWrongFeedback(word: "fco\(choice).aif", voice: "f", mark: mark) {
                self.sayColoursHardQuestion()
            }
        }
    }
    func photographColour(from button: Element) {
        guard let camera = root.find("DIBI_Camera"), let big = root.find("DIBI_Big"),
              let gallery = root.find("DIBImage\(gameAnswer)") else { return }
        if let image = coloursHardAssets[String(gameAnswer)]?["camera"] { replaceAsset(14,image) }
        let startX = button.number("Left") + button.number("Width")/2 - camera.number("Width")/2
        let startY = button.number("Top") + button.number("Height")/2 - camera.number("Height")/2
        let endX = big.number("Left") + big.number("Width")/2 - camera.number("Width")/2
        let endY = big.number("Top") + big.number("Height")/2 - camera.number("Height")/2
        camera.properties["Left"] = startX; camera.properties["Top"] = startY
        camera.properties["Visible"] = true
        animateNative(0.5, update: { progress in
            camera.properties["Left"] = startX+(endX-startX)*progress
            camera.properties["Top"] = startY+(endY-startY)*progress
        }, done: {
            self.root.find("DIBI_Tick")?.properties["Visible"] = false
            if let image = self.coloursHardAssets[String(self.gameAnswer)]?["car"] { self.replaceAsset(13,image) }
            self.gameAudio(["camera.wav"]) {
                self.gameAudio(["fyes\(self.effectRandom.draw(in:1..<5)).aif"]) {
                    self.easyPause {
                        camera.properties["Visible"] = false; self.needsDisplay = true
                        self.incrementGamePoints(5) {
                    self.animateNative(0.5, update: { progress in
                        big.properties["Left"] = 321+(gallery.number("Left")-321)*progress
                        big.properties["Top"] = 97+(gallery.number("Top")-97)*progress
                        big.properties["Width"] = 367+(gallery.number("Width")-367)*progress
                        big.properties["Height"] = 248+(gallery.number("Height")-248)*progress
                    }, done: {
                        big.properties["Visible"] = false
                        gallery.properties["Visible"] = true
                        self.gameQuestion += 1; self.nextColoursHardQuestion()
                    })
                        }
                    }
                }
            }
        })
    }
}

extension CourseView {
    func checkColourFinale() throws {
        guard diagnosticLaunch, playbackVolume == 0 else { throw NSError(domain:"Muted test required",code:1) }
        defer { stopCourseAudio(); gameTesting = false; gameGeneration += 1 }
        gameTesting = true
        section = "Colours"; show("TForm_ColoursMenu")
        activate(root.find("DIBBS_Hard")!)
        func filled() -> Set<Int> {
            Set((1...12).filter { root.find("DIBImage\($0)")?.visible == true })
        }
        var expected = Set(1...12).subtracting(gameOrder)
        for q in 0..<10 {
            guard filled() == expected, gameQuestion == q, gameScore == 5*q, !gameBusy,
                  !expected.contains(gameAnswer) else { throw NSError(domain:"Gallery before answer",code:q) }
            expected.insert(gameAnswer)
            if q == 9 { gameTesting = false }
            activate(root.find("DIBButton\(gameAnswer)")!)
        }
        let start = ProcessInfo.processInfo.systemUptime
        let photo = root.find("DIBI_Big")!, camera = root.find("DIBI_Camera")!
        var shrink:Double?, shutter:Double?, widths = [Double](), scores = [Int]()
        while !gameShowingResult && ProcessInfo.processInfo.systemUptime-start < 12 {
            let time = ProcessInfo.processInfo.systemUptime-start
            if let player = audio {
                guard player.volume == 0 else { throw NSError(domain:"Unexpected sound",code:1) }
                if player.url?.lastPathComponent == "camera.wav", shutter == nil { shutter = time }
            }
            if scores.last != gameScore { scores.append(gameScore) }
            guard camera.visible || gameScore > 45, filled().count == 11, photo.visible else {
                throw NSError(domain:"Premature reveal",code:gameScore)
            }
            if photo.number("Width") < 367 {
                guard gameScore == 50, !camera.visible else { throw NSError(domain:"Fly before score",code:gameScore) }
                if shrink == nil { shrink = time }
                widths.append(Double(photo.number("Width")))
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.005))
        }
        let elapsed = ProcessInfo.processInfo.systemUptime-start
        guard let shutter, shutter >= 0.48, let shrink, elapsed-shrink >= 0.43,
              widths.count > 2, widths == widths.sorted(by:>), scores == Array(45...50),
              gameShowingResult, filled() == expected, !photo.visible, !camera.visible
        else { throw NSError(domain:"Colour finale scores \(scores) samples \(widths.count)",code:gameScore) }
        print("12 album slots, scores",scores,"shutter",shutter,"fly",elapsed-shrink)
    }
}
