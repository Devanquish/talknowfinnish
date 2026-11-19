import AppKit

// TForm_ColoursHard 0051021c–005108b8: ten cars, two already in the gallery,
// original covered/uncovered photographs, camera effect and five-point score.
extension CourseView {
    func startColoursHard() {
        section = "Colours"; gameQuestion = 0; gameScore = 0; gameBusy = true
        gameAsked = []; gameOrder = []
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_Big", "DIBI_Camera"] {
            root.find(name)?.properties["Visible"] = false
        }
        for i in 1...12 { root.find("DIBImage\(i)")?.properties["Visible"] = false }
        var available = Array(1...12)
        for _ in 0..<10 {
            let answer = weightedColour(available)
            gameOrder.append(answer); available.removeAll { $0 == answer }
        }
        for id in available { root.find("DIBImage\(id)")?.properties["Visible"] = true }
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
        sayColoursHardQuestion()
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
        mark?.properties["Left"] = button.number("Left") + (button.number("Width") - (mark?.number("Width") ?? 0))/2
        mark?.properties["Top"] = button.number("Top") + (button.number("Height") - (mark?.number("Height") ?? 0))/2
        mark?.properties["Visible"] = true; needsDisplay = true
        if correct {
            gameAudio(["fyes\(Int.random(in:1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.photographColour(from: button)
            }
        } else {
            gameAudio(["fco\(choice).aif", "fno\(Int.random(in:1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.gameScore = max(0,self.gameScore-2); self.updateGameScore()
                self.easyPause { self.sayColoursHardQuestion() }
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
            self.gameAudio(["camera.wav"]) {
                if let image = self.coloursHardAssets[String(self.gameAnswer)]?["car"] { self.replaceAsset(13,image) }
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
        })
    }
}
