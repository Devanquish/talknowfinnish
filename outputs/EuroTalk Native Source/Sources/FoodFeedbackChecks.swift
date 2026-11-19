import AppKit

extension CourseView {
    func runFoodFeedbackChecks() throws {
        func require(_ ok: Bool, _ message: String) throws {
            if !ok { throw NSError(domain:"FoodFeedbackCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        defer { stopCourseAudio(); gameGeneration += 1; gameTesting = false }
        func fixture() {
            gameTesting = true; show("TForm_FoodEasy")
            gameGeneration += 1; gameScore = 3; gameTesting = false
        }
        func endRecording() throws {
            guard let player = audio else { throw NSError(domain:"FoodFeedbackCheck",code:2) }
            player.stop(); audioPlayerDidFinishPlaying(player,successfully:true)
            let deadline = Date().addingTimeInterval(8)
            while audio === player && audioCompletion != nil && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            try require(audio !== player || audioCompletion == nil,"Audio/movie completion reaches next state")
        }
        fixture()
        answerEasyGame(gameChoices.firstIndex(where:{$0 != gameAnswer})!)
        try require(root.find("DIBI_Cross")?.visible == true && gameScore == 3,"Wrong-word phase keeps cross and old score")
        try endRecording()
        try require(root.find("DIBI_Cross")?.visible == false && gameScore == 1 && audio?.url?.lastPathComponent.contains("no") == true,"No phase starts with hidden cross and deducted score")
        try endRecording()
        try require(gameBusy,"No retains its post-audio pause")
        fixture()
        answerEasyGame(gameChoices.firstIndex(of:gameAnswer)!)
        try endRecording()
        try require(root.find("DIBI_Tick")?.visible == true,"Tick remains during Right ExtraTime")
        RunLoop.current.run(until:Date().addingTimeInterval(0.2))
        try require(root.find("DIBI_Tick")?.visible == true,"Tick must not disappear before the half-second delay")
        RunLoop.current.run(until:Date().addingTimeInterval(0.4))
        try require(root.find("DIBI_Tick")?.visible == false && gameScore == 3,"Tick disappears before doors/fly/score sequence")
        stopCourseAudio(); gameGeneration += 1
        gameTesting = false; show("TForm_FoodEasy")
        try require(gameBusy && easyCollected.isEmpty,"Initial half-second delay precedes first question")
        RunLoop.current.run(until:Date().addingTimeInterval(0.6))
        try require(easyCollected.count == 1,"First question starts after initial delay")
        print("Food feedback checks passed: wrong-word/no score boundary, cross/tick visibility, Right ExtraTime and initial pause. Audio completion boundaries were invoked explicitly.")
    }
}
