import AppKit
import AVFoundation

// Native replacement for TForm_Speak 004f9fb4–004fac0c: select a strip of
// four, eight or ten CD words, hear one, record yourself, then compare both.
extension CourseView {
    func startSpeak() {
        speakEnteredRecord = false
        speakRemaining = []; speakItems = []; speakIndex = 0; speakVoice = "m"; speakBusy = false
        speakRecorder = nil; speakPlayer = nil; speakGeneration += 1
        for name in ["DIBBS_Listen","DIBBS_Record","DIBBS_Play","DIBI_RedLight","DIBIS_Reels","DIBI_Mike"] {
            root.find(name)?.properties["Visible"] = false
        }
        for name in ["EtCM_MaleSpeaker","EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        needsDisplay = true
    }

    func stopSpeakSession() {
        speakComparing = false
        speakGeneration += 1
        finishSpeakCapture = nil
        speakRecorder?.delegate = nil
        speakRecorder?.stop(); speakRecorder = nil
        speakRecordingTransaction?.discard(); speakRecordingTransaction = nil
        speakStripPosition = nil
        for name in ["DIBIS_Reels","DIBI_Mike","DIBI_RedLight"] { root.find(name)?.properties["Visible"] = false }
        speakCompletion = nil; speakPlayer?.delegate = nil
        speakPlayer?.stop(); speakPlayer = nil
        speakBusy = false; speakRecordingPass = false
        actors["m"]?.set("Idle"); actors["f"]?.set("Idle")
    }

    func handleSpeakEvent(_ event: String, tag: Int) -> Bool {
        if event == "EtCM_MaleSpeakerClick" { speakVoice = "m"; return true }
        if event == "EtCM_FemaleSpeakerClick" { speakVoice = "f"; return true }
        if event == "DIBButton_QuitClick" {
            // QuitClick 004fa071 tests +0x3f8, set only by RecordEntry.
            if speakEnteredRecord { recordSpeakProgress() }
            show("TForm_\(section)Menu"); return true
        }
        guard event == "ButtonClick" else { return false }
        if (1...3).contains(tag) {
            selectSpeakStrip([4,8,10][tag-1], animated:true); return true
        }
        guard !speakBusy, speakItems.indices.contains(speakIndex) else { return true }
        switch tag {
        case 4: speakIndex = 0; listenSpeakWord()
        case 5:
            speakIndex = 0; speakRecordingPass = true; speakHasRecordingPass = false
            root.find("DIBBS_Play")?.properties["Visible"] = false
            cueSpeakRecording()
        case 6:
            if speakHasRecordingPass { speakIndex = 0; playSpeakComparison() }
        default: break
        }
        return true
    }

    func selectSpeakStrip(_ count: Int, animated: Bool = false) {
        stopSpeakSession()
        let order = lessonCardIDs(speakCatalog[section]?["order"] as? [Int] ?? [])
        guard order.count >= count else {
            notice("Для этого раздела отсутствуют карточки упражнения."); return
        }
        // NewStripEntry 004fa3e4 draws without replacement until a strip no longer fits.
        if speakRemaining.count < count { speakRemaining = order.shuffled() }
        speakItems = Array(speakRemaining.suffix(count))
        speakRemaining.removeLast(count)
        speakIndex = 0
        speakHasRecordingPass = false
        for name in ["DIBBS_Listen","DIBBS_Record","DIBBS_Play"] { root.find(name)?.properties["Visible"] = false }
        let ready = {
            for name in ["DIBBS_Listen","DIBBS_Record"] { self.root.find(name)?.properties["Visible"] = true }
            self.needsDisplay = true
        }
        if animated {
            animateSpeakStrip(from:count+1, to:0, duration:Double(count)*0.05, then:ready)
        } else { ready() }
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
        // Numbers uses NU artwork but SC for the Listen pass (005465d6).
        let audioPrefix = section == "Numbers" ? "sc" : prefix
        return resources.appendingPathComponent("audio/\(speakVoice)\(audioPrefix)\(speakItems[speakIndex]).aif")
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
            player.volume = playbackVolume
            // Listen, Play1 and Play2 advance on ettEndPlay with no ExtraTime.
            let generation = speakGeneration
            player.delegate = self
            speakCompletion = { [weak self] success in
                guard let self = self, self.screen == "TForm_Speak", self.speakGeneration == generation else { return }
                if let actor = actor { self.actors[actor]?.set("Idle") }
                guard success else {
                    self.speakBusy = false
                    self.root.find("DIBIS_Reels")?.properties["Visible"] = false
                    self.root.find("DIBI_RedLight")?.properties["Visible"] = false
                    self.speakRecordingPass = false
                    self.notice("Не удалось воспроизвести запись.")
                    return
                }
                then()
            }
            guard player.play() else { audioPlayerDidFinishPlaying(player,successfully:false); return }
            if let actor = actor { actors[actor]?.set("Speak",duration:player.duration,player:player) }
        } catch {
            speakBusy = false
            root.find("DIBIS_Reels")?.properties["Visible"] = false
            speakRecordingPass = false
            root.find("DIBI_RedLight")?.properties["Visible"] = false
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

    func cueSpeakRecording() {
        speakBusy = true
        root.find("DIBI_RedLight")?.properties["Visible"] = true
        needsDisplay = true
        playSpeakFile(resources.appendingPathComponent("audio/click.wav"), actor:nil) {
            self.root.find("DIBI_RedLight")?.properties["Visible"] = false
            self.recordSpeakWord()
        }
    }

    // NextEntry 004faaa0 moves one 125px card, or rewinds the full strip.
    func moveSpeakStrip(then: @escaping () -> Void) {
        let start = speakIndex
        advanceSpeakCard()
        let target = speakIndex
        let duration = target == 0 ? Double(speakItems.count)*0.05 : 0.1
        animateSpeakStrip(from:start, to:target, duration:duration, then:then)
    }

    private func animateSpeakStrip(from start:Int, to target:Int, duration:Double, then:@escaping () -> Void) {
        let generation = speakGeneration
        let began = ProcessInfo.processInfo.systemUptime
        speakBusy = true
        speakStripPosition = Double(start)
        Timer.scheduledTimer(withTimeInterval: 1.0/60, repeats:true) { [weak self] timer in
            guard let self = self, self.speakGeneration == generation, self.screen == "TForm_Speak" else {
                timer.invalidate()
                return
            }
            let t = (ProcessInfo.processInfo.systemUptime - began)/duration
            self.needsDisplay = true
            if t >= 1 {
                timer.invalidate()
                self.speakStripPosition = nil
                self.speakBusy = false
                then()
            } else {
                self.speakStripPosition = Double(start) + Double(target-start)*t
            }
        }
    }

    // AIFF duration in whole ms (004bdddc), then RecordEntry 004fa73a.
    func speakRecordingLimit(_ source: URL) throws -> TimeInterval {
        let file = try AVAudioFile(forReading:source)
        let rate = Int64(file.fileFormat.sampleRate)
        guard rate > 0, file.length > 0 else { throw CocoaError(.fileReadCorruptFile) }
        let milliseconds = file.length * 1000 / rate
        return Double(milliseconds * 150 / 100 + 1000) / 1000
    }

    func recordSpeakWord() {
        guard let source = speakSourceURL(), let output = speakRecordingURL() else { return }
        // 004fa6c4 marks participation after ClickEntry and before capture.
        // Selecting another strip within this visit preserves that mark.
        speakEnteredRecord = true
        if diagnosticLaunch && !CommandLine.arguments.contains("--microphone-capture-test") {
            speakBusy = false
            speakRecordingPass = false
            return
        }
        speakBusy = true; speakGeneration += 1
        let generation = speakGeneration
        AVCaptureDevice.requestAccess(for:.audio) { [weak self] granted in
            DispatchQueue.main.async {
                guard let self = self, self.screen == "TForm_Speak", self.speakGeneration == generation else { return }
                guard granted else { self.speakBusy = false; self.speakRecordingPass = false; self.notice("Разрешите доступ к микрофону в настройках macOS."); return }
                do {
                    try FileManager.default.createDirectory(at:output.deletingLastPathComponent(),withIntermediateDirectories:true)
                    let limit = try self.speakRecordingLimit(source)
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
                    self.speakCaptureDuration = limit
                    guard recorder.record(forDuration:self.speakCaptureDuration) else { throw NSError(domain:"EuroTalk",code:2) }
                    self.finishSpeakCapture = { [weak recorder] in recorder?.stop() }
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
        finishSpeakCapture = nil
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
            moveSpeakStrip {
                if self.speakIndex != 0 { self.cueSpeakRecording() }
                else {
                    self.speakRecordingPass = false; self.speakHasRecordingPass = true
                    self.root.find("DIBBS_Play")?.properties["Visible"] = true
                }
            }
        } else { speakRecordingPass = false; notice("Запись не завершилась.") }
    }

    func playSpeakComparison() {
        guard let source = speakSourceURL() else { return }
        speakComparing = true
        speakBusy = true; speakGeneration += 1
        root.find("DIBIS_Reels")?.properties["Visible"] = true
        playSpeakFile(source,actor:speakVoice) {
            if let recording = self.speakRecordingURL(), FileManager.default.fileExists(atPath:recording.path) {
                self.playSpeakFile(recording,actor:nil) {
                    self.root.find("DIBIS_Reels")?.properties["Visible"] = false
                    self.speakBusy = false
                    self.moveSpeakStrip {
                        if self.speakIndex != 0 { self.playSpeakComparison() }
                    }
                }
            } else {
                self.root.find("DIBIS_Reels")?.properties["Visible"] = false
                self.speakBusy = false
                self.moveSpeakStrip {
                    if self.speakIndex != 0 { self.playSpeakComparison() }
                }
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
        // Windows WaitButton, Listen, Record and Play1 entries (004fa238–004fa8ec).
        // Apply before drawing and rebuilding hit regions, including after errors.
        if !speakBusy { speakComparing = false }
        let ready = !speakBusy && !speakItems.isEmpty
        root.find("DIBBS_Listen")?.properties["Visible"] = ready
        root.find("DIBBS_Record")?.properties["Visible"] = ready
        root.find("DIBBS_Play")?.properties["Visible"] = ready && speakHasRecordingPass
        root.find("DIBI_Mike")?.properties["Visible"] = !speakComparing
        root.find("DIBI_Tape")?.properties["Visible"] = speakComparing
        root.find("DIBIS_Reels")?.properties["Visible"] = speakComparing
        if root.find("DIBIS_Reels")?.visible == true {
            // Play1Entry resets the reels. Only Play2Entry runs frames 0...2
            // over 300 ms, ending on Play2Exit. Follow the actual replay clock.
            let elapsed = speakPlayer.flatMap { $0.url == speakRecordingURL() ? $0.currentTime : nil } ?? 0
            let frame = Int(max(0,elapsed)*10) % 3
            root.find("DIBIS_Reels")?.properties["ImageIndex"] = frame
        }
        // ClickEntry lights the lamp. RecordExit clears it, with no blink timer.
        if finishSpeakCapture != nil {
            root.find("DIBI_RedLight")?.properties["Visible"] = true
        }
    }

    // EtRecordWav.ProgressShape points to Shape_RecBar in TFORM_SPEAK.
    func speakProgressRect(elapsed:TimeInterval, duration:TimeInterval) -> NSRect? {
        guard duration > 0, elapsed > 0, let bar = root.find("Shape_RecBar") else { return nil }
        return NSRect(x:bar.number("Left"), y:bar.number("Top"),
                      width:(bar.number("Width") * min(1,elapsed/duration)).rounded(),
                      height:bar.number("Height"))
    }

    func renderSpeakStrip() {
        if let recorder = speakRecorder, recorder.isRecording,
           let progress = speakProgressRect(elapsed:recorder.currentTime, duration:speakCaptureDuration) {
            NSGraphicsContext.saveGraphicsState()
            NSColor.red.setFill()
            progress.fill()
            NSGraphicsContext.restoreGraphicsState()
        }
        guard speakItems.indices.contains(speakIndex),
              let catalog = speakCatalog[section]?["items"] as? [String:[String:Any]] else { return }
        NSGraphicsContext.saveGraphicsState()
        NSRect(x:372,y:257,width:278,height:130).clip()
        let position = speakStripPosition ?? Double(speakIndex)
        for index in (Int(position)-1)...(Int(position)+2) {
            let displacement = Double(index) - position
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
        let originalLanguage = selectedSourceLanguage
        defer { selectedSourceLanguage = originalLanguage; sourceLanguageFiles.removeAll() }
        for language in [7,92,2] {
            selectedSourceLanguage = language
            sourceLanguageFiles.removeAll()
            section = "Words"
            let expected = Array(1...44).filter { language != 92 || !(16...17).contains($0) }
            show("TForm_WordsPractice")
            let sheets = safePrintCatalog()
            let rows = sheets["Words"]?["items"] as? [[String:Any]] ?? []
            let labels = rows.compactMap { ($0["source"] as? [String:Any])?["source"] as? String }
            try require(labels == expected.map { "sources/7source/fw/fw\($0).png" },"Printed Words follow original source filter")
            try require((sheets["Phrases"]?["items"] as? [Any])?.count == 30,"Full Phrases print sheet")
            try require(practiceOrder == expected,"Words practice IDs for source \(language)")
            selectPractice(15,play:false)
            playPractice(["m"])
            try require(audio?.url?.lastPathComponent == "mfw\(expected[15]).aif","Words audio after filtered boundary")
            stopCourseAudio()
            show("TForm_Speak")
            selectSpeakStrip(10)
            try require(Set(speakItems + speakRemaining) == Set(expected),"Words Speak IDs for source \(language)")
            section = "Phrases"
            try require(practiceOrder.count == 30 && practiceOrder.contains(16) && practiceOrder.contains(17),"Phrases unaffected")
        }
        selectedSourceLanguage = 7
        sourceLanguageFiles.removeAll()
        for name in ["Words","Food","Colours","Phrases","Body","Numbers","Time","Shopping","Countries"] {
            section = name; show("TForm_Speak")
            var seen = Set<Int>()
            let available = Set(speakCatalog[name]?["order"] as? [Int] ?? [])
            if name == "Numbers" {
                let priorItems = speakItems
                speakItems = available.sorted()
                for voice in ["m","f"] {
                    speakVoice = voice
                    for (index,id) in speakItems.enumerated() {
                        speakIndex = index
                        try require(speakSourceURL()?.lastPathComponent == "\(voice)sc\(id).aif","Listen uses standalone number")
                    }
                }
                speakItems = priorItems
                speakIndex = 0
                speakVoice = "m"
            }
            for count in [4,8,10] {
                if available.count - seen.count < count { seen.removeAll() }
                _ = handleSpeakEvent("ButtonClick",tag:[4,8,10].firstIndex(of:count)!+1)
                try require(speakBusy && speakStripPosition == Double(count+1) && root.find("DIBBS_Listen")?.visible == false,"New strip enters before Listen")
                let timeout = Date().addingTimeInterval(2)
                while speakBusy && Date() < timeout { RunLoop.current.run(until:Date().addingTimeInterval(0.01)) }
                try require(!speakBusy && speakStripPosition == nil && root.find("DIBBS_Listen")?.visible == true && root.find("DIBBS_Record")?.visible == true,"Strip ready")
                try require(Set(speakItems).count == count && seen.isDisjoint(with:speakItems) && available.isSuperset(of:speakItems),"Unique cards in \(name)")
                seen.formUnion(speakItems)
                try require(Set(speakRemaining) == available.subtracting(seen),"Remaining cards in \(name)")
                try require(speakItems.count == count && !speakHasRecordingPass,"Fresh strip")
                try require(root.find("DIBBS_Play")?.visible == false,"Comparison hidden until recording pass")
                let retained = speakItems
                speakIndex = count-1; advanceSpeakCard()
                try require(speakIndex == 0 && speakItems == retained,"Completed strip remains available")
            }
        }
        section = "Words"; show("TForm_Speak"); selectSpeakStrip(4)
        try require(speakProgressRect(elapsed:0,duration:3) == nil &&
                    speakProgressRect(elapsed:1,duration:3) == NSRect(x:381,y:393,width:87,height:12) &&
                    speakProgressRect(elapsed:4,duration:3) == NSRect(x:381,y:393,width:261,height:12),"Recording progress geometry")
        for (name,voice) in [("EtCM_FemaleSpeaker","f"),("EtCM_MaleSpeaker","m")] {
            guard let speaker = root.find(name) else { throw NSError(domain:"SpeakActor",code:1) }
            activate(speaker)
            try require(speakVoice == voice && speakSourceURL()?.lastPathComponent.hasPrefix(voice) == true,"Switch speaker via "+name)
        }
        listenSpeakWord()
        guard let interrupted = speakPlayer else { throw NSError(domain:"SpeakCheck",code:3) }
        selectSpeakStrip(4)
        listenSpeakWord()
        guard let replay = speakPlayer else { throw NSError(domain:"SpeakCheck",code:4) }
        replay.pause()
        replay.currentTime = replay.duration / 3
        guard let pausedActor = actors[speakVoice] else { throw NSError(domain:"SpeakActor",code:2) }
        let heldFrame = pausedActor.frameIndex(elapsed:replay.currentTime)
        try require(pausedActor.currentFrameIndex == heldFrame,"Paused presenter follows audio")
        updateSpeakAnimation()
        try require(root.find("DIBBS_Listen")?.visible == false && root.find("DIBBS_Record")?.visible == false &&
                    root.find("DIBI_Mike")?.visible == true && root.find("DIBI_Tape")?.visible == false,"Listen controls")
        audioPlayerDidFinishPlaying(interrupted,successfully:true)
        RunLoop.current.run(until: Date().addingTimeInterval(replay.duration + 0.25))
        try require(speakBusy && speakPlayer === replay && speakIndex == 0,"Paused replay ignores old completion and elapsed duration")
        try require(pausedActor.currentFrameIndex == heldFrame,"Paused presenter held frame")
        try require(replay.play(),"Resume Listen")
        let listenDeadline = Date().addingTimeInterval(replay.duration + 2)
        while speakBusy && Date() < listenDeadline { RunLoop.current.run(until:Date().addingTimeInterval(0.02)) }
        try require(!speakBusy && speakPlayer == nil && speakIndex == 0,"Listen finishes on actual playback end")
        cueSpeakRecording()
        try require(speakPlayer?.url?.lastPathComponent == "click.wav" && root.find("DIBI_RedLight")?.visible == true, "Record cue")
        selectSpeakStrip(4)
        try require(speakPlayer == nil && root.find("DIBI_RedLight")?.visible == false,"Cancel cue before recording")
        var moved = false
        moveSpeakStrip { moved = true }
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        try require(speakBusy && (speakStripPosition ?? 0) > 0 && !moved,"Partial strip travel")
        selectSpeakStrip(4)
        RunLoop.current.run(until: Date().addingTimeInterval(0.15))
        try require(!moved && speakStripPosition == nil && speakIndex == 0,"Cancelled movement cannot advance new strip")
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
        updateSpeakAnimation()
        try require(root.find("DIBI_Tape")?.visible == true && root.find("DIBIS_Reels")?.visible == true &&
                    root.find("DIBI_Mike")?.visible == false && root.find("DIBBS_Play")?.visible == false,"Comparison controls")
        let deadline = Date().addingTimeInterval(45)
        var replayCards = Set<Int>()
        var movingFrames = Set<Int>()
        while speakBusy && Date() < deadline {
            RunLoop.current.run(until:Date().addingTimeInterval(0.02))
            updateSpeakAnimation()
            let frame = Int(root.find("DIBIS_Reels")?.number("ImageIndex") ?? -1)
            if let player = speakPlayer, player.url == speakRecordingURL() {
                replayCards.insert(speakIndex)
                movingFrames.insert(frame)
            } else if speakBusy {
                try require(frame == 0,"Reels stationary during native voice and card movement")
            }
        }
        try require(replayCards == Set(retained.indices) && movingFrames == [0,1,2],"Three reel frames during learner replay")
        try require(!speakBusy && speakIndex == 0 && speakItems == retained,"Full comparison pass finishes and retains strip")
        updateSpeakAnimation()
        try require(root.find("DIBI_Mike")?.visible == true && root.find("DIBI_Tape")?.visible == false &&
                    root.find("DIBBS_Play")?.visible == true,"Restore controls after comparison")
        actors["m"]?.set("Speak",duration:1)
        stopSpeakSession()
        try require(actors["m"]?.mode == "Idle" && speakRecorder == nil && speakPlayer == nil,"Stop resets actor and audio")
        try exportSnapshot(to:folder.appendingPathComponent("speak-retained-strip.png").path)
        print("Speak checks passed: 27 strip selections, retained cards, full 4-card comparison pass and stop cleanup. Microphone not used.")
    }
}
