import AppKit
import AVFoundation

extension CourseView {
    func checkComparisonStrips() throws {
        func check(_ ok:Bool,_ message:String) throws {
            if !ok { throw NSError(domain:"SpeakComparison",code:speakIndex,userInfo:[NSLocalizedDescriptionKey:section+" "+message]) }
        }
        try check(diagnosticLaunch && playbackVolume == 0 && learnerStoreURL.deletingLastPathComponent() == diagnosticDirectory,"isolated storage")
        defer { stopSpeakSession(); try? FileManager.default.removeItem(at:diagnosticDirectory) }
        let prefixes = ["Words":"fw","Phrases":"use","Food":"fd","Colours":"co","Body":"fg","Numbers":"sc","Time":"t","Shopping":"sh","Countries":"cy"]
        // 004fac04/0c change only the voice flag. Play1 reads it at 004fa94b.
        let canvas = NSImage(size:bounds.size)
        func clickVoice(_ voice:String) throws {
            let name = voice == "m" ? "EtCM_MaleSpeaker" : "EtCM_FemaleSpeaker"
            canvas.lockFocusFlipped(true)
            displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
            canvas.unlockFocus()
            guard let (_,rect) = hitRegions.last(where: { $0.0.name == name }) else {
                throw NSError(domain:"Missing presenter "+name,code:speakIndex)
            }
            let point = convert(NSPoint(x:origin.x+rect.midX*canvasScale,y:origin.y+rect.midY*canvasScale),to:nil)
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                guard let event = NSEvent.mouseEvent(with:type,location:point,modifierFlags:[],timestamp:0,
                    windowNumber:window?.windowNumber ?? 0,context:nil,eventNumber:1,clickCount:1,pressure:1),
                    hit(event)?.name == name else { throw NSError(domain:"Covered presenter "+name,code:speakIndex) }
                if type == .leftMouseDown { mouseDown(with:event) } else { mouseUp(with:event) }
            }
        }
        var pairs = 0
        for topic in sections.dropLast() {
            section = topic
            show("TForm_Speak")
            try check(speakVoice == "m","Initial voice")
            var nextVoice = "m"
            for count in [4,8,10] {
                selectSpeakStrip(count)
                let cards = speakItems
                try check(cards.count == count,"strip length")
                for i in cards.indices {
                    speakIndex = i
                    guard let path = speakRecordingURL() else { throw NSError(domain:"No recording path",code:i) }
                    try FileManager.default.createDirectory(at:path.deletingLastPathComponent(),withIntermediateDirectories:true)
                    // Real WAV fixture, never open the microphone.
                    try Data(contentsOf:resources.appendingPathComponent("audio/click.wav")).write(to:path)
                }
                speakIndex = 0
                try check(speakVoice == nextVoice,"Strip retained voice")
                speakHasRecordingPass = true
                updateSpeakAnimation()
                activate(root.find("DIBBS_Play")!)
                for index in cards.indices {
                    let deadline = Date().addingTimeInterval(2)
                    while speakStripPosition != nil && Date() < deadline {
                        RunLoop.current.run(until:Date().addingTimeInterval(0.005))
                    }
                    updateSpeakAnimation()
                    let expected = nextVoice + prefixes[topic]! + String(cards[index]) + ".aif"
                    try check(speakBusy && speakComparing && speakIndex == index && speakItems == cards &&
                              root.find("DIBIS_Reels")?.visible == true && root.find("DIBBS_Play")?.visible == false,"comparison controls")
                    guard let source = speakPlayer, source.isPlaying, source.volume == 0,
                          source.url?.lastPathComponent == expected else { throw NSError(domain:"Missing "+expected,code:index) }
                    let currentVoice = nextVoice
                    try check(actors[currentVoice]?.mode == "Speak" &&
                              actors[currentVoice == "m" ? "f" : "m"]?.mode == "Idle","Wrong active presenter")
                    if index < cards.count - 1 {
                        nextVoice = nextVoice == "m" ? "f" : "m"
                        try clickVoice(nextVoice)
                        try check(speakVoice == nextVoice && speakPlayer === source && source.isPlaying &&
                                  speakIndex == index && actors[currentVoice]?.mode == "Speak" &&
                                  actors[nextVoice]?.mode == "Idle","Switch interrupted current presenter")
                    }
                    source.stop()
                    audioPlayerDidFinishPlaying(source,successfully:true)
                    guard let learner = speakPlayer, learner.isPlaying, learner.volume == 0,
                          learner.url?.lastPathComponent == topic+"-"+String(cards[index])+".wav" else {
                        throw NSError(domain:"Wrong learner file "+topic,code:index)
                    }
                    audioPlayerDidFinishPlaying(source,successfully:true)
                    try check(speakPlayer === learner && speakIndex == index,"late source callback")
                    try check(actors["m"]?.mode == "Idle" && actors["f"]?.mode == "Idle",
                              "Presenter still speaking over learner")
                    if index == 0 {
                        // Play2 consumes the press before the underlying actor receives it.
                        try clickVoice(currentVoice)
                        try check(!learner.isPlaying && speakPlayer == nil && speakStripPosition != nil &&
                                  speakVoice == nextVoice,"Reply skip changed voice")
                    } else { learner.stop() }
                    audioPlayerDidFinishPlaying(learner,successfully:true)
                    pairs += 1
                }
                let deadline = Date().addingTimeInterval(2)
                while speakBusy && Date() < deadline { RunLoop.current.run(until:Date().addingTimeInterval(0.01)) }
                updateSpeakAnimation()
                try check(speakIndex == 0 && speakItems == cards && speakPlayer == nil && !speakBusy &&
                          root.find("DIBBS_Play")?.visible == true && root.find("DIBIS_Reels")?.visible == false,"rewind")

                // Switch during the original, the learner WAV, or the slide.
                activate(root.find("DIBBS_Play")!)
                guard let first = speakPlayer else { throw NSError(domain:"RestartComparison",code:count) }
                if count != 4 {
                    first.stop()
                    audioPlayerDidFinishPlaying(first,successfully:true)
                }
                guard let pending = speakPlayer, let completion = speakCompletion else {
                    throw NSError(domain:"PendingComparison",code:count)
                }
                if count == 10 {
                    pending.stop()
                    audioPlayerDidFinishPlaying(pending,successfully:true)
                    try check(speakStripPosition != nil,"movement started")
                }
                let replacement = count == 4 ? 8 : (count == 8 ? 10 : 4)
                activate(root.find("DIBBS_"+String(replacement))!)
                let newCards = speakItems
                try check(newCards.count == replacement && !pending.isPlaying &&
                          speakPlayer == nil && !speakHasRecordingPass,"strip change stopped comparison")
                completion(true)
                audioPlayerDidFinishPlaying(pending,successfully:true)
                let readyBy = Date().addingTimeInterval(2)
                while speakBusy && Date() < readyBy { RunLoop.current.run(until:Date().addingTimeInterval(0.01)) }
                updateSpeakAnimation()
                try check(speakItems == newCards && speakIndex == 0 && !speakBusy && speakPlayer == nil &&
                          speakStripPosition == nil && root.find("DIBBS_Play")?.visible == false &&
                          root.find("DIBBS_Listen")?.visible == true,"late completion changed replacement strip")
            }
            print(topic,pairs); fflush(stdout)
        }
        try check(pairs == 198,"comparison count")
    }
}

extension CourseView {
    func checkComparisonRecovery() throws {
        var limits = [TimeInterval]()
        for (topic, catalog) in speakCatalog {
            let prefix = topic == "Numbers" ? "sc" : (catalog["prefix"] as? String ?? "")
            for id in catalog["order"] as? [Int] ?? [] {
                for voice in ["m","f"] {
                    let path = resources.appendingPathComponent("audio/\(voice)\(prefix)\(id).aif")
                    let limit = try speakRecordingLimit(path)
                    let ms = floor(try AVAudioPlayer(contentsOf:path).duration * 1000)
                    try check(limit == (1000 + floor(ms * 1.5)) / 1000, path.lastPathComponent)
                    limits.append(limit)
                }
            }
        }
        try check(limits.count == 548 && limits.min() == 1.591 && limits.max() == 4.927,
                  "Speak recording limits across both voices")
        func check(_ ok:Bool,_ message:String) throws {
            if !ok { throw NSError(domain:"ComparisonRecovery",code:speakIndex,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        try check(diagnosticLaunch && playbackVolume == 0 && learnerStoreURL.deletingLastPathComponent() == diagnosticDirectory,"Isolated storage")
        let owner = window
        owner?.contentView = nil
        defer {
            stopSpeakSession()
            pendingNotice = nil
            owner?.contentView = self
            try? FileManager.default.removeItem(at:diagnosticDirectory)
        }
        section = "Words"
        show("TForm_Speak")
        selectSpeakStrip(4)
        let cards = speakItems
        let valid = try Data(contentsOf:resources.appendingPathComponent("audio/bing.wav"))
        let damaged = Data("RIFF".utf8)
        var paths = [URL]()
        for i in cards.indices {
            speakIndex = i
            guard let path = speakRecordingURL() else { throw NSError(domain:"MissingPath",code:i) }
            try FileManager.default.createDirectory(at:path.deletingLastPathComponent(),withIntermediateDirectories:true)
            paths.append(path)
            if i != 0 { try (i == 1 ? damaged : valid).write(to:path) }
        }
        speakIndex = 0
        speakHasRecordingPass = true
        func start() throws {
            updateSpeakAnimation()
            try check(root.find("DIBBS_Play")?.visible == true,"Replay unavailable")
            activate(root.find("DIBBS_Play")!)
        }
        func finish(_ index:Int,learner:Bool = false,success:Bool = true) throws {
            let deadline = Date().addingTimeInterval(2)
            while speakStripPosition != nil && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.005))
            }
            guard let player = speakPlayer, player.isPlaying, player.volume == 0 else {
                throw NSError(domain:"ExpectedPlayer",code:index)
            }
            try check(speakIndex == index && player.url == (learner ? paths[index] : speakSourceURL()),"Unexpected recording")
            player.stop()
            audioPlayerDidFinishPlaying(player,successfully:success)
        }
        func verifyRecovery() throws {
            updateSpeakAnimation()
            try check(pendingNotice != nil && speakPlayer == nil && !speakBusy && !speakComparing &&
                      root.find("DIBBS_Listen")?.visible == true && root.find("DIBBS_Record")?.visible == true &&
                      root.find("DIBIS_Reels")?.visible == false && speakItems == cards,"Controls after failure")
            pendingNotice = nil
        }
        try start()
        try finish(0)
        try finish(1)
        try verifyRecovery()
        try check(!FileManager.default.fileExists(atPath:paths[0].path),"Missing recording created")
        let original = try Data(contentsOf:paths[1])
        try check(original == damaged,"Corrupt fixture overwritten")
        for path in paths.prefix(2) { try valid.write(to:path) }
        try start()
        try finish(0)
        try finish(0,learner:true,success:false)
        try verifyRecovery()
        try start()
        for index in cards.indices {
            try finish(index)
            try finish(index,learner:true)
        }
        RunLoop.current.run(until:Date().addingTimeInterval(0.4))
        try check(speakIndex == 0 && !speakBusy && speakItems == cards && pendingNotice == nil,"Repaired comparison pass")
        print("Speak recovery passed: missing, truncated and interrupted WAV, repaired four-card replay")
    }
}
