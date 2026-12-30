import AppKit

extension Element {
    // Delphi 004de83c halves each dimension separately with integer division.
    func centerFeedback(over choice: Element) {
        for (axis,size) in [("Left","Width"),("Top","Height")] {
            properties[axis] = choice.number(axis) + Double(Int(choice.number(size))/2 - Int(number(size))/2)
        }
    }
}

extension CourseView {
    // Shared source-state pattern: WrongExit -> NoEntry -> ExtraTime500.
    func playWrongFeedback(word: String, voice: String, mark: Element?, then: @escaping () -> Void) {
        gameAudio([word]) {
            mark?.properties["Visible"] = false
            self.gameScore = max(0,self.gameScore-2); self.updateGameScore()
            self.gameAudio(["\(voice)no\(self.effectRandom.draw(in:1..<5)).aif"]) {
                self.easyPause(then)
            }
        }
    }
    // RightExit hides the tick only after its post-audio 500 ms delay.
    func playRightFeedback(voice: String, mark: Element?, then: @escaping () -> Void) {
        gameAudio(["\(voice)yes\(self.effectRandom.draw(in:1..<5)).aif"]) {
            self.easyPause {
                mark?.properties["Visible"] = false
                then()
            }
        }
    }
}
