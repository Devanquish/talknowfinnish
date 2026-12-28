import Foundation
import AVFoundation

// A recording replaces its predecessor only after successful validation.
final class RecordingTransaction {
    let destination:URL
    let temporary:URL
    init(destination:URL) throws {
        self.destination = destination
        try FileManager.default.createDirectory(at:destination.deletingLastPathComponent(),withIntermediateDirectories:true)
        temporary = destination.deletingLastPathComponent().appendingPathComponent(".Recording-" + UUID().uuidString + ".wav")
    }
    deinit { discard() }
    func discard() { try? FileManager.default.removeItem(at:temporary) }
    func commit() throws {
        let audio = try AVAudioPlayer(contentsOf:temporary)
        guard audio.duration > 0 else { throw NSError(domain:"Recording",code:1) }
        if FileManager.default.fileExists(atPath:destination.path) {
            _ = try FileManager.default.replaceItemAt(destination,withItemAt:temporary)
        } else { try FileManager.default.moveItem(at:temporary,to:destination) }
    }
    static func runChecks(in folder:URL) throws {
        let destination = folder.appendingPathComponent("voice.wav")
        func writeFixture(_ url:URL,_ seconds:Double) throws {
            let format = AVAudioFormat(standardFormatWithSampleRate:44100,channels:1)!
            let count = AVAudioFrameCount(seconds*44100)
            let buffer = AVAudioPCMBuffer(pcmFormat:format,frameCapacity:count)!
            buffer.frameLength = count
            buffer.floatChannelData![0].initialize(repeating:0,count:Int(count))
            let writer = try AVAudioFile(forWriting:url,settings:format.settings)
            try writer.write(from:buffer)
        }
        let first = try RecordingTransaction(destination:destination)
        try writeFixture(first.temporary,0.1); try first.commit()
        let before = try Data(contentsOf:destination)
        let cancelled = try RecordingTransaction(destination:destination)
        try writeFixture(cancelled.temporary,0.2); cancelled.discard()
        guard try Data(contentsOf:destination) == before else { throw NSError(domain:"RecordingCheck",code:1) }
        let invalid = try RecordingTransaction(destination:destination)
        try Data([1,2,3]).write(to:invalid.temporary)
        do { try invalid.commit(); throw NSError(domain:"RecordingCheck",code:2) }
        catch where (error as NSError).domain != "RecordingCheck" { invalid.discard() }
        guard try Data(contentsOf:destination) == before else { throw NSError(domain:"RecordingCheck",code:3) }
        let replacement = try RecordingTransaction(destination:destination)
        try writeFixture(replacement.temporary,0.2); try replacement.commit()
        guard try AVAudioPlayer(contentsOf:destination).duration > 0.19,
              !(try FileManager.default.contentsOfDirectory(atPath:folder.path)).contains(where: { $0.hasPrefix(".Recording-") }) else {
            throw NSError(domain:"RecordingCheck",code:4)
        }
        print("Recording checks passed: valid WAV replacement; cancelled and invalid recordings preserve prior audio. Microphone not used.")
    }
}

extension CourseView {
    func checkRecordingIsolation() throws {
        guard diagnosticLaunch else { throw NSError(domain:"RecordingIsolation",code:1) }
        let now = Date()
        learnerProfiles = ["First","Second"].map {
            LearnerProfile(id:UUID().uuidString,name:$0,createdAt:now,lastUsed:now,sessions:0,bestScores:[:])
        }
        let fixture = resources.appendingPathComponent("audio/bading.wav")
        let bytes = try Data(contentsOf:fixture)
        let replacement = try Data(contentsOf:resources.appendingPathComponent("audio/bing.wav"))
        guard replacement != bytes else { throw NSError(domain:"RecordingFixtures",code:1) }
        var saved = Set<URL>()
        for index in [0,1,0] {
            selectLearner(index)
            for topic in sections where topic != "Quiz" {
                section = topic
                show("TForm_\(topic)Practice")
                if topic == "Food" { selectFood(1,play:false) } else { selectPractice(0,play:false) }
                guard let id = practiceSelectedID, let practice = practiceRecordingURL(),
                      let button = root.find("DIBButton_Play"),
                      button.enabled == saved.contains(practice) else {
                    throw NSError(domain:"PracticeIsolation-"+topic,code:index)
                }
                // Keep a strong reference so deinit cannot hide missed cleanup.
                let pendingPractice = try RecordingTransaction(destination:practice)
                try replacement.write(to:pendingPractice.temporary)
                practiceRecordingTransaction = pendingPractice
                let capture = practiceCaptureGeneration
                show("TForm_Speak")
                guard practiceRecordingTransaction == nil, practiceCaptureGeneration != capture,
                      !FileManager.default.fileExists(atPath:pendingPractice.temporary.path) else {
                    throw NSError(domain:"PracticeInterrupted-"+topic,code:index)
                }
                speakItems = [id]; speakIndex = 0
                guard let speak = speakRecordingURL(), speak != practice else {
                    throw NSError(domain:"SpeakIsolation-"+topic,code:index)
                }
                for file in [practice,speak] {
                    guard file.deletingLastPathComponent().lastPathComponent == currentProfileID,
                          FileManager.default.fileExists(atPath:file.path) == saved.contains(file) else {
                        throw NSError(domain:"RecordingPath-"+topic,code:index)
                    }
                    if index == 0 && !saved.contains(file) {
                        let transaction = try RecordingTransaction(destination:file)
                        try bytes.write(to:transaction.temporary)
                        try transaction.commit()
                        saved.insert(file)
                    }
                    if index == 0, try Data(contentsOf:file) != bytes {
                        throw NSError(domain:"RecordingBytes-"+topic,code:index)
                    }
                }
                let pendingSpeak = try RecordingTransaction(destination:speak)
                try replacement.write(to:pendingSpeak.temporary)
                speakRecordingTransaction = pendingSpeak
                speakBusy = true
                speakRecordingPass = true
                let generation = speakGeneration
                show("TForm_Menu")
                guard speakRecordingTransaction == nil, speakGeneration != generation,
                      !speakBusy, !speakRecordingPass,
                      !FileManager.default.fileExists(atPath:pendingSpeak.temporary.path),
                      FileManager.default.fileExists(atPath:speak.path) == saved.contains(speak) else {
                    throw NSError(domain:"SpeakInterrupted-"+topic,code:index)
                }
                if index == 0, try Data(contentsOf:speak) != bytes {
                    throw NSError(domain:"SpeakInterruptedBytes-"+topic,code:index)
                }
            }
            learnerProfiles.removeAll()
            currentProfileID = nil
            loadLearnerProfiles()
        }
        guard saved.count == 18 else { throw NSError(domain:"RecordingCount",code:saved.count) }
        // Both profiles now have a different recording for the same card.
        // Confirm the players actually open the selected learner's bytes.
        for index in [1,0,1] {
            selectLearner(index)
            let owner = learnerProfiles[index].id
            let expected = index == 0 ? bytes : replacement
            for topic in sections.dropLast() {
                section = topic
                show("TForm_\(topic)Practice")
                func chooseFirst() {
                    if topic == "Food" { selectFood(1,play:false) } else { selectPractice(0,play:false) }
                }
                chooseFirst()
                guard let id = practiceSelectedID, let practice = practiceRecordingURL() else {
                    throw NSError(domain:"PracticeCard."+topic,code:index)
                }
                let speak = diagnosticDirectory.appendingPathComponent("Recordings/\(owner)/\(topic)-\(id).wav")
                for path in [practice,speak] where !saved.contains(path) {
                    let transaction = try RecordingTransaction(destination:path)
                    try expected.write(to:transaction.temporary)
                    try transaction.commit()
                    saved.insert(path)
                }
                // Reopen after fixture creation to load saved controls.
                show("TForm_\(topic)Practice")
                chooseFirst()
                activate(root.find("DIBButton_Play")!)
                guard let player = practicePlayer, player.isPlaying, player.volume == 0,
                      let url = player.url, url.path == practice.path, try Data(contentsOf:url) == expected else {
                    throw NSError(domain:"PracticePlayback."+topic,code:index)
                }
                show("TForm_Speak")
                guard !player.isPlaying else { throw NSError(domain:"PracticeStop."+topic,code:index) }
                speakItems = [id]; speakIndex = 0; speakHasRecordingPass = true
                updateSpeakAnimation()
                activate(root.find("DIBBS_Play")!)
                guard let source = speakPlayer, source.isPlaying, source.volume == 0 else {
                    throw NSError(domain:"SourcePlayback."+topic,code:index)
                }
                source.stop()
                audioPlayerDidFinishPlaying(source,successfully:true)
                guard let comparison = speakPlayer, comparison.isPlaying, comparison.volume == 0,
                      let file = comparison.url, file.path == speak.path, try Data(contentsOf:file) == expected else {
                    throw NSError(domain:"SpeakPlayback."+topic,code:index)
                }
                show("TForm_Menu")
                guard !comparison.isPlaying else { throw NSError(domain:"SpeakStop."+topic,code:index) }
            }
            learnerProfiles.removeAll()
            currentProfileID = nil
            loadLearnerProfiles()
            guard currentProfileID == owner else { throw NSError(domain:"PlaybackOwner",code:index) }
        }
        guard saved.count == 36 else { throw NSError(domain:"RecordingCount",code:saved.count) }
        print("Verified 54 muted learner playbacks with distinct WAV fixtures and profile reloads.")
        print("Recording isolation and interrupted navigation passed across two learners, nine topics and both recording modes.")
    }
}
