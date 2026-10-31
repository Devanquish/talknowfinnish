import AppKit
import AVFoundation

extension CourseView {
    func runNarrationChecks() throws {
        func require(_ value:Bool,_ message:String) throws {
            if !value { throw NSError(domain:"NarrationCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        func completeRecording() throws {
            guard let player = audio else { throw NSError(domain:"NarrationCheck",code:2) }
            player.stop()
            audioPlayerDidFinishPlaying(player,successfully:true)
            RunLoop.current.run(until:Date().addingTimeInterval(0.08))
        }
        coursePreferences.removeObject(forKey:"IntroNarrationPlayed")
        coursePreferences.removeObject(forKey:"MenuIntroNarrationPlayedV2")
        show("TForm_StartNew"); playIntroNarrationIfNeeded()
        try require(audio?.url?.lastPathComponent == "7help1.mp3","Start uses welcome recording only")
        let first = audio
        playIntroNarrationIfNeeded()
        try require(audio === first,"Pending intro is not restarted by duplicate display callbacks")
        try require(!coursePreferences.bool(forKey:"IntroNarrationPlayed"),"Starting playback does not mark it completed")
        show("TForm_TypeName")
        RunLoop.current.run(until:Date().addingTimeInterval(0.03))
        try require(audio == nil && !coursePreferences.bool(forKey:"IntroNarrationPlayed"),"Interrupted welcome remains incomplete")
        show("TForm_Menu"); playIntroNarrationIfNeeded()
        try require(audio?.url?.lastPathComponent == "7help3.mp3","Menu uses original help3")
        try completeRecording()
        try require(coursePreferences.bool(forKey:"MenuIntroNarrationPlayedV2") && !coursePreferences.bool(forKey:"IntroNarrationPlayed"),"Menu completion is independent from interrupted welcome")
        show("TForm_StartNew"); playIntroNarrationIfNeeded()
        try completeRecording()
        try require(coursePreferences.bool(forKey:"IntroNarrationPlayed"),"Completed welcome is remembered")
        show("TForm_Menu"); playIntroNarrationIfNeeded()
        try require(audio == nil,"Completed menu introduction does not repeat")
        coursePreferences.removeObject(forKey:"MenuIntroNarrationPlayedV2")
        show("TForm_Menu"); playIntroNarrationIfNeeded()
        try require(audio?.url?.lastPathComponent == "7help3.mp3","Legacy welcome flag does not suppress menu explanation")
        stopCourseAudio()
        print("Narration checks passed: correct screen recordings, interruption, completion, duplicate callbacks, legacy preference and one-time menu explanation.")
    }
}
