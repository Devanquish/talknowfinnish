import AppKit

// Reconstructed from TForm_WordsHard 004fefd4–004ff988 and
// TForm_WordsEasy 005003ec–00500c58. The original bitmaps and recordings
// are supplied by the same resource catalogue as Words Practice.
extension CourseView {
    var wordsOrder: [Int] { (practice[section]?["order"] as? [Int]) ?? [] }
    func wordsItem(_ id: Int) -> [String:Any] {
        (practice[section]?["items"] as? [String:[String:Any]])?[String(id)] ?? [:]
    }
    var wordsPrefix: String { practice[section]?["prefix"] as? String ?? "fw" }
    func weightedWord(_ candidates: [Int]) -> Int {
        let weights = section == "Phrases" ? phraseWeights : wordsWeights
        var ticket = Int.random(in: 0..<candidates.reduce(0) { $0 + (weights[$1] ?? 100) })
        for id in candidates {
            ticket -= weights[id] ?? 100
            if ticket < 0 { return id }
        }
        return candidates.last!
    }
    func startWordsHard() {
        gameQuestion = 0; gameScore = 0; gameAsked = []
        easyVoice = "m"; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_Target", "DIBI_TLIT", "DIBI_Lozenge"] {
            root.find(name)?.properties["Visible"] = false
        }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        nextWordsHardQuestion()
    }
    func nextWordsHardQuestion() {
        guard gameQuestion < 10 else { finishHardGame(); return }
        let unused = wordsOrder.filter { !gameAsked.contains($0) }
        guard unused.count >= 10 else { finishHardGame(); return }
        gameAnswer = weightedWord(unused); gameAsked.insert(gameAnswer)
        gameChoices = Array(wordsOrder.filter { $0 != gameAnswer }.shuffled().prefix(9)) + [gameAnswer]
        gameChoices.shuffle(); firstAttempt = true; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Target", "DIBI_TLIT", "DIBI_Lozenge"] {
            root.find(name)?.properties["Visible"] = false
        }
        for slot in 0..<10 {
            if let picture = wordsItem(gameChoices[slot])["picture"] { replaceAsset(slot + 4,picture) }
            root.find("DIBImage\(slot+1)")?.properties["Visible"] = true
        }
        if let target = wordsItem(gameAnswer)["target"] { replaceAsset(1,target) }
        updateGameScore(); needsDisplay = true
        easyPause {
            self.root.find("DIBI_Lozenge")?.properties["Visible"] = true
            self.root.find("DIBI_Target")?.properties["Visible"] = true
            self.sayWordsQuestion()
        }
    }
    func sayWordsQuestion(_ voice: String? = nil) {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        easyVoice = voice ?? (screen == "TForm_WordsEasy" ? "m" : (easyVoice == "m" ? "f" : "m"))
        playNativeGameQuestion(["\(easyVoice)\(wordsPrefix)\(gameAnswer).aif"])
    }
    func noteWordsAttempt(_ correct: Bool) {
        guard firstAttempt else { return }
        let weight = (section == "Phrases" ? phraseWeights : wordsWeights)[gameAnswer] ?? 100
        if section == "Phrases" { phraseWeights[gameAnswer] = correct ? max(1,weight * 71 / 100) : min(800,weight * 2) }
        else { wordsWeights[gameAnswer] = correct ? max(1,weight * 71 / 100) : min(800,weight * 2) }
        firstAttempt = false
    }
    func showWordsMark(_ correct: Bool, over choice: Element) -> Element? {
        let mark = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")
        if let mark = mark {
            mark.properties["Left"] = choice.number("Left") + (choice.number("Width") - mark.number("Width")) / 2
            mark.properties["Top"] = choice.number("Top") + (choice.number("Height") - mark.number("Height")) / 2
            mark.properties["Visible"] = true
        }
        needsDisplay = true; return mark
    }
    func answerWordsHard(_ slot: Int) {
        guard !gameBusy, gameQuestion < 10, gameChoices.indices.contains(slot),
              let choice = root.find("DIBImage\(slot+1)") else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = gameChoices[slot] == gameAnswer
        noteWordsAttempt(correct)
        let mark = showWordsMark(correct, over: choice)
        if correct {
            gameAudio(["\(easyVoice)yes\(Int.random(in: 1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.incrementGamePoints(5) {
                    self.easyPause { self.gameQuestion += 1; self.nextWordsHardQuestion() }
                }
            }
        } else {
            gameAudio(["\(easyVoice)\(wordsPrefix)\(gameChoices[slot]).aif", "\(easyVoice)no\(Int.random(in: 1...4)).aif"]) {
                mark?.properties["Visible"] = false; choice.properties["Visible"] = false
                self.gameScore = max(0,self.gameScore - 2); self.updateGameScore()
                self.easyPause { self.sayWordsQuestion() }
            }
        }
    }
    func startWordsEasy() {
        gameQuestion = 0; gameScore = 0; gameAsked = []
        easyVoice = "m"; gameBusy = true
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "DIBI_Image", "DIBI_Cover"] {
            root.find(name)?.properties["Visible"] = false
        }
        for i in 1...8 { root.find("DIBI_Word\(i)")?.properties["Visible"] = false }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        nextWordsEasyQuestion()
    }
    func nextWordsEasyQuestion() {
        guard gameQuestion < 10 else { finishHardGame(); return }
        let unused = wordsOrder.filter { !gameAsked.contains($0) }
        guard unused.count >= 4 else { finishHardGame(); return }
        gameAnswer = weightedWord(unused); gameAsked.insert(gameAnswer)
        gameChoices = Array(wordsOrder.filter { $0 != gameAnswer }.shuffled().prefix(3)) + [gameAnswer]
        gameChoices.shuffle(); firstAttempt = true; gameBusy = true
        for i in 1...8 { root.find("DIBI_Word\(i)")?.properties["Visible"] = false }
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Image", "DIBI_Cover"] {
            root.find(name)?.properties["Visible"] = false
        }
        updateGameScore(); revealWordsEasy(0)
    }
    func revealWordsEasy(_ slot: Int) {
        guard slot < 4 else { coverWordsEasy(); return }
        let item = wordsItem(gameChoices[slot])
        if let word = item["source"] { replaceAsset(slot+2,word) }
        if let image = item["picture"] { replaceAsset(1,image) }
        root.find("DIBI_Word\(slot+1)")?.properties["Visible"] = true
        root.find("DIBI_Image")?.properties["Visible"] = true
        // ShowWord uses voice selector 1 (female); SayWord uses 0 (male).
        easyVoice = "f"; needsDisplay = true
        gameAudio(["f\(wordsPrefix)\(gameChoices[slot]).aif"]) {
            self.easyPause { self.revealWordsEasy(slot+1) }
        }
    }
    func coverWordsEasy() {
        guard let cover = root.find("DIBI_Cover") else { return }
        cover.properties["Visible"] = true; cover.properties["Opacity"] = 0
        animateNative(0.5, update: { fraction in
            cover.properties["Opacity"] = Int(fraction * 255)
        }, done: {
            self.root.find("DIBI_Image")?.properties["Visible"] = false
            let positions = Array(0..<4).shuffled()
            var arranged = [Int](repeating: 0, count: 4)
            for introSlot in 0..<4 {
                let answerSlot = positions[introSlot]
                arranged[answerSlot] = self.gameChoices[introSlot]
                self.root.find("DIBI_Word\(answerSlot+5)")?.properties["IndexMain.DIBIndex"] = introSlot+2
                self.root.find("DIBI_Word\(answerSlot+5)")?.properties["Visible"] = true
            }
            self.gameChoices = arranged
            self.sayWordsQuestion()
        })
    }
    func answerWordsEasy(_ slot: Int) {
        guard !gameBusy, gameQuestion < 10, gameChoices.indices.contains(slot),
              let choice = root.find("DIBI_Word\(slot+5)") else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = gameChoices[slot] == gameAnswer
        noteWordsAttempt(correct)
        let mark = showWordsMark(correct, over: choice)
        if correct {
            gameAudio(["\(easyVoice)yes\(Int.random(in: 1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.incrementGamePoints(5) {
                    self.easyPause { self.gameQuestion += 1; self.nextWordsEasyQuestion() }
                }
            }
        } else {
            gameAudio(["\(easyVoice)\(wordsPrefix)\(gameChoices[slot]).aif", "\(easyVoice)no\(Int.random(in: 1...4)).aif"]) {
                mark?.properties["Visible"] = false
                self.gameScore = max(0,self.gameScore - 2); self.updateGameScore()
                self.easyPause { self.sayWordsQuestion() }
            }
        }
    }
}
