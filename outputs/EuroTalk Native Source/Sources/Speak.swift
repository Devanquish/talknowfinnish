import AppKit
import AVFoundation

// Native replacement for TForm_Speak 004f9fb4–004fac0c: select a strip of
// four, eight or ten CD words, hear one, record yourself, then compare both.
extension CourseView {
    func startSpeak() {
        speakItems = []; speakIndex = 0; speakVoice = "m"; speakBusy = false
        speakRecorder = nil; speakPlayer = nil; speakGeneration += 1
        for name in ["DIBBS_Listen","DIBBS_Record","DIBBS_Play","DIBI_RedLight","DIBIS_Reels","DIBI_Mike"] {
            root.find(name)?.properties["Visible"] = false
        }
        for name in ["EtCM_MaleSpeaker","EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        needsDisplay = true
    }

    func stopSpeakSession() {
        speakGeneration += 1
        speakRecorder?.stop(); speakRecorder = nil
        speakPlayer?.stop(); speakPlayer = nil
        speakBusy = false
    }

    func handleSpeakEvent(_ event: String, tag: Int) -> Bool {
        if event == "EtCM_MaleSpeakerClick" { speakVoice = "m"; return true }
        if event == "EtCM_FemaleSpeakerClick" { speakVoice = "f"; return true }
        if event == "DIBButton_QuitClick" {
            // The original stop handler writes the type-1 matrix cell only
            // when the Speak state has actually been entered, not when the
            // form is merely opened.
            if !speakItems.isEmpty { recordSpeakProgress() }
            show("TForm_\(section)Menu"); return true
        }
        guard event == "ButtonClick" else { return false }
        if (1...3).contains(tag) {
            selectSpeakStrip([4,8,10][tag-1]); return true
        }
        guard !speakBusy, speakItems.indices.contains(speakIndex) else { return true }
        switch tag {
        case 4: listenSpeakWord()
        case 5: recordSpeakWord()
        case 6: playSpeakComparison()
        default: break
        }
        return true
    }

    func selectSpeakStrip(_ count: Int) {
        stopSpeakSession()
        guard let order = speakCatalog[section]?["order"] as? [Int], order.count >= count else {
            notice("Для этого раздела отсутствуют карточки упражнения."); return
        }
        speakItems = Array(order.shuffled().prefix(count))
        speakIndex = 0
        for name in ["DIBBS_Listen","DIBBS_Record","DIBBS_Play"] { root.find(name)?.properties["Visible"] = true }
        root.find("DIBI_Mike")?.properties["Visible"] = false
        root.find("DIBI_RedLight")?.properties["Visible"] = false
        speakAnimationStart = ProcessInfo.processInfo.systemUptime
        needsDisplay = true
    }

    func recordSpeakProgress() {
        guard let profileIndex = learnerProfiles.firstIndex(where: { $0.id == currentProfileID }) else { return }
        let key = "TForm_Speak-\(section)"
        if learnerProfiles[profileIndex].bestScores[key] == nil {
            learnerProfiles[profileIndex].bestScores[key] = 0
            saveLearnerProfiles()
        }
    }

    func speakSourceURL() -> URL? {
        guard speakItems.indices.contains(speakIndex),
              let prefix = speakCatalog[section]?["prefix"] as? String else { return nil }
        return resources.appendingPathComponent("audio/\(speakVoice)\(prefix)\(speakItems[speakIndex]).aif")
    }

    func speakRecordingURL() -> URL? {
        guard speakItems.indices.contains(speakIndex) else { return nil }
        let person = currentProfileID ?? "guest"
        return learnerStoreURL.deletingLastPathComponent()
            .appendingPathComponent("Recordings/\(person)",isDirectory:true)
            .appendingPathComponent("\(section)-\(speakItems[speakIndex]).wav")
    }

    func playSpeakFile(_ url: URL, actor: String?, then: @escaping () -> Void) {
        do {
            let player = try AVAudioPlayer(contentsOf:url)
            speakPlayer = player
            player.volume = courseVolume
            if let actor = actor { actors[actor]?.set("Speak",duration:player.duration) }
            guard player.play() else { speakBusy = false; notice("Не удалось воспроизвести запись."); return }
            let generation = speakGeneration
            DispatchQueue.main.asyncAfter(deadline:.now()+player.duration+0.15) { [weak self] in
                guard let self = self, self.screen == "TForm_Speak", self.speakGeneration == generation else { return }
                if let actor = actor { self.actors[actor]?.set("Idle") }
                self.speakPlayer = nil
                then()
            }
        } catch { speakBusy = false; notice("Не удалось открыть запись: \(error.localizedDescription)") }
    }

    func listenSpeakWord() {
        guard let source = speakSourceURL() else { return }
        speakBusy = true; speakGeneration += 1
        playSpeakFile(source,actor:speakVoice) {
            // TForm_Speak's Listen state has no NextName: ettEndPlay returns
            // directly to WaitButton.  Only Record and the two-stage Play
            // comparison continue through the explicit Next state.
            self.speakBusy = false
            self.needsDisplay = true
        }
    }

    func recordSpeakWord() {
        guard let source = speakSourceURL(), let output = speakRecordingURL() else { return }
        speakBusy = true; speakGeneration += 1
        let generation = speakGeneration
        AVCaptureDevice.requestAccess(for:.audio) { [weak self] granted in
            DispatchQueue.main.async {
                guard let self = self, self.screen == "TForm_Speak", self.speakGeneration == generation else { return }
                guard granted else { self.speakBusy = false; self.notice("Разрешите доступ к микрофону в настройках macOS."); return }
                do {
                    try FileManager.default.createDirectory(at:output.deletingLastPathComponent(),withIntermediateDirectories:true)
                    let originalDuration = (try? AVAudioPlayer(contentsOf:source).duration) ?? 2
                    let settings: [String:Any] = [
                        AVFormatIDKey:Int(kAudioFormatLinearPCM),
                        AVSampleRateKey:44100,
                        AVNumberOfChannelsKey:1,
                        AVLinearPCMBitDepthKey:16,
                        AVLinearPCMIsFloatKey:false
                    ]
                    let recorder = try AVAudioRecorder(url:output,settings:settings)
                    self.speakRecorder = recorder; recorder.delegate = self
                    recorder.prepareToRecord()
                    self.root.find("DIBI_Mike")?.properties["Visible"] = true
                    self.root.find("DIBI_RedLight")?.properties["Visible"] = true
                    self.root.find("DIBIS_Reels")?.properties["Visible"] = true
                    self.speakAnimationStart = ProcessInfo.processInfo.systemUptime
                    guard recorder.record(forDuration:originalDuration*1.5+1) else { throw NSError(domain:"EuroTalk",code:2) }
                } catch {
                    self.speakBusy = false
                    self.root.find("DIBI_RedLight")?.properties["Visible"] = false
                    self.notice("Не удалось начать запись: \(error.localizedDescription)")
                }
            }
        }
    }

    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if recorder === practiceRecorder, screen.hasSuffix("Practice") {
            practiceRecordingFinished(recorder,success:flag); return
        }
        guard recorder === speakRecorder, screen == "TForm_Speak" else { return }
        speakRecorder = nil
        root.find("DIBI_Mike")?.properties["Visible"] = false
        root.find("DIBI_RedLight")?.properties["Visible"] = false
        root.find("DIBIS_Reels")?.properties["Visible"] = false
        speakBusy = false; needsDisplay = true
        if flag { playSpeakComparison() }
        else { notice("Запись не завершилась.") }
    }

    func playSpeakComparison() {
        guard let source = speakSourceURL() else { return }
        speakBusy = true; speakGeneration += 1
        root.find("DIBIS_Reels")?.properties["Visible"] = true
        speakAnimationStart = ProcessInfo.processInfo.systemUptime
        playSpeakFile(source,actor:speakVoice) {
            if let recording = self.speakRecordingURL(), FileManager.default.fileExists(atPath:recording.path) {
                self.playSpeakFile(recording,actor:nil) {
                    self.root.find("DIBIS_Reels")?.properties["Visible"] = false
                    self.speakBusy = false
                    self.advanceSpeakCard()
                }
            } else {
                self.root.find("DIBIS_Reels")?.properties["Visible"] = false
                self.speakBusy = false
                self.advanceSpeakCard()
            }
        }
    }

    func advanceSpeakCard() {
        guard !speakItems.isEmpty else { return }
        speakIndex += 1
        if speakIndex >= speakItems.count {
            speakItems = []; speakIndex = 0
            for name in ["DIBBS_Listen","DIBBS_Record","DIBBS_Play"] { root.find(name)?.properties["Visible"] = false }
        }
        needsDisplay = true
    }

    func updateSpeakAnimation() {
        if root.find("DIBIS_Reels")?.visible == true {
            let frame = Int((ProcessInfo.processInfo.systemUptime-speakAnimationStart)*8) % 3
            root.find("DIBIS_Reels")?.properties["ImageIndex"] = frame
        }
        if speakRecorder != nil {
            root.find("DIBI_RedLight")?.properties["Visible"] = Int((ProcessInfo.processInfo.systemUptime-speakAnimationStart)*4) % 2 == 0
        }
    }

    func renderSpeakStrip() {
        guard speakItems.indices.contains(speakIndex),
              let catalog = speakCatalog[section]?["items"] as? [String:[String:Any]] else { return }
        NSGraphicsContext.saveGraphicsState()
        NSRect(x:372,y:257,width:278,height:130).clip()
        for displacement in -1...1 {
            let index = speakIndex+displacement
            guard speakItems.indices.contains(index),
                  let filename = catalog[String(speakItems[index])]?["file"] as? String else { continue }
            let picture = images[filename] ?? NSImage(contentsOf:resources.appendingPathComponent("assets/"+filename))
            images[filename] = picture
            picture?.draw(in:NSRect(x:448+displacement*125,y:259,width:125,height:125),from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
        }
        NSGraphicsContext.restoreGraphicsState()
    }
}
