import AppKit

extension CourseView {
    func runGameExitChecks() throws {
        func require(_ value: Bool, _ message: String) throws {
            if !value { throw NSError(domain:"GameExitCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        gameTesting = true
        defer { gameGeneration += 1; gameTesting = false }
        var checked = 0
        for topic in sections {
            for mode in ["Easy","Hard"] {
                section = topic
                show("TForm_\(topic)Menu")
                if topic == "Quiz" { selectQuizMenuSide(mode == "Hard" ? 1 : 0) }
                let buttonName = topic == "Quiz" ? "DIBBS_\(mode)9" : "DIBBS_\(mode)"
                guard let enter = root.find(buttonName) else {
                    throw NSError(domain:"GameExitCheck",code:2,userInfo:[NSLocalizedDescriptionKey:buttonName+" in "+screen])
                }
                activate(enter)
                try require(isNativeGame,"Menu enters a game: \(topic) \(mode)")
                let game = screen
                let scoreKey = topic == "Quiz" ? "\(game)-0" :
                    (["Words","Phrases"].contains(topic) ? "\(game)-\(topic)" : game)
                gameScore = 3
                gameHasAnswered = true // Fixture represents an already answered game.
                var staleCallbackRan = false
                later(0) { staleCallbackRan = true }
                audioQueue = ["pending-question"]
                audioCompletion = { staleCallbackRan = true }
                guard let quit = root.find("DIBButton_Quit") else { throw NSError(domain:"GameExitCheck",code:3) }
                gameBusy = false // Fixture is at the original input state.
                activate(quit)
                try require(screen == game && gameShowingResult,"Answered game exits through its result")
                completeGameFinale()
                try require(screen == "TForm_\(topic)Menu","Original stop destination: \(game)")
                try require(currentLearner?.bestScores[scoreKey] == 3,"Result saved in the correct topic/mode: \(game)")
                try require(audio == nil && audioQueue.isEmpty && audioCompletion == nil,"Exit clears old narration")
                RunLoop.current.run(until:Date(timeIntervalSinceNow:0.01))
                try require(!staleCallbackRan,"Exited game cannot advance later")
                // Normal completion also routes automatically, including shared
                // Words/Phrases and Food/Body/Shopping forms.
                activate(root.find(buttonName)!)
                gameGeneration += 1
                gameHasAnswered = true; gameScore = 4
                finishHardGame()
                try require(screen == game,"Result is presented before completion")
                completeGameFinale()
                try require(screen == "TForm_\(topic)Menu" && gameFinaleFinished,"Finale returns to its own menu")
                try require(currentLearner?.bestScores[scoreKey] == 4,"Finale preserves its completed result")
                // Leave before answering with a real, muted two-file queue.
                // Simulate a completion already dispatched and another arriving
                // after the next form has replaced the player.
                activate(root.find(buttonName)!)
                gameGeneration += 1
                gameTesting = false
                var oldRan = false
                gameAudio(["mfw1.aif","ffw1.aif"]) { oldRan = true }
                guard let old = audio, old.isPlaying, old.volume == 0 else {
                    throw NSError(domain:"ExitAudio."+game,code:4)
                }
                audioPlayerDidFinishPlaying(old,successfully:true)
                navigateBack()
                try require(screen == "TForm_"+topic+"Menu" && !old.isPlaying && old.delegate == nil &&
                            audio == nil && audioQueue.isEmpty,"Escape during queued prompt "+game)
                try require(currentLearner?.bestScores[scoreKey] == 4,"Unanswered exit overwrote "+scoreKey)
                gameTesting = true
                let nextIndex = (sections.firstIndex(of:topic)! + (mode == "Hard" ? 1 : 0)) % sections.count
                let nextTopic = sections[nextIndex]
                if nextTopic != topic {
                    navigateBack()
                    try require(screen == "TForm_Menu","Return to main before "+nextTopic)
                    activate(root.find("DIBIS_Sect\(nextIndex+1)")!)
                    try require(screen == "TForm_"+nextTopic+"Menu","Switch to "+nextTopic)
                }
                if nextTopic == "Quiz" { selectQuizMenuSide(mode == "Hard" ? 1 : 0) }
                let nextButton = "DIBBS_"+mode+(nextTopic == "Quiz" ? "9" : "")
                activate(root.find(nextButton)!)
                let newGame = screen
                try require(isNativeGame && section == nextTopic && newGame.hasSuffix(mode),"New game "+nextTopic)
                gameGeneration += 1
                gameTesting = false
                var newRan = false
                gameAudio(["ffw2.aif","mfw2.aif"]) { newRan = true }
                guard let fresh = audio, fresh.isPlaying, fresh.volume == 0 else {
                    throw NSError(domain:"ReentryAudio."+game,code:5)
                }
                let serial = audioGeneration
                audioPlayerDidFinishPlaying(old,successfully:false)
                RunLoop.current.run(until:Date(timeIntervalSinceNow:0.03))
                try require(!oldRan && !newRan && fresh === audio && audioGeneration == serial &&
                            fresh.isPlaying && audioQueue == ["mfw2.aif"] && speakingVoice == "f" &&
                            screen == newGame && !gameHasAnswered,"Stale player changed new prompt "+game)
                navigateBack()
                try require(screen == "TForm_"+nextTopic+"Menu" && !fresh.isPlaying,"Return after replay "+game)
                gameTesting = true
                checked += 1
            }
        }
        print("Game exit checks passed: \(checked) menu/game/return routes, score destinations, muted reentry and stale player cancellation. Original transition timing remains unverified.")
    }
}
