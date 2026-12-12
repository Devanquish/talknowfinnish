import AppKit

extension CourseView {
    func runGameVoiceChecks() throws {
        func require(_ ok: Bool, _ message: String) throws {
            if !ok { throw NSError(domain:"GameVoiceCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        defer { stopCourseAudio(); gameGeneration += 1; gameTesting = false }
        let prefixes = ["Words":"fw","Phrases":"use","Food":"fd","Colours":"co","Body":"fg","Numbers":"nu","Time":"t","Shopping":"sh","Countries":"cy"]
        var checked = 0
        for topic in sections where topic != "Quiz" {
            for mode in ["Easy","Hard"] {
                gameTesting = true; section = topic; show("TForm_\(topic)Menu")
                guard let entry = root.find("DIBBS_\(mode)") else { throw NSError(domain:"GameVoiceCheck",code:2) }
                activate(entry); gameGeneration += 1; gameBusy = false
                gameTesting = false
                let form = screen, answer = gameAnswer, question = gameQuestion, score = gameScore
                let fixed: String? = form == "TForm_WordsEasy" ? "m" :
                    (["TForm_TimeEasy","TForm_ColoursHard","TForm_FoodHard","TForm_BodyHard","TForm_ShoppingHard"].contains(form) ? "f" : nil)
                func click(_ name: String, expected: String) throws {
                    guard let button = root.find(name) else { throw NSError(domain:"GameVoiceCheck",code:3,userInfo:[NSLocalizedDescriptionKey:name+" in "+form]) }
                    let generation = audioGeneration
                    activate(button)
                    let file = expected + prefixes[topic]! + String(answer) + ".aif"
                    try require(audioGeneration > generation && audio?.url?.lastPathComponent == file,
                                "\(form) \(name) expected \(file), got \(audio?.url?.lastPathComponent ?? "no audio")")
                    try require(audio?.isPlaying == true && !gameBusy,"Prompt plays with input enabled")
                    try require(gameAnswer == answer && gameQuestion == question && gameScore == score && !gameHasAnswered,
                                "Voice controls do not change the question/result")
                    guard let actor = actors[expected], let player = audio else { throw NSError(domain:"GameVoiceCheck",code:4) }
                    try require(actor.mode == "Speak" && actors[expected == "m" ? "f" : "m"]?.mode == "Idle", "Only selected actor speaks")
                    // Simulate an early wall-clock start without delaying playback.
                    actor.began -= 2
                    let frame = actor.currentFrameIndex
                    try require(abs(frame - actor.frameIndex(elapsed:player.currentTime)) <= 1, "Speech frame follows recording on replay: \(file)")
                    checked += 1
                }
                for _ in 0..<2 {
                    try click("DIBButton_Play",expected:fixed ?? (easyVoice == "m" ? "f" : "m"))
                }
                if fixed == nil {
                    try click("EtCM_MaleSpeaker",expected:"m")
                    try click("EtCM_FemaleSpeaker",expected:"f")
                }
                let scoreVoice = fixed ?? (easyVoice == "m" ? "f" : "m")
                gameScore = 42
                finishHardGame()
                let deadline = Date().addingTimeInterval(2)
                while audio?.isPlaying != true && Date() < deadline {
                    RunLoop.current.run(until: Date().addingTimeInterval(0.01))
                }
                let expectedScore = scoreVoice + "sc42.aif"
                try require(audio?.isPlaying == true && audio?.url?.lastPathComponent == expectedScore,
                            "\(topic) \(mode) expected \(expectedScore), got \(audio?.url?.lastPathComponent ?? "no audio")")
                stopCourseAudio()
            }
        }
        print("Game voice checks passed: \(checked) real repeat/speaker actions and 18 score announcements select the expected original recording without changing answers or scores.")
    }
}
