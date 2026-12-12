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
        speakRecorder?.delegate = nil
        speakRecorder?.stop(); speakRecorder = nil
        speakRecordingTransaction?.discard(); speakRecordingTransaction = nil
        speakPlayer?.stop(); speakPlayer = nil
        speakBusy = false; speakRecordingPass = false
        actors["m"]?.set("Idle"); actors["f"]?.set("Idle")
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
        case 4: speakIndex = 0; listenSpeakWord()
        case 5:
            speakIndex = 0; speakRecordingPass = true; speakHasRecordingPass = false
            root.find("DIBBS_Play")?.properties["Visible"] = false
            recordSpeakWord()
        case 6:
            if speakHasRecordingPass { speakIndex = 0; playSpeakComparison() }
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
        speakHasRecordingPass = false
        for name in ["DIBBS_Listen","DIBBS_Record","DIBBS_Play"] { root.find(name)?.properties["Visible"] = true }
        root.find("DIBBS_Play")?.properties["Visible"] = false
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
            guard player.play() else { speakBusy = false; notice("Не удалось воспроизвести запись."); return }
            if let actor = actor { actors[actor]?.set("Speak",duration:player.duration,player:player) }
            let generation = speakGeneration
            DispatchQueue.main.asyncAfter(deadline:.now()+player.duration+0.15) { [weak self] in
                guard let self = self, self.screen == "TForm_Speak", self.speakGeneration == generation else { return }
                if let actor = actor { self.actors[actor]?.set("Idle") }
                self.speakPlayer = nil
                then()
            }
        } catch {
            speakBusy = false
            root.find("DIBIS_Reels")?.properties["Visible"] = false
            notice("Не удалось открыть запись: \(error.localizedDescription)")
        }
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
                guard granted else { self.speakBusy = false; self.speakRecordingPass = false; self.notice("Разрешите доступ к микрофону в настройках macOS."); return }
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
                    let transaction = try RecordingTransaction(destination:output)
                    self.speakRecordingTransaction = transaction
                    let recorder = try AVAudioRecorder(url:transaction.temporary,settings:settings)
                    self.speakRecorder = recorder; recorder.delegate = self
                    recorder.prepareToRecord()
                    self.root.find("DIBI_Mike")?.properties["Visible"] = true
                    self.root.find("DIBI_RedLight")?.properties["Visible"] = true
                    self.root.find("DIBIS_Reels")?.properties["Visible"] = true
                    self.speakAnimationStart = ProcessInfo.processInfo.systemUptime
                    guard recorder.record(forDuration:originalDuration*1.5+1) else { throw NSError(domain:"EuroTalk",code:2) }
                } catch {
                    self.speakBusy = false
                    self.speakRecordingPass = false
                    self.speakRecorder?.delegate = nil; self.speakRecorder = nil
                    self.speakRecordingTransaction?.discard(); self.speakRecordingTransaction=nil
                    self.root.find("DIBI_Mike")?.properties["Visible"] = false
                    self.root.find("DIBIS_Reels")?.properties["Visible"] = false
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
        var saved = flag
        if flag {
            do { try speakRecordingTransaction?.commit() }
            catch { saved = false }
        }
        speakRecordingTransaction?.discard(); speakRecordingTransaction=nil
        if saved && speakRecordingPass {
            speakIndex += 1
            if speakIndex < speakItems.count { recordSpeakWord() }
            else {
                speakIndex = 0; speakRecordingPass = false; speakHasRecordingPass = true
                root.find("DIBBS_Play")?.properties["Visible"] = true
            }
        } else { speakRecordingPass = false; notice("Запись не завершилась.") }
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
                    if self.speakIndex != 0 { self.playSpeakComparison() }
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
            speakIndex = 0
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

    func runSpeakChecks(to folder:URL) throws {
        func require(_ condition:Bool,_ message:String) throws {
            if !condition { throw NSError(domain:"SpeakCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        for name in ["Words","Food","Colours","Phrases","Body","Numbers","Time","Shopping","Countries"] {
            section = name; show("TForm_Speak")
            for count in [4,8,10] {
                selectSpeakStrip(count)
                try require(speakItems.count == count && !speakHasRecordingPass,"Fresh strip")
                try require(root.find("DIBBS_Play")?.visible == false,"Comparison hidden until recording pass")
                let retained = speakItems
                speakIndex = count-1; advanceSpeakCard()
                try require(speakIndex == 0 && speakItems == retained,"Completed strip remains available")
            }
        }
        section = "Words"; show("TForm_Speak"); selectSpeakStrip(4)
        // Prerecorded fixtures exercise the complete comparison pass without
        // requesting microphone access or touching the real learner's files.
        for index in speakItems.indices {
            speakIndex = index
            guard let source = speakSourceURL(), let output = speakRecordingURL() else { throw NSError(domain:"SpeakCheck",code:2) }
            try FileManager.default.createDirectory(at:output.deletingLastPathComponent(),withIntermediateDirectories:true)
            try FileManager.default.copyItem(at:source,to:output)
        }
        speakIndex = 0; speakHasRecordingPass = true
        let retained = speakItems
        playSpeakComparison()
        let deadline = Date().addingTimeInterval(45)
        while speakBusy && Date() < deadline { RunLoop.current.run(until:Date().addingTimeInterval(0.02)) }
        try require(!speakBusy && speakIndex == 0 && speakItems == retained,"Full comparison pass finishes and retains strip")
        actors["m"]?.set("Speak",duration:1)
        stopSpeakSession()
        try require(actors["m"]?.mode == "Idle" && speakRecorder == nil && speakPlayer == nil,"Stop resets actor and audio")
        try exportSnapshot(to:folder.appendingPathComponent("speak-retained-strip.png").path)
        print("Speak checks passed: 27 strip selections, retained cards, full 4-card comparison pass and stop cleanup. Microphone not used.")
    }
}
