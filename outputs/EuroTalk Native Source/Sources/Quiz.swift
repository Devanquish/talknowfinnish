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
        let scores = currentLearner?.bestScores ?? [:]
        var total = 0
        for (offset, category) in categories.enumerated() {
            for mode in ["Easy","Hard"] {
                let score = scores["TForm_Quiz\(mode)-\(category)"] ?? -1
                let label = root.find("Label_\(mode)\(offset+1)")
                label?.properties["Visible"] = score >= 0
                label?.properties["Caption"] = String(max(0,score))
                if score >= 0 { total += score }
            }
        }
        // 0050f1be shows the aggregate even before the first attempt.
        root.find("Label_Total")?.properties["Caption"] = String(total)
        root.find("Label_Total")?.properties["Visible"] = true
        quizMenuSide = -1
        selectQuizMenuSide(1)
    }

    func selectQuizMenuSide(_ side: Int) {
        guard screen == "TForm_QuizMenu" else { return }
        guard side != quizMenuSide else { return }
        quizMenuSide = side
        quizMenuMotion = nil
        for mode in ["Easy","Hard"] {
            root.find("DIBIS_"+mode+"Deal")?.properties["ImageIndex"] = 5
            root.find("DIBIS_"+mode+"Head")?.properties["ImageIndex"] = 0
        }
        scheduleQuizMenuIdle(now:ProcessInfo.processInfo.systemUptime)
        // FUN_0050f644: easy half hides EasyLightOff; hard half hides
        // HardLightOff.  The supplied background provides the lit artwork.
        root.find("DIBI_EasyLightOff")?.properties["Visible"] = side != 0
        root.find("DIBI_HardLightOff")?.properties["Visible"] = side != 1
        needsDisplay = true
    }

    private func scheduleQuizMenuIdle(now: Double) {
        quizMenuNext = now + Double(effectRandom.draw(in:0..<2500))/1000
    }

    // Timer1Timer 0050f724 selects a two-second deal or a short head movement.
    func advanceQuizMenu(now: Double = ProcessInfo.processInfo.systemUptime) {
        guard screen == "TForm_QuizMenu", now >= quizMenuNext else { return }
        let prefix = quizMenuSide == 0 ? "DIBIS_Easy" : "DIBIS_Hard"
        guard let deal = root.find(prefix+"Deal"), let head = root.find(prefix+"Head") else { return }
        if quizMenuMotion == nil {
            quizMenuMotion = (now,effectRandom.draw(in:0..<7),deal.number("ImageIndex") != 0)
        }
        guard let motion = quizMenuMotion else { return }
        let elapsed = max(0,now-motion.start)
        if motion.choice == 0 {
            // 0050f7d8 dispatches steps 0/9 and 1/8 to Head, 2...7 to Deal.
            let step = min(9,Int(elapsed*9/2))
            let index = motion.reverse ? 9-step : step
            head.properties["ImageIndex"] = (index == 0 || index == 9) ? 0 : 1
            deal.properties["ImageIndex"] = min(5,max(0,index-2))
        } else {
            head.properties["ImageIndex"] = elapsed >= 0.1 && elapsed < 0.2 ? (motion.choice <= 2 ? 1 : 2) : 0
        }
        needsDisplay = true
        if elapsed >= (motion.choice == 0 ? 2 : 0.3) {
            quizMenuMotion = nil
            scheduleQuizMenuIdle(now:now)
        }
    }

    func startQuiz(hard: Bool) {
        gameHasAnswered = false
        quizQuitRequested = false; quizShowingResult = false
        section = "Quiz"; quizHard = hard; quizSpreadSize = 2; quizTimedMode = false
        gameQuestion = 0; gameScore = 0; gameBusy = true; endQuizWait()
        quizCards = []; quizRemaining = []
        quizAnswerClock.reset(seconds: 0)
        quizCoverAngle = 0; quizPreviewCounting = false; quizClockHasStarted = false
        quizAdaptiveWeights = Dictionary(uniqueKeysWithValues: (1...8).map {
            ($0, restoredAdaptiveWeights(for: Self.quizTopics[$0]))
        })
        quizPool = quizCatalogForCurrentCategory()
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
        later(0.5) { self.startQuizRound() }
    }

    func startQuizRound() {
        guard quizSpreadSize <= (quizHard ? 11 : 10) else { finishQuiz() ; return }
        // StartRoundExit copies the complete catalog anew; QuizChop then
        // draws by learner weight without replacement within this spread.
        quizPool = quizCatalogForCurrentCategory()
        guard quizPool.count >= quizSpreadSize else { finishQuiz(); return }
        // Original DAT_0054fcf4 supplies the initial angle; WaitUserEntry
        // converts the remaining angle to milliseconds at 31 degrees/sec.
        quizAnswerClock.reset(seconds: Double(Int(Self.quizCoverAngles[quizSpreadSize]) * 1000 / 31) / 1000)
        quizCoverAngle = 0; quizPreviewCounting = false; quizClockHasStarted = false
        quizCards = []
        for _ in 0..<quizSpreadSize {
            let weights = quizPool.map { quizWeight($0) }
            let ticket = lessonRandom.draw(in: 0..<weights.reduce(0, +))
            quizCards.append(quizPool.remove(at: Self.quizWeightedIndex(weights, ticket: ticket)))
        }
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
                guard let id = Int(key), !(category == 1 && excludedGameWord(id)) else { return nil }
                // 004fc198 / 00504a60 set these flags only on recursive mixed draws.
                // Standalone Colours must retain all 12 cards for the 11-card finale.
                if quizCategory == 0 {
                    if selectedSourceLanguage == 32 && category == 3 && [2,3,12].contains(id) { return nil }
                    if selectedSourceLanguage == 33 && category == 4 && [3,6].contains(id) { return nil }
                }
                return QuizCard(category:category,id:id)
            }.sorted { $0.id < $1.id }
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
        back?.properties["ImageIndex"] = slot*3
        back?.properties["Visible"] = true
        root.find("DIBI_Pic\(slot+1)")?.properties["Visible"] = false
        setQuizArm(slot, extended: true)
        needsDisplay = true
        quizDealProbe?(slot,false)
        // DealCardEntry animates the three card frames over 300 ms.
        later(0.15) { back?.properties["ImageIndex"] = slot*3+1; self.needsDisplay = true }
        later(0.3) {
            back?.properties["ImageIndex"] = slot*3+2
            self.root.find("DIBI_Pic\(slot+1)")?.properties["Visible"] = true
            self.setQuizArm(slot, extended: false)
            self.quizCoverAngle = Self.quizCoverAngles[slot+1]
            self.root.find("DIBIS_Num\(slot+1)")?.properties["Visible"] = true
            self.needsDisplay = true
            self.quizDealProbe?(slot,true)
            // Easy enters SayWord; Hard enters a silent 300 ms Deal2.
            if self.quizHard { self.later(0.3) { self.dealQuizCard(slot+1) } }
            else { self.gameAudio([card.sound]) { self.dealQuizCard(slot+1) } }
        }
    }

    func turnQuizCards(_ slot: Int) {
        if slot == 0 { quizPreviewCounting = false; quizCoverAngle = 0 }
        guard slot < quizCards.count else { chooseQuizTarget(); return }
        flipQuizCard(slot, faceUp: false, duration: 0.1, click: false) {
            self.turnQuizCards(slot+1)
        }
    }

    func chooseQuizTarget() {
        // NextCardExit (004fd4ec / 005062c8) increments the original 1-based
        // answer counter and continues only while it is < spread size.
        // The last card is not asked: spreads 2...10 yield 45 points in
        // Easy, and spreads 2...11 yield 55 in Hard.
        guard quizRemaining.count > 1 else {
            beginQuizUndeal()
            return
        }
        quizTargetSlot = quizRemaining.sorted()[lessonRandom.draw(in:0..<quizRemaining.count)]
        quizAttemptRecorded = false
        sayQuizTarget()
    }

    func sayQuizTarget() {
        guard quizCards.indices.contains(quizTargetSlot), quizRemaining.contains(quizTargetSlot) else { return }
        quizAnswerClock.pause()
        endQuizWait()
        let serial = quizTimerSerial
        gameBusy = true
        gameAudio([quizCards[quizTargetSlot].sound]) {
            if self.quizQuitRequested { self.finishQuiz(); return }
            self.gameBusy = false
            self.beginQuizWait(serial:serial)
            if self.quizHard && self.quizTimedMode && (!self.gameTesting || self.quizClockTesting) {
                self.quizAnswerClock.resume()
                self.quizClockHasStarted = true
                let timeout = self.quizAnswerClock.remaining()
                self.later(timeout) {
                    guard self.quizTimerSerial == serial, !self.gameBusy, self.quizRemaining.contains(self.quizTargetSlot) else { return }
                    self.endQuizWait()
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
        beginQuizUndeal()
    }

    func answerQuiz(_ slot: Int) {
        guard !gameBusy, quizRemaining.contains(slot), quizCards.indices.contains(slot) else { return }
        // Original WaitUserExit sets +0x538 only for an actual card answer.
        // Repeat, timeout and quit do not make a new result eligible to save.
        gameHasAnswered = true
        quizAnswerClock.pause()
        endQuizWait(); gameBusy = true
        if quizHard && !quizTimedMode {
            flipQuizCard(slot, faceUp: true, duration: 0.3, click: true) {
                self.reactToQuizAnswer(slot)
            }
        } else { reactToQuizAnswer(slot) }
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

    // Original Quit defers through WaitUser while narration/feedback is active.
    func requestQuizExit() {
        quizQuitRequested = true
        if !gameHasAnswered { show("TForm_QuizMenu"); return }
        guard !quizShowingResult else { return }
        if !gameBusy { finishQuiz() }
    }

    func completeQuizFinale() {
        guard quizShowingResult,
              screen == "TForm_QuizEasy" || screen == "TForm_QuizHard" else { return }
        // Finished has no blocking trigger; OnStop routes to QuizMenu.
        completeGameFinale()
    }

    func finishQuiz() {
        guard !quizShowingResult else { return }
        quizShowingResult = true
        quizAnswerClock.pause()
        endQuizWait()
        // WaitUserExit (004fd0c8 / 00505b58) goes directly to ShowScore.
        // Only a completed spread goes through UndealCard.
        if !quizQuitRequested {
            for slot in 1...11 {
                root.find("DIBIS_Card\(slot)")?.properties["Visible"] = false
                root.find("DIBI_Pic\(slot)")?.properties["Visible"] = false
            }
        }
        finishHardGame()
    }
}
