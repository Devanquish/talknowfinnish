import AppKit
import AVFoundation

extension CourseView {
    func runMicrophoneChecks() throws {
        func require(_ value: Bool, _ message: String) throws {
            if !value { throw NSError(domain:"MicrophoneCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        func wait(_ seconds: TimeInterval, until done: () -> Bool) -> Bool {
            let deadline = Date(timeIntervalSinceNow:seconds)
            while !done() && Date() < deadline { RunLoop.current.run(until:Date(timeIntervalSinceNow:0.02)) }
            return done()
        }
        try require(diagnosticLaunch,"Live checks require isolated diagnostic storage")
        try require(AVCaptureDevice.authorizationStatus(for:.audio) == .authorized,
                    "Microphone permission must already be granted; this check never requests new access")
        defer {
            stopPracticeSession(); stopSpeakSession(); stopCourseAudio()
            // This UUID directory belongs solely to this diagnostic process.
            // Do not retain incidental microphone audio after verification.
            try? FileManager.default.removeItem(at:diagnosticDirectory)
        }
        section = "Food"; show("TForm_FoodPractice")
        selectedFood = 1
        stopCourseAudio()
        togglePracticeRecording()
        try require(wait(5) { self.practiceRecorder?.isRecording == true },"Practice microphone did not start")
        RunLoop.current.run(until:Date(timeIntervalSinceNow:1))
        practiceRecorder?.stop()
        try require(wait(5) { self.practiceRecorder == nil },"Practice microphone did not finish")
        guard let practiceURL = practiceRecordingURL() else { throw NSError(domain:"MicrophoneCheck",code:2) }
        let practiceAudio = try AVAudioPlayer(contentsOf:practiceURL)
        try require(practiceAudio.duration > 0.2,"Practice capture must produce decodable audio")
        show("TForm_Speak")
        selectSpeakStrip(4)
        stopCourseAudio()
        recordSpeakWord()
        try require(wait(5) { self.speakRecorder?.isRecording == true },"Speak microphone did not start")
        RunLoop.current.run(until:Date(timeIntervalSinceNow:1))
        speakRecorder?.stop()
        try require(wait(5) { self.speakRecorder == nil },"Speak microphone did not finish")
        guard let speakURL = speakRecordingURL() else { throw NSError(domain:"MicrophoneCheck",code:3) }
        let speakAudio = try AVAudioPlayer(contentsOf:speakURL)
        try require(speakAudio.duration > 0.2,"Speak capture must produce decodable audio")
        print("Live microphone captures passed: Practice \(practiceAudio.duration)s; Speak \(speakAudio.duration)s. Files are isolated diagnostics, not learner recordings. Speech quality and audible comparison were not assessed.")
    }
}
