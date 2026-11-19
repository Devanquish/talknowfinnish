import AppKit

extension CourseView {
    // Non-Quiz SayWord/Speak has ettMouseAction, not ettEndPlay.
    // Original entry plays the prompt without disabling answers; exit stops it.
    func playNativeGameQuestion(_ names: [String]) {
        if gameQuitRequested { finishHardGame(); return }
        gameBusy = false
        gameAudio(names) {}
    }

    func requestNativeGameExit() {
        gameQuitRequested = true
        if !gameHasAnswered { show("TForm_" + section + "Menu"); return }
        guard !gameShowingResult else { return }
        // Reactions/dealing retain the request until SayWord/Speak entry.
        if !gameBusy { finishHardGame() }
    }
}
