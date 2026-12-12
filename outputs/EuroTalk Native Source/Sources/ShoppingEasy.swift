import AppKit

// TForm_ShoppingEasy 00521354–00521d7c: four products, ten deliveries on the
// conveyor, original cash-drawer finale and the first 41 game item IDs.
extension CourseView {
    func startShoppingEasy() {
        section = "Shopping"; gameQuestion = 0; gameScore = 0; gameAsked = []
        gameBusy = true; easyVoice = "m"
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_Drawer"] {
            root.find(name)?.properties["Visible"] = false
        }
        for i in 1...10 { root.find("DIBI_Shel\(i)")?.properties["Visible"] = false }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        easyPause { self.nextShoppingEasyQuestion() }
    }
    func weightedShopping(_ candidates: [Int]) -> Int {
        var ticket = Int.random(in: 0..<candidates.reduce(0) { $0 + (shoppingWeights[$1] ?? 100) })
        for id in candidates {
            ticket -= shoppingWeights[id] ?? 100
            if ticket < 0 { return id }
        }
        return candidates.last!
    }
    func nextShoppingEasyQuestion() {
        guard gameQuestion < 10 else { finishShoppingEasy(); return }
        let unused = Array(1...41).filter { !gameAsked.contains($0) }
        gameAnswer = weightedShopping(unused); gameAsked.insert(gameAnswer)
        gameChoices = Array((1...41).filter { $0 != gameAnswer }.shuffled().prefix(3)) + [gameAnswer]
        gameChoices.shuffle(); firstAttempt = true; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross"] { root.find(name)?.properties["Visible"] = false }
        let positions: [(Double,Double)] = [(345,326),(556,326),(345,504),(556,504)]
        for i in 0..<4 {
            let item = root.find("DIBI_Item\(i+1)")
            item?.properties["Left"] = positions[i].0; item?.properties["Top"] = positions[i].1
            item?.properties["Visible"] = false
            if let image = shoppingEasyAssets[String(gameChoices[i])]?["small"] { replaceAsset(i+1,image) }
        }
        updateGameScore(); revealShoppingItem(0)
    }
    func revealShoppingItem(_ slot: Int) {
        guard slot < 4 else { shuffleShoppingItems(); return }
        root.find("DIBI_Item\(slot+1)")?.properties["Visible"] = true
        easyVoice = easyVoice == "m" ? "f" : "m"; needsDisplay = true
        gameAudio(["\(easyVoice)sh\(gameChoices[slot]).aif"]) {
            self.easyPause { self.revealShoppingItem(slot+1) }
        }
    }
    func shuffleShoppingItems() {
        let positions: [(Double,Double)] = [(345,326),(556,326),(345,504),(556,504)]
        let targets = positions.shuffled()
        animateNative(0.25, update: { progress in
            for slot in 0..<4 {
                let item = self.root.find("DIBI_Item\(slot+1)")
                item?.properties["Left"] = positions[slot].0+(targets[slot].0-positions[slot].0)*progress
                item?.properties["Top"] = positions[slot].1+(targets[slot].1-positions[slot].1)*progress
            }
        }, done: { self.sayShoppingEasyQuestion() })
    }
    func sayShoppingEasyQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        easyVoice = voice ?? (easyVoice == "m" ? "f" : "m")
        playNativeGameQuestion(["\(easyVoice)sh\(gameAnswer).aif"])
    }
    func answerShoppingEasy(_ slot: Int) {
        guard !gameBusy, gameQuestion < 10, gameChoices.indices.contains(slot),
              let choice = root.find("DIBI_Item\(slot+1)") else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = gameChoices[slot] == gameAnswer
        if firstAttempt {
            let weight = shoppingWeights[gameAnswer] ?? 100
            shoppingWeights[gameAnswer] = correct ? max(1,weight*71/100) : min(800,weight*2)
            firstAttempt = false
        }
        let mark = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")
        mark?.properties["Left"] = choice.number("Left") + (choice.number("Width")-(mark?.number("Width") ?? 0))/2
        mark?.properties["Top"] = choice.number("Top") + (choice.number("Height")-(mark?.number("Height") ?? 0))/2
        mark?.properties["Visible"] = true; needsDisplay = true
        if correct {
            playRightFeedback(voice:easyVoice,mark:mark) {
                self.sendShoppingToConveyor(choice)
            }
        } else {
            playWrongFeedback(word:"\(easyVoice)sh\(gameChoices[slot]).aif",voice:easyVoice,mark:mark) {
                self.sayShoppingEasyQuestion()
            }
        }
    }

    func sendShoppingToConveyor(_ choice: Element) {
        guard let shelf = root.find("DIBI_Shel\(gameQuestion+1)") else { return }
        choice.properties["Visible"] = false
        if let image = shoppingEasyAssets[String(gameAnswer)]?["shelf"] { replaceAsset(gameQuestion+5,image) }
        let targetX = shelf.number("Left")
        shelf.properties["Left"] = -shelf.number("Width")
        shelf.properties["Visible"] = true; needsDisplay = true
        let startX = shelf.number("Left")
        animateNative((targetX-startX)/1000, update: { progress in
            shelf.properties["Left"] = startX+(targetX-startX)*progress
        }, done: {
            self.incrementGamePoints(5) {
                self.gameQuestion += 1; self.nextShoppingEasyQuestion()
            }
        })
    }
    func finishShoppingEasy() {
        gameBusy = true
        for i in 1...4 { root.find("DIBI_Item\(i)")?.properties["Visible"] = false }
        root.find("DIBI_Drawer")?.properties["Visible"] = true
        needsDisplay = true
        gameAudio(["cashtill.wav"]) {
            let shelves: [(Element,Double)] = (1...10).compactMap { index in
                guard let shelf = self.root.find("DIBI_Shel\(index)") else { return nil }
                return (shelf,shelf.number("Left"))
            }
            // WizzEntry 00521d38 moves the leftmost delivery to the form edge.
            let distance = self.root.number("ClientWidth") - (shelves.last?.1 ?? 0)
            self.animateNative(1, update: { progress in
                for (shelf,start) in shelves { shelf.properties["Left"] = start+distance*progress }
            }, done: {})
            // Wizz exits on a 1200 ms timer, independently of the 1 s motion.
            let closeDrawer = {
                self.root.find("DIBI_Drawer")?.properties["Visible"] = false
                self.finishHardGame()
            }
            if self.gameTesting { closeDrawer() } else { self.later(1.2,closeDrawer) }
        }
    }
}
