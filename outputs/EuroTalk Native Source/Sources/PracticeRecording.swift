import AppKit
import AVFoundation

extension CourseView {
    var practiceSelectedID: Int? {
        if section == "Food" { return selectedFood > 0 ? selectedFood : nil }
        return practiceOrder.indices.contains(practiceIndex) ? practiceOrder[practiceIndex] : nil
    }

    func practiceRecordingURL() -> URL? {
        guard let id = practiceSelectedID else { return nil }
        let learner = currentProfileID ?? "guest"
        return learnerStoreURL.deletingLastPathComponent()
            .appendingPathComponent("Recordings/\(learner)",isDirectory:true)
            .appendingPathComponent("Practice-\(section)-\(id).wav")
    }

    func stopPracticeSession() {
        stopPracticeAudio()
        stopPracticeCapture()
    }

    func stopPracticeCapture() {
        practiceCaptureGeneration += 1
        practiceRecorder?.delegate = nil
        practiceRecorder?.stop(); practiceRecorder = nil
        practiceRecordingTransaction?.discard(); practiceRecordingTransaction = nil
        practicePlayer?.stop(); practicePlayer = nil
        for name in ["DIBI_Record","DIBI_Bar","DIBI_Playback"] {
            root?.find(name)?.properties["Visible"] = false
        }
        needsDisplay = true
    }

    func togglePracticeRecording() {
        guard practiceSelectedID != nil else { return }
        if let recorder = practiceRecorder {
            recorder.stop()
            return
        }
        guard let destination = practiceRecordingURL() else { return }
        stopPracticeAudio()
        stopPracticeCapture()
        let generation = practiceCaptureGeneration
        AVCaptureDevice.requestAccess(for:.audio) { [weak self] granted in
            DispatchQueue.main.async {
                guard let self = self, self.screen.hasSuffix("Practice"),
                      self.practiceCaptureGeneration == generation else { return }
                guard granted else {
                    self.notice("Разрешите доступ к микрофону в настройках macOS."); return
                }
                do {
                    try FileManager.default.createDirectory(at:destination.deletingLastPathComponent(),withIntermediateDirectories:true)
                    let settings:[String:Any] = [
                        AVFormatIDKey:Int(kAudioFormatLinearPCM),
                        AVSampleRateKey:44100,
                        AVNumberOfChannelsKey:1,
                        AVLinearPCMBitDepthKey:16,
                        AVLinearPCMIsFloatKey:false]
                    let transaction = try RecordingTransaction(destination:destination)
                    self.practiceRecordingTransaction = transaction
                    let recorder=try AVAudioRecorder(url:transaction.temporary,settings:settings)
                    self.practiceRecorder=recorder
                    recorder.delegate=self
                    recorder.prepareToRecord()
                    self.practiceRecordStarted=ProcessInfo.processInfo.systemUptime
                    self.root.find("DIBI_Record")?.properties["Visible"] = true
                    self.root.find("DIBI_Bar")?.properties["Visible"] = true
                    self.root.find("DIBI_Bar")?.properties["Width"] = 1
                    self.root.find("DIBI_Playback")?.properties["Visible"] = false
                    // The recovered Practice handler starts a 0x1d4c ms capture.
                    guard recorder.record(forDuration:7.5) else {
                        throw NSError(domain:"EuroTalk",code:3)
                    }
                    self.needsDisplay=true
                } catch {
                    self.practiceRecorder?.delegate = nil
                    self.practiceRecorder?.stop(); self.practiceRecorder=nil
                    self.practiceRecordingTransaction?.discard(); self.practiceRecordingTransaction=nil
                    self.root.find("DIBI_Record")?.properties["Visible"] = false
                    self.root.find("DIBI_Bar")?.properties["Visible"] = false
                    self.notice("Не удалось начать запись: \(error.localizedDescription)")
                }
            }
        }
    }

    func practiceRecordingFinished(_ recorder:AVAudioRecorder,success:Bool) {
        guard recorder === practiceRecorder else { return }
        practiceRecorder=nil
        root.find("DIBI_Record")?.properties["Visible"] = false
        root.find("DIBI_Bar")?.properties["Visible"] = false
        var saved = success
        if success {
            do { try practiceRecordingTransaction?.commit() }
            catch { saved = false }
        }
        let previous = practiceRecordingTransaction?.destination
        practiceRecordingTransaction?.discard(); practiceRecordingTransaction=nil
        root.find("DIBButton_Play")?.properties["Enabled"] = previous.map { FileManager.default.fileExists(atPath:$0.path) } ?? false
        needsDisplay=true
        if !saved { notice("Запись не завершилась. Предыдущая запись сохранена.") }
    }

    func playPracticeRecording() {
        guard practiceRecorder == nil,
              let url=practiceRecordingURL(), FileManager.default.fileExists(atPath:url.path) else { return }
        stopPracticeAudio()
        practicePlayer?.stop()
        practiceCaptureGeneration += 1
        let generation=practiceCaptureGeneration
        do {
            let player=try AVAudioPlayer(contentsOf:url)
            practicePlayer=player
            player.volume=courseVolume
            root.find("DIBI_Playback")?.properties["Visible"] = true
            guard player.play() else { throw NSError(domain:"EuroTalk",code:4) }
            needsDisplay=true
            DispatchQueue.main.asyncAfter(deadline:.now()+player.duration) { [weak self] in
                guard let self=self, self.practiceCaptureGeneration==generation else { return }
                self.practicePlayer=nil
                self.root.find("DIBI_Playback")?.properties["Visible"] = false
                self.needsDisplay=true
            }
        } catch {
            practicePlayer=nil
            root.find("DIBI_Playback")?.properties["Visible"] = false
            notice("Не удалось воспроизвести запись: \(error.localizedDescription)")
        }
    }

    func updatePracticeRecordingAnimation() {
        guard practiceRecorder != nil else { return }
        let elapsed=ProcessInfo.processInfo.systemUptime-practiceRecordStarted
        root.find("DIBI_Bar")?.properties["Width"] = max(1,min(206,Int(206*elapsed/7.5)))
    }
}
