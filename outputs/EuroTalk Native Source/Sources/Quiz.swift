import AppKit

struct QuizCard: Hashable {
    let category: Int
    let id: Int
    var prefix: String { ["", "fw", "fd", "co", "fg", "sc", "t", "sh", "cy"][category] }
    var sound: String { "m\(prefix)\(id).aif" }
}

// Recovered from TForm_QuizEasy 004fbd44–004fd734 and QuizHard
// 0050460c–005065c0. The original forms and all card faces come from the CD.
extension CourseView {
    func configureQuizMenu() {
        // 0050f0f8 reads result types 5 and 6 for the eight individual
        // courses plus the ninth (all-courses) Quiz button.  Labels remain
        // hidden until that exact route has been completed, just as they do
        // in the Delphi form.
        let categories = Array(1...8) + [0]
        for (offset, category) in categories.enumerated() {
            let slot = offset + 1
            let easy = currentLearner?.bestScores["TForm_QuizEasy-\(category)"]
            let hard = currentLearner?.bestScores["TForm_QuizHard-\(category)"]
            root.find("Label_Easy\(slot)")?.properties["Caption"] = easy.map(String.init) ?? "0"
            root.find("Label_Easy\(slot)")?.properties["Visible"] = easy != nil
            root.find("Label_Hard\(slot)")?.properties["Caption"] = hard.map(String.init) ?? "0"
            root.find("Label_Hard\(slot)")?.properties["Visible"] = hard != nil
        }
        let total = categories.reduce(0) { partial, category in
            partial + (currentLearner?.bestScores["TForm_QuizEasy-\(category)"] ?? 0)
                + (currentLearner?.bestScores["TForm_QuizHard-\(category)"] ?? 0)
        }
        root.find("Label_Total")?.properties["Caption"] = String(total)
        root.find("Label_Total")?.properties["Visible"] = total > 0
        quizMenuSide = 1
        selectQuizMenuSide(quizMenuSide)
    }

    func selectQuizMenuSide(_ side: Int) {
        guard screen == "TForm_QuizMenu" else { return }
        quizMenuSide = side
        // FUN_0050f644: easy half hides EasyLightOff; hard half hides
        // HardLightOff.  The supplied background provides the lit artwork.
        root.find("DIBI_EasyLightOff")?.properties["Visible"] = side != 0
        root.find("DIBI_HardLightOff")?.properties["Visible"] = side != 1
        needsDisplay = true
    }

    func startQuiz(hard: Bool) {
        section = "Quiz"; quizHard = hard; quizSpreadSize = 2; quizTimedMode = false
        gameQuestion = 0; gameScore = 0; gameBusy = true; quizTimerSerial += 1
        quizCards = []; quizRemaining = []
        quizAnswerClock.reset(seconds: 0)
        quizCoverAngle = 0; quizPreviewCounting = false; quizClockHasStarted = false
        let categories = quizCategory == 0 ? Array(1...8) : [quizCategory]
        quizPool = categories.flatMap { category in
            (quizCatalog[String(category)] ?? [:]).keys.compactMap { key -> QuizCard? in
                guard let id = Int(key) else { return nil }
                return QuizCard(category: category, id: id)
            }
        }.shuffled()
        if let icon = quizCatalog[String(quizCategory)]?["icon"] { replaceAsset(7, icon) }
        for slot in 1...11 {
            root.find("DIBIS_Card\(slot)")?.properties["Visible"] = false
            root.find("DIBI_Pic\(slot)")?.properties["Visible"] = false
            root.find("DIBIS_Num\(slot)")?.properties["Visible"] = false
        }
        for digit in ["H", "T", "U"] {
            let node = root.find("DIBI_Score\(digit)")
            node?.properties["NumImagesY"] = 10
            node?.properties["ImageIndex"] = 0
            node?.properties["Visible"] = digit == "U"
        }
        for name in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "Label_EndScore"] { root.find(name)?.properties["Visible"] = false }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = false }
        root.find("DIBIS_Head")?.properties["ImageIndex"] = 0
        updateQuizScore()
        later(0.35) { self.startQuizRound() }
    }

    func startQuizRound() {
        guard quizSpreadSize <= (quizHard ? 11 : 10) else { finishQuiz() ; return }
        if quizPool.count < quizSpreadSize { quizPool = quizCatalogForCurrentCategory().shuffled() }
        guard quizPool.count >= quizSpreadSize else { finishQuiz(); return }
        // Original DAT_0054fcf4 supplies the initial angle; WaitUserEntry
        // converts the remaining angle to milliseconds at 31 degrees/sec.
        quizAnswerClock.reset(seconds: Double(Int(Self.quizCoverAngles[quizSpreadSize]) * 1000 / 31) / 1000)
        quizCoverAngle = 0; quizPreviewCounting = false; quizClockHasStarted = false
        quizCards = Array(quizPool.prefix(quizSpreadSize))
        quizPool.removeFirst(quizSpreadSize)
        quizRemaining = Set(0..<quizSpreadSize)
        gameQuestion = quizSpreadSize - 1
        for slot in 1...11 {
            root.find("DIBIS_Card\(slot)")?.properties["Visible"] = false
            root.find("DIBI_Pic\(slot)")?.properties["Visible"] = false
            root.find("DIBIS_Num\(slot)")?.properties["Visible"] = false
            root.find("DIBIS_Num\(slot)")?.properties["ImageIndex"] = slot - 1
        }
        gameBusy = true; needsDisplay = true
        dealQuizCard(0)
    }

    func quizCatalogForCurrentCategory() -> [QuizCard] {
        let categories = quizCategory == 0 ? Array(1...8) : [quizCategory]
        return categories.flatMap { category in
            (quizCatalog[String(category)] ?? [:]).keys.compactMap { key -> QuizCard? in
                guard let id = Int(key) else { return nil }
                return QuizCard(category:category,id:id)
            }
        }
    }

    func dealQuizCard(_ slot: Int) {
        guard slot < quizCards.count else {
            // Hard begins as a memory exercise: show the cards briefly, then
            // turn them over.  After ChangeGame (the seven-card spread) the
            // source state list enters StartSpread directly and cards remain
            // visible while the answer timer runs.
            if quizHard && !quizTimedMode {
                quizPreviewClock.reset(seconds: Double(quizSpreadSize))
                quizPreviewClock.resume(); quizPreviewCounting = true
                later(Double(quizSpreadSize)) { self.turnQuizCards(0) }
            } else { chooseQuizTarget() }
            return
        }
        let card = quizCards[slot]
        if let face = quizCatalog[String(card.category)]?[String(card.id)] { replaceAsset(slot+8, face) }
        let back = root.find("DIBIS_Card\(slot+1)")
        back?.properties["ImageIndex"] = slot*3+2
        back?.properties["Visible"] = true
        root.find("DIBI_Pic\(slot+1)")?.properties["Visible"] = true
        needsDisplay = true
        gameAudio([card.sound]) {
            self.quizCoverAngle = Self.quizCoverAngles[slot+1]
            self.root.find("DIBIS_Num\(slot+1)")?.properties["Visible"] = true
            self.needsDisplay = true
            self.later(0.25) { self.dealQuizCard(slot+1) }
        }
    }

    func turnQuizCards(_ slot: Int) {
        if slot == 0 { quizPreviewCounting = false; quizCoverAngle = 0 }
        guard slot < quizCards.count else { chooseQuizTarget(); return }
        root.find("DIBI_Pic\(slot+1)")?.properties["Visible"] = false
        root.find("DIBIS_Card\(slot+1)")?.properties["ImageIndex"] = slot*3
        needsDisplay = true
        later(0.1) { self.turnQuizCards(slot+1) }
    }

    func chooseQuizTarget() {
        // NextCardExit (004fd4ec / 005062c8) increments the original 1-based
        // answer counter and continues only while it is < spread size.
        // The last card is not asked: spreads 2...10 yield 45 points in
        // Easy, and spreads 2...11 yield 55 in Hard.
        guard quizRemaining.count > 1, let target = quizRemaining.randomElement() else {
            later(0.4) {
                for slot in 1...self.quizCards.count {
                    self.root.find("DIBIS_Card\(slot)")?.properties["Visible"] = false
                    self.root.find("DIBI_Pic\(slot)")?.properties["Visible"] = false
                }
                self.quizSpreadSize += 1
                // TForm_QuizHard changes from memory to timed play between
                // the six- and seven-card spreads (ChangeGameEntry).
                if self.quizHard && self.quizSpreadSize == 7 {
                    self.quizTimedMode = true
                    self.gameAudio(["dingding.wav"]) { self.startQuizRound() }
                }
                else { self.startQuizRound() }
            }
            return
        }
        quizTargetSlot = target
        sayQuizTarget()
    }

    func sayQuizTarget() {
        guard quizCards.indices.contains(quizTargetSlot), quizRemaining.contains(quizTargetSlot) else { return }
        quizAnswerClock.pause()
        quizTimerSerial += 1
        let serial = quizTimerSerial
        gameBusy = true
        gameAudio([quizCards[quizTargetSlot].sound]) {
            self.gameBusy = false
            if self.quizHard && self.quizTimedMode && (!self.gameTesting || self.quizClockTesting) {
                self.quizAnswerClock.resume()
                self.quizClockHasStarted = true
                let timeout = self.quizAnswerClock.remaining()
                self.later(timeout) {
                    guard self.quizTimerSerial == serial, !self.gameBusy, self.quizRemaining.contains(self.quizTargetSlot) else { return }
                    self.quizTimerSerial += 1
                    self.quizAnswerClock.pause()
                    self.gameBusy = true
                    // Timeout routes through Undeal in the original state
                    // list: discard this spread and proceed to the next one,
                    // instead of ending the whole game immediately.
                    self.gameAudio(["gong.wav"]) { self.timeoutQuizRound() }
                }
            }
        }
    }

    func timeoutQuizRound() {
        quizAnswerClock.pause()
        quizTimerSerial += 1
        for slot in 1...quizCards.count {
            root.find("DIBIS_Card\(slot)")?.properties["Visible"] = false
            root.find("DIBI_Pic\(slot)")?.properties["Visible"] = false
        }
        quizRemaining = []
        quizSpreadSize += 1
        later(0.35) { self.startQuizRound() }
    }

    func answerQuiz(_ slot: Int) {
        guard !gameBusy, quizRemaining.contains(slot), quizCards.indices.contains(slot) else { return }
        quizAnswerClock.pause()
        quizTimerSerial += 1; gameBusy = true
        let card = quizCards[slot]
        if quizHard && !quizTimedMode {
            root.find("DIBIS_Card\(slot+1)")?.properties["ImageIndex"] = slot*3+2
            root.find("DIBI_Pic\(slot+1)")?.properties["Visible"] = true
        }
        let right = slot == quizTargetSlot
        root.find("DIBIS_Head")?.properties["ImageIndex"] = right ? 10 : 8
        root.find(right ? "DIBI_Tick" : "DIBI_Cross")?.properties["Visible"] = true
        needsDisplay = true
        if right {
            gameAudio(["bing.wav"]) {
                self.gameScore += 1; self.updateQuizScore()
                self.quizRemaining.remove(slot)
                self.later(0.7) {
                    self.root.find("DIBIS_Card\(slot+1)")?.properties["Visible"] = false
                    self.root.find("DIBI_Pic\(slot+1)")?.properties["Visible"] = false
                    self.root.find("DIBI_Tick")?.properties["Visible"] = false
                    self.root.find("DIBIS_Head")?.properties["ImageIndex"] = 0
                    self.chooseQuizTarget()
                }
            }
        } else {
            gameAudio([card.sound]) {
                self.gameScore = max(0,self.gameScore-1); self.updateQuizScore()
                self.later(0.8) {
                    if self.quizHard && !self.quizTimedMode {
                        self.root.find("DIBIS_Card\(slot+1)")?.properties["ImageIndex"] = slot*3
                        self.root.find("DIBI_Pic\(slot+1)")?.properties["Visible"] = false
                    }
                    self.root.find("DIBI_Cross")?.properties["Visible"] = false
                    self.root.find("DIBIS_Head")?.properties["ImageIndex"] = 0
                    self.sayQuizTarget()
                }
            }
        }
    }

    func updateQuizScore() {
        updateGameScore()
        let score = min(999,max(0,gameScore))
        for (name,value,visible) in [("H",score/100,score>=100),("T",(score/10)%10,score>=10),("U",score%10,true)] {
            let digit = root.find("DIBI_Score\(name)")
            digit?.properties["ImageIndex"] = value
            digit?.properties["Visible"] = visible
        }
        needsDisplay = true
    }

    func finishQuiz() {
        quizAnswerClock.pause()
        quizTimerSerial += 1
        for slot in 1...11 {
            root.find("DIBIS_Card\(slot)")?.properties["Visible"] = false
            root.find("DIBI_Pic\(slot)")?.properties["Visible"] = false
        }
        finishHardGame()
    }
}
