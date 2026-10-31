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
