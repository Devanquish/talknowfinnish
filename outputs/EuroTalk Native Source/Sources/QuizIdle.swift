import AppKit

extension CourseView {
    // Timer_IdleTimer 004fcec4 / 00505954. Cases 0 and 1 share a strip.
    static let quizIdleFrames = [
        [0,1,0], [0,1,0], [0,2,0,3,0], [0,4,0,4,0],
        [0,5,0], [0,12,0,12,0], [0,1,2,3,4,3,2,1,0]
    ]

    func endQuizWait() {
        quizTimerSerial += 1
        root.find("DIBIS_Drum")?.properties["Visible"] = false
        for name in ["DIBIS_Drum","DIBIS_Head"] {
            root.find(name)?.properties["ImageIndex"] = 0
        }
        needsDisplay = true
    }

    func beginQuizWait(serial: Int) {
        guard serial == quizTimerSerial, !gameBusy else { return }
        root.find("DIBIS_Drum")?.properties["Visible"] = true
        needsDisplay = true
        if !gameTesting { scheduleQuizIdle(serial:serial) }
    }

    private func scheduleQuizIdle(serial: Int) {
        // 004fce98 / 00505928 restart Timer_Idle after each sequence.
        later(Double(effectRandom.draw(in:0..<2500))/1000) {
            guard self.quizTimerSerial == serial, !self.gameBusy else { return }
            self.playQuizIdle(self.effectRandom.draw(in:Self.quizIdleFrames.indices), serial:serial)
        }
    }

    func playQuizIdle(_ choice: Int, serial: Int) {
        let frames = Self.quizIdleFrames[choice]
        let name = choice == 6 ? "DIBIS_Drum" : "DIBIS_Head"
        for index in 0...frames.count {
            later(Double(index) / 10) {
                guard self.quizTimerSerial == serial, !self.gameBusy else { return }
                if index == frames.count {
                    if !self.gameTesting { self.scheduleQuizIdle(serial:serial) }
                    return
                }
                self.root.find(name)?.properties["ImageIndex"] = frames[index]
                self.needsDisplay = true
            }
        }
    }
}
