import AppKit

extension CourseView {
    // Shared source-state pattern: WrongExit -> NoEntry -> ExtraTime500.
    func playWrongFeedback(word: String, voice: String, mark: Element?, then: @escaping () -> Void) {
        gameAudio([word]) {
            mark?.properties["Visible"] = false
            self.gameScore = max(0,self.gameScore-2); self.updateGameScore()
            self.gameAudio(["\(voice)no\(Int.random(in:1...4)).aif"]) {
                self.easyPause(then)
            }
        }
    }
    // RightExit hides the tick only after its post-audio 500 ms delay.
    func playRightFeedback(voice: String, mark: Element?, then: @escaping () -> Void) {
        gameAudio(["\(voice)yes\(Int.random(in:1...4)).aif"]) {
            self.easyPause {
                mark?.properties["Visible"] = false
                then()
            }
        }
    }
}
