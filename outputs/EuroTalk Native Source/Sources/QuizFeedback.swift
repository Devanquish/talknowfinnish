import AppKit

extension CourseView {
    func flipQuizCard(_ slot: Int, faceUp: Bool, duration: Double, click: Bool,
                      completion: @escaping () -> Void) {
        guard let card = root.find("DIBIS_Card\(slot+1)") else { return }
        let picture = root.find("DIBI_Pic\(slot+1)")
        if click { gameAudio(["click.wav"]) {} }
        setQuizArm(slot, extended: true)
        if !faceUp { picture?.properties["Visible"] = false }
        card.properties["ImageIndex"] = slot*3 + (faceUp ? 0 : 2)
        later(duration/2) { card.properties["ImageIndex"] = slot*3+1; self.needsDisplay = true }
        later(duration) {
            card.properties["ImageIndex"] = slot*3 + (faceUp ? 2 : 0)
            picture?.properties["Visible"] = faceUp
            self.setQuizArm(slot, extended: false)
            self.needsDisplay = true
            completion()
        }
    }

    func animateQuizReaction(_ slot: Int, correct: Bool, completion: @escaping () -> Void) {
        let marker = root.find(correct ? "DIBI_Tick" : "DIBI_Cross")
        if let card = root.find("DIBIS_Card\(slot+1)"), let marker = marker {
            // FUN_004de83c centers the mark on the selected card.
            marker.properties["Left"] = card.number("Left") + card.number("Width")/2 - marker.number("Width")/2
            marker.properties["Top"] = card.number("Top") + card.number("Height")/2 - marker.number("Height")/2
            marker.properties["Visible"] = true
        }
        // RightNod / WrongShake: eight explicit frames over 800 ms.
        let frames = correct ? [10, 0, 11, 0, 10, 0, 11, 0] : [8, 0, 9, 0, 8, 0, 9, 0]
        root.find("DIBIS_Head")?.properties["ImageIndex"] = frames[0]
        for index in 1..<frames.count {
            later(Double(index)/10) {
                self.root.find("DIBIS_Head")?.properties["ImageIndex"] = frames[index]
                self.needsDisplay = true
            }
        }
        needsDisplay = true
        later(0.8) {
            marker?.properties["Visible"] = false
            self.needsDisplay = true
            completion()
        }
    }

    func reactToQuizAnswer(_ slot: Int) {
        recordQuizAttempt(correct: slot == quizTargetSlot)
        if slot == quizTargetSlot {
            animateQuizReaction(slot, correct: true) {
                self.gameScore += 1; self.updateQuizScore()
                self.gameAudio(["bing.wav"]) {
                    self.quizRemaining.remove(slot)
                    // NextCard flips Easy/timed cards down. In the memory
                    // phase the successful card stays face up until Undeal.
                    if !self.quizHard || self.quizTimedMode {
                        self.flipQuizCard(slot, faceUp: false, duration: 0.3, click: true) {
                            self.chooseQuizTarget()
                        }
                    } else { self.chooseQuizTarget() }
                }
            }
        } else {
            gameAudio([quizCards[slot].sound]) {
                self.animateQuizReaction(slot, correct: false) {
                    self.gameScore = max(0, self.gameScore-1); self.updateQuizScore()
                    if self.quizHard && !self.quizTimedMode {
                        self.flipQuizCard(slot, faceUp: false, duration: 0.3, click: true) {
                            self.sayQuizTarget()
                        }
                    } else { self.sayQuizTarget() }
                }
            }
        }
    }
}
