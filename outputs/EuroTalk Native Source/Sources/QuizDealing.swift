import AppKit

extension CourseView {
    // Original tables 0054fbc0/0054fbec and 0054fc98/0054fcc4, indexed 1...11.
    func setQuizArm(_ slot: Int, extended: Bool) {
        let sides = [1, 0, 1, 1, 0, 1, 0, 1, 0, 1, 0]
        let poses = [1, 1, 2, 3, 2, 4, 3, 5, 4, 6, 5]
        guard sides.indices.contains(slot),
              let arm = root.find(sides[slot] == 0 ? "DIBIS_LArm" : "DIBIS_RArm") else { return }
        arm.properties["ImageIndex"] = extended ? poses[slot] : 0
        if extended { bringToFront(arm) }
        else {
            func moveBack(_ parent: Element) -> Bool {
                if let index = parent.children.firstIndex(where: { $0 === arm }) {
                    parent.children.insert(parent.children.remove(at: index), at: 0)
                    return true
                }
                for child in parent.children where moveBack(child) { return true }
                return false
            }
            _ = moveBack(root)
        }
        needsDisplay = true
    }

    func beginQuizUndeal() {
        quizAnswerClock.pause(); quizTimerSerial += 1
        gameBusy = true; quizRemaining = []
        undealQuizCard(0)
    }

    func undealQuizCard(_ slot: Int) {
        guard slot < quizCards.count else {
            quizSpreadSize += 1
            if quizSpreadSize > (quizHard ? 11 : 10) { finishQuiz(); return }
            if quizHard && quizSpreadSize == 7 {
                quizTimedMode = true
                gameAudio(["dingding.wav"]) { self.later(0.5) { self.startQuizRound() } }
            } else { later(0.5) { self.startQuizRound() } }
            return
        }
        setQuizArm(slot, extended: true)
        // UndealCard's original base Duration is 100 ms, with ExtraTime 100.
        later(0.1) {
            self.root.find("DIBIS_Card\(slot+1)")?.properties["Visible"] = false
            self.root.find("DIBI_Pic\(slot+1)")?.properties["Visible"] = false
            self.setQuizArm(slot, extended: false)
            let count = self.quizCards.count-slot-1
            self.root.find("DIBIS_Num\(count+1)")?.properties["Visible"] = false
            if !self.quizHard { self.quizCoverAngle = Self.quizCoverAngles[count] }
            self.needsDisplay = true
            self.later(0.1) { self.undealQuizCard(slot+1) }
        }
    }
}
