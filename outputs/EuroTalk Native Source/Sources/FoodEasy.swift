import AppKit

extension CourseView {
    var isNativeGame: Bool { ["TForm_FoodHard", "TForm_BodyHard", "TForm_ShoppingHard", "TForm_FoodEasy", "TForm_ColoursEasy", "TForm_ColoursHard", "TForm_WordsHard", "TForm_WordsEasy", "TForm_CountriesEasy", "TForm_CountriesHard", "TForm_NumbersEasy", "TForm_NumbersHard", "TForm_TimeEasy", "TForm_TimeHard", "TForm_BodyEasy", "TForm_ShoppingEasy", "TForm_QuizEasy", "TForm_QuizHard"].contains(screen) }
    func startEasyGame() {
        section = "Food"; gameQuestion = 0; gameScore = 0; gameAsked = []
        easyCollected = []; easyVoice = "m"; gameBusy = true
        easyPause { self.nextEasyQuestion() }
    }
    func weightedFood(_ candidates: [Int]) -> Int {
        var ticket = lessonRandom.draw(in: 0..<candidates.reduce(0) { $0 + (weights[$1] ?? 100) })
        for id in candidates { ticket -= weights[id] ?? 100; if ticket < 0 { return id } }
        return candidates.last!
    }
    func nextEasyQuestion() {
        // 005024b8 clears the choices before NextExit, including round ten.
        for i in 0..<4 {
            let item = root.find("DIBI_Item\(i+1)")!
            item.properties["Left"] = 115 + i * 223; item.properties["Top"] = 174
            item.properties["Width"] = 125; item.properties["Height"] = 130
            item.properties["Visible"] = false; item.properties["Tag"] = i + 1
        }
        guard gameQuestion < 10 else { showEasyPot(); return }
        let answerSlot = lessonRandom.draw(in:0..<4)
        gameAnswer = weightedFood((1...41).filter { !gameAsked.contains($0) })
        gameAsked.insert(gameAnswer); easyCollected.append(gameAnswer)
        gameChoices = lessonRandom.choices(pool:Array(1...41), answer:gameAnswer, slot:answerSlot, count:4)
        firstAttempt = true; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross"] { root.find(name)?.properties["Visible"] = false }
        for i in 0..<4 {
            if let asset = easyAssets[String(gameChoices[i])]?["small"] { replaceAsset(i+3, asset) }
            root.find("DIBBS_Button\(i+1)")?.properties["Visible"] = true
        }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        updateGameScore(); revealEasyItem(0)
    }
    func revealEasyItem(_ index: Int) {
        guard index < 4 else { shuffleEasyItems(); return }
        root.find("DIBI_Item\(index+1)")?.properties["Visible"] = true; needsDisplay = true
        easyVoice = easyVoice == "m" ? "f" : "m"
        gameAudio(["\(easyVoice)fd\(gameChoices[index]).aif"]) { self.easyPause { self.revealEasyItem(index+1) } }
    }
    func animateNative(_ duration: Double, update: @escaping (Double) -> Void, done: @escaping () -> Void) {
        if gameTesting { update(1); done(); return }
        let start = ProcessInfo.processInfo.systemUptime
        func tick() {
            let progress = min(1, (ProcessInfo.processInfo.systemUptime - start) / duration)
            update(progress); self.needsDisplay = true
            if progress >= 1 { done() } else { self.later(1.0/60, tick) }
        }
        tick()
    }
    func shuffleEasyItems(destinations requested: [Int]? = nil, onArrival: (() -> Void)? = nil) {
        let destinations = requested ?? lessonRandom.permutation(Array(0..<4))
        let starts = [115.0,338,561,784]
        let positions = destinations.map { starts[$0] }
        for source in 0..<4 {
            root.find("DIBBS_Button\(destinations[source]+1)")?.properties["Tag"] = source+1
        }
        animateNative(0.25, update: { t in
            for i in 0..<4 { self.root.find("DIBI_Item\(i+1)")?.properties["Left"] = starts[i] + (positions[i]-starts[i])*t }
        }, done: { onArrival?(); self.sayEasyQuestion() })
    }
    func sayEasyQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }; gameBusy = true
        easyVoice = voice ?? (easyVoice == "m" ? "f" : "m")
        playNativeGameQuestion(["\(easyVoice)fd\(gameAnswer).aif"])
    }
    func answerEasyGame(_ slot: Int) {
        guard !gameBusy, gameQuestion < 10, gameChoices.indices.contains(slot) else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = gameChoices[slot] == gameAnswer
        if firstAttempt {
            let w = weights[gameAnswer] ?? 100
            weights[gameAnswer] = correct ? max(1,w*71/100) : min(800,w*2); firstAttempt = false
        }
        let mark = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")!
        let item = root.find("DIBI_Item\(slot+1)")!
        mark.centerFeedback(over: item)
        mark.properties["Visible"] = true; needsDisplay = true
        if correct {
            gameAudio(["\(easyVoice)yes\(self.effectRandom.draw(in:1..<5)).aif"]) {
                // Right's 500 ms ExtraTime precedes RightExit hiding the tick.
                self.easyPause {
                    mark.properties["Visible"] = false
                    self.storeEasyAnswer(slot)
                }
            }
        } else {
            gameAudio(["\(easyVoice)fd\(gameChoices[slot]).aif"]) {
                // WrongExit hides the cross, then NoEntry speaks and deducts
                // two points. No has its own 500 ms ExtraTime before SayWord.
                mark.properties["Visible"] = false
                self.gameScore = max(0,self.gameScore-2); self.updateGameScore()
                self.gameAudio(["\(self.easyVoice)no\(self.effectRandom.draw(in:1..<5)).aif"]) {
                    self.easyPause { self.sayEasyQuestion() }
                }
            }
        }
    }

    func easyPause(_ done: @escaping () -> Void) { if gameTesting { done() } else { later(0.5,done) } }
    func easyDoors(open: Bool, done: @escaping () -> Void) {
        animateNative(0.5, update: { t in
            self.root.find("DIBIS_Doors")?.properties["ImageIndex"] = open ? Int(t*4) : 4-Int(t*4)
        }, done: done)
    }
    func storeEasyAnswer(_ slot: Int) {
        let shelf = root.find("DIBI_Shelf\(gameQuestion+1)")!
        if let a = easyAssets[String(gameAnswer)]?["shelf"] { replaceAsset(gameQuestion+7,a) }
        easyDoors(open: true) {
            let item = self.root.find("DIBI_Item\(slot+1)")!
            let x = item.number("Left"), y = item.number("Top")
            self.animateNative(0.5, update: { t in
                item.properties["Left"] = x+(shelf.number("Left")-x)*t
                item.properties["Top"] = y+(shelf.number("Top")-y)*t
                item.properties["Width"] = 125+(66-125)*t; item.properties["Height"] = 130+(69-130)*t
            }, done: {
                item.properties["Visible"] = false; shelf.properties["Visible"] = true
                self.easyDoors(open: false) {
                    self.incrementGamePoints(5) { self.gameQuestion += 1; self.nextEasyQuestion() }
                }
            })
        }
    }
    func incrementGamePoints(_ remaining: Int, done: @escaping () -> Void) {
        guard remaining > 0 else { done(); return }
        gameScore += 1; updateGameScore()
        gameAudio(["bing.wav"]) { self.incrementGamePoints(remaining-1,done:done) }
    }
    func showEasyPot() {
        gameBusy = true
        // 00502564 hides both presenters before taking the transition snapshot.
        let speakers = ["EtCM_MaleSpeaker","EtCM_FemaleSpeaker"]
        for name in speakers { root.find(name)?.properties["Visible"] = false }
        blendGameScene(0.5, change: {
            self.configurePotScene()
        }, done: {
            // 0050274c restores them only once the cauldron is fully visible.
            for name in speakers { self.root.find(name)?.properties["Visible"] = true }
            self.needsDisplay = true
            self.dropEasyItem(0)
        })
    }

    private func configurePotScene() {
        for i in 1...4 { root.find("DIBI_Item\(i)")?.properties["Visible"] = false; root.find("DIBBS_Button\(i)")?.properties["Visible"] = false }
        for i in 1...10 {
            root.find("DIBI_Shelf\(i)")?.properties["Visible"] = false
            if let a = easyAssets[String(easyCollected[i-1])]?["small"] { replaceAsset(i+17,a) }
            root.find("DIBI_Drop\(i)")?.properties["Visible"] = true
        }
        root.find("DIBIS_Doors")?.properties["Visible"] = false
        root.find("DIBI_Pot")?.properties["Visible"] = true
        if let a = easyAssets["potBackground"] { replaceAsset(0,a) }
    }
    func dropEasyItem(_ index: Int) {
        guard index < 10 else { finishHardGame(); return }
        let id = easyCollected[index]
        easyVoice = easyVoice == "m" ? "f" : "m"
        gameAudio(["\(easyVoice)fd\(id).aif"]) {
            let item = self.root.find("DIBI_Drop\(index+1)")!
            let x = item.number("Left"), y = item.number("Top")
            // Instruction-level reconstruction of callback 005028dc:
            // integer step, squared descent, horizontal offset, rotating bounds.
            let endStep = max(1, Int(sqrt(768-130-y).rounded()))
            let dx = 512-x-62
            let spin = Int(dx*15/300)
            // The original Drop controls auto-size to their current bitmap.
            // Keep the 125x130 shelf anchor, including for FD41 (125x107).
            let w = self.asset(item)?["width"] as? Double ?? 125
            let h = self.asset(item)?["height"] as? Double ?? 130
            item.properties["AutoSize"] = false
            self.animateNative(0.5, update: { t in
                let step = Int((Double(endStep)*t).rounded())
                let angle = Double(((spin*step)%360+360)%360)
                let radians = angle * .pi/180
                let width = ceil(abs(w*cos(radians))+abs(h*sin(radians))-1e-9)
                let height = ceil(abs(w*sin(radians))+abs(h*cos(radians))-1e-9)
                item.properties["Width"] = width; item.properties["Height"] = height
                item.properties["NativeRotation"] = angle
                item.properties["Left"] = x-width+125+Double(Int(dx)*step/endStep)
                item.properties["Top"] = y-height+130+Double(step*step)
            }, done: {
                item.properties["Visible"] = false
                self.gameAudio(["pot\(self.effectRandom.draw(in:1..<7)).wav"]) { self.dropEasyItem(index+1) }
            })
        }
    }
}
