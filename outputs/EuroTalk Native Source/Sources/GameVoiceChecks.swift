import AppKit

extension CourseView {
    func runGameVoiceChecks() throws {
        func require(_ ok: Bool, _ message: String) throws {
            if !ok { throw NSError(domain:"GameVoiceCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        defer { stopCourseAudio(); gameGeneration += 1; gameTesting = false }
        let prefixes = ["Words":"fw","Phrases":"use","Food":"fd","Colours":"co","Body":"fg","Numbers":"sc","Time":"t","Shopping":"sh","Countries":"cy"]
        var checked = 0
        for topic in sections where topic != "Quiz" {
            for mode in ["Easy","Hard"] {
                gameTesting = true; section = topic; show("TForm_\(topic)Menu")
                guard let entry = root.find("DIBBS_\(mode)") else { throw NSError(domain:"GameVoiceCheck",code:2) }
                activate(entry); gameGeneration += 1; gameBusy = false
                gameTesting = false
                let form = screen, answer = gameAnswer, question = gameQuestion, score = gameScore
                let fixed: String? = form == "TForm_WordsEasy" ? "m" :
                    (["TForm_TimeEasy","TForm_ColoursHard","TForm_FoodHard","TForm_BodyHard","TForm_ShoppingHard"].contains(form) ? "f" : nil)
                let canvas = NSImage(size:bounds.size)
                canvas.lockFocusFlipped(true)
                displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
                canvas.unlockFocus()
                if form == "TForm_BodyEasy" {
                    for name in ["EtCM_MaleSpeaker","EtCM_FemaleSpeaker"] {
                        try require(root.find(name)?.visible == false && !hitRegions.contains { $0.0.name == name },
                                    "Body Easy leaked a presenter onto the stage: "+name)
                    }
                }
                func click(_ name: String, expected: String) throws {
                    guard let button = root.find(name) else { throw NSError(domain:"GameVoiceCheck",code:3,userInfo:[NSLocalizedDescriptionKey:name+" in "+form]) }
                    let generation = audioGeneration
                    guard let rect = hitRegions.first(where:{ $0.0 === button })?.1 else {
                        throw NSError(domain:form+" missing hit region "+name,code:5)
                    }
                    let location = convert(NSPoint(x:origin.x+rect.midX*canvasScale,y:origin.y+rect.midY*canvasScale),to:nil)
                    func pointer(_ type:NSEvent.EventType) throws -> NSEvent {
                        guard let e = NSEvent.mouseEvent(with:type,location:location,modifierFlags:[],timestamp:0,
                            windowNumber:window?.windowNumber ?? 0,context:nil,eventNumber:1,clickCount:1,pressure:1),
                            hit(e) === button else { throw NSError(domain:form+" blocked "+name,code:6) }
                        return e
                    }
                    let outside = convert(NSPoint(x:origin.x+5*canvasScale,y:origin.y+5*canvasScale),to:nil)
                    guard let release = NSEvent.mouseEvent(with:.leftMouseUp,location:outside,modifierFlags:[],timestamp:0,
                        windowNumber:window?.windowNumber ?? 0,context:nil,eventNumber:1,clickCount:1,pressure:0),
                        hit(release) !== button else { throw NSError(domain:"Outside release",code:7) }
                    let priorAudio = audio
                    let priorVoice = easyVoice
                    mouseDown(with:try pointer(.leftMouseDown))
                    mouseUp(with:release)
                    try require(pressed == nil && audioGeneration == generation && audio === priorAudio &&
                                easyVoice == priorVoice && screen == form && gameScore == score && gameAnswer == answer,
                                "Cancelled replay changed state in "+form+" "+name)
                    mouseDown(with:try pointer(.leftMouseDown))
                    mouseUp(with:try pointer(.leftMouseUp))
                    let file = expected + prefixes[topic]! + String(answer) + ".aif"
                    try require(audioGeneration > generation && audio?.url?.lastPathComponent == file,
                                "\(form) \(name) expected \(file), got \(audio?.url?.lastPathComponent ?? "no audio")")
                    try require(audio?.isPlaying == true && !gameBusy,"Prompt plays with input enabled")
                    try require(gameAnswer == answer && gameQuestion == question && gameScore == score && !gameHasAnswered,
                                "Voice controls do not change the question/result")
                    guard let actor = actors[expected], let player = audio else { throw NSError(domain:"GameVoiceCheck",code:4) }
                    try checkSelectedPresenter(expected)
                    try require(actor.mode == "Speak" && actors[expected == "m" ? "f" : "m"]?.mode == "Idle", "Only selected actor speaks")
                    // Simulate an early wall-clock start without delaying playback.
                    actor.began -= 2
                    let frame = actor.currentFrameIndex
                    try require(abs(frame - actor.frameIndex(elapsed:player.currentTime)) <= 1, "Speech frame follows recording on replay: \(file)")
                    checked += 1
                }
                for _ in 0..<2 {
                    try click("DIBButton_Play",expected:fixed ?? (easyVoice == "m" ? "f" : "m"))
                }
                if let fixed {
                    let speaker = fixed == "m" ? "EtCM_MaleSpeaker" : "EtCM_FemaleSpeaker"
                    let other = fixed == "m" ? "EtCM_FemaleSpeaker" : "EtCM_MaleSpeaker"
                    try require(root.find(speaker)?.visible == true && root.find(other)?.visible == false &&
                                root.find(speaker)?.string("OnClick") == "DIBButton_PlayClick",
                                "Single presenter visibility or handler in "+form)
                    try click(speaker,expected:fixed)
                } else {
                    let prefix = form == "TForm_BodyEasy" ? "PaintBox_" : "EtCM_"
                    try click(prefix+"MaleSpeaker",expected:"m")
                    try click(prefix+"FemaleSpeaker",expected:"f")
                }
                let scoreVoice = fixed ?? (easyVoice == "m" ? "f" : "m")
                gameScore = 42
                finishHardGame()
                if form == "TForm_WordsHard" {
                    try require(root.find("EtCM_MaleSpeaker")?.visible == true &&
                                root.find("EtCM_FemaleSpeaker")?.visible == true,
                                "Both presenters remain visible during the score animation")
                    try require(root.find("DIBButton_Play")?.enabled == false,
                                "Words Hard disables replay while presenting the result")
                }
                let deadline = Date().addingTimeInterval(2)
                while audio?.isPlaying != true && Date() < deadline {
                    RunLoop.current.run(until: Date().addingTimeInterval(0.01))
                }
                let expectedScore = scoreVoice + "sc42.aif"
                try require(audio?.isPlaying == true && audio?.url?.lastPathComponent == expectedScore,
                            "\(topic) \(mode) expected \(expectedScore), got \(audio?.url?.lastPathComponent ?? "no audio")")
                stopCourseAudio()
            }
        }
        try require(checked == 65,"Expected 36 replay and 29 presenter clicks")
        print("Game voice checks passed: \(checked) cancelled and 65 completed repeat/speaker actions and 18 score announcements select the expected original recording without changing answers or scores.")
    }
}

extension CourseView {
    func runReactionChecks() throws {
        func check(_ ok: Bool, _ info: String) throws {
            if !ok { throw NSError(domain:"Reaction", code:1, userInfo:[NSLocalizedDescriptionKey:info]) }
        }
        defer { stopCourseAudio() }
        gameTesting = false
        var samples = 0, longerMovies = 0
        for voice in ["m", "f"] {
            guard let actor = actors[voice], actor === actors[voice + "2"] else {
                throw NSError(domain:"Presenter", code:2)
            }
            for mode in ["Yes", "No"] {
                guard let cue = actor.cues[mode], cue.count == 2 else { throw NSError(domain:"Cue",code:3) }
                for n in 1...4 {
                    let file = voice + mode.lowercased() + String(n) + ".aif"
                    var completed: Double?
                    gameAudio([file]) { completed = ProcessInfo.processInfo.systemUptime }
                    guard let player = audio else { throw NSError(domain:file,code:4) }
                    try check(player.url?.lastPathComponent == file && actor.mode == mode, file)
                    let start = actor.began
                    let duration = max(cue[1] - cue[0],player.duration)
                    if duration > player.duration { longerMovies += 1 }
                    var previous = -1
                    while completed == nil && ProcessInfo.processInfo.systemUptime < start + duration + 2 {
                        let time = ProcessInfo.processInfo.systemUptime - start
                        let expected = min(actor.count-1, Int(min(cue[1],cue[0]+time)*actor.fps))
                        let index = actor.currentFrameIndex
                        try check(actor.mode == mode && index >= previous && abs(index-expected) <= 1 &&
                                  actor.image() != nil, "Frame \(index) at \(time) in \(file)")
                        previous = index
                        samples += 1
                        RunLoop.current.run(until: Date().addingTimeInterval(0.02))
                    }
                    let elapsed = (completed ?? start) - start
                    try check(completed != nil && elapsed >= duration - 0.045 && actor.mode == "Idle" &&
                              speakingVoice == nil, "\(file) ended after \(elapsed), expected \(duration)")
                }
            }
        }
        print("16 reactions, \(samples) frame samples, \(longerMovies) movies longer than audio")
    }
}

extension CourseView {
    private func checkSelectedPresenter(_ voice:String) throws {
        let key = voice + String(voice == "m" ? selectedMaleActor : selectedFemaleActor)
        guard let actor = actors[voice], actor === actors[key], actor.folder.lastPathComponent == key,
              actor.mode == "Speak", actor.image() != nil, speakingVoice == voice,
              audio?.isPlaying == true, audio?.volume == 0,
              audio?.url?.lastPathComponent.hasPrefix(voice) == true else {
            throw NSError(domain:"ActorRoute",code:1,userInfo:[NSLocalizedDescriptionKey:
                "Expected \(key) speaking on \(screen), got \(actors[voice]?.folder.lastPathComponent ?? "-") \(actors[voice]?.mode ?? "-")"])
        }
    }

    func checkActorRoutes() throws {
        guard diagnosticLaunch && playbackVolume == 0 else { throw NSError(domain:"ActorRoute",code:2) }
        func press(_ name:String) throws {
            guard let node = root.find(name), canActivate(node) else {
                throw NSError(domain:"ActorRoute",code:3,userInfo:[NSLocalizedDescriptionKey:"Missing \(name) on \(screen)"])
            }
            activate(node)
        }
        for (male,female) in [(1,2),(1,1),(2,1),(2,2)] {
            show("TForm_Menu")
            try press("DIBBS_Actor")
            try press("DIBI_LThumb\(male)")
            try press("DIBI_RThumb\(female)")
            try press("DIBBS_Exit")
            func verifySelection() throws {
                guard selectedMaleActor == male && selectedFemaleActor == female &&
                    coursePreferences.integer(forKey:"SelectedMaleActor") == male &&
                    coursePreferences.integer(forKey:"SelectedFemaleActor") == female else {
                    throw NSError(domain:"ActorRoute",code:4,userInfo:[NSLocalizedDescriptionKey:"Selection lost on \(screen)"])
                }
            }
            try verifySelection()
            guard screen == "TForm_Menu" else { throw NSError(domain:"ActorRoute",code:5) }
            for topic in sections where topic != "Quiz" {
                section = topic
                show("TForm_\(topic)Menu")
                try press("DIBBS_Practice")
                guard screen.hasSuffix("Practice") else { throw NSError(domain:"ActorRoute",code:6) }
                if topic == "Food" { selectFood(1,play:false) }
                else { selectPractice(0,play:false,animateGlobe:false) }
                for voice in ["f","m"] {
                    if topic == "Food" { playFood([voice]) } else { playPractice([voice]) }
                    try verifySelection()
                    try checkSelectedPresenter(voice)
                }
                stopCourseAudio()
            }
            try runGameVoiceChecks()
            try verifySelection()
            print("Passed m\(male)/f\(female) in practice and games")
            fflush(stdout)
        }
    }
}

extension CourseView {
    func checkSpeechClock() throws {
        guard diagnosticLaunch && playbackVolume == 0 else { throw NSError(domain:"SpeechClock",code:1) }
        // Speak rows in Male.txt, PCMale.txt, Female.txt and PCFemale.txt.
        // The text uses ticks of 1/30 s and the two AVI files use 15 fps and WMV files 25 fps.
        for (voice,number,first,last) in [("m",1,0,152),("m",2,82,117),("f",1,0,154),("f",2,102,171)] {
            chooseActor(voice:voice,number:number)
            guard let actor = actors[voice], actor === actors[voice+String(number)] else {
                throw NSError(domain:"SpeechClock selection",code:2)
            }
            let rate = number == 1 ? 15.0 : 25.0
            guard actor.fps == rate else { throw NSError(domain:"Presenter rate",code:number) }
            for file in voice == "m" ? ["mfd13.aif","mt17.aif"] : ["ffw11.aif","ft27.aif"] {
                stopCourseAudio()
                audioQueue = [file]
                playNextAudio()
                let label = voice+String(number)+" "+file
                guard let player = audio, player.volume == 0, player.url?.lastPathComponent == file,
                      actor.mode == "Speak" else { throw NSError(domain:label,code:3) }
                let end = Double(last)/30
                let start = max(Double(first)/30,end-player.duration)
                let deadline = Date().addingTimeInterval(player.duration+2)
                var samples = 0, earliest = player.duration, latest = 0.0
                while actor.mode == "Speak" && Date() < deadline {
                    if player.isPlaying {
                        let time = player.currentTime
                        let index = actor.currentFrameIndex
                        let after = player.currentTime
                        if player.isPlaying && after >= time {
                            let low = Int(min(end,start+time)*rate)
                            let high = Int(min(end,start+after)*rate)
                            guard (low...high).contains(index) else {
                                throw NSError(domain:label+" expected \(low)...\(high)",code:index)
                            }
                            earliest = min(earliest,time)
                            latest = max(latest,after)
                            samples += 1
                        }
                    }
                    RunLoop.current.run(until:Date().addingTimeInterval(0.008))
                }
                guard samples > 5, earliest < 0.08, latest > player.duration-0.08,
                      actor.mode == "Idle", speakingVoice == nil else {
                    throw NSError(domain:label+" coverage \(earliest)...\(latest) / \(player.duration)",code:samples)
                }
                print(label,player.duration,samples,"samples, returned to Idle")
                fflush(stdout)
            }
        }
    }
}

extension CourseView {
    func checkPresenterRender() throws {
        guard diagnosticLaunch && playbackVolume == 0 else { throw NSError(domain:"Presenter render",code:1) }
        let canvas = NSImage(size:bounds.size)
        canvas.lockFocusFlipped(true)
        defer { canvas.unlockFocus() }
        guard let context = NSGraphicsContext.current else { throw NSError(domain:"Render context",code:2) }
        func paint() {
            displayIgnoringOpacity(bounds,in:context)
        }
        let now = { ProcessInfo.processInfo.systemUptime }
        for number in 1...2 {
            for voice in ["m","f"] {
                chooseActor(voice:voice,number:number)
                section = "Time"
                show("TForm_TimePractice")
                paint()
                let label = voice+String(number)
                let file = voice == "m" ? "mt17.aif" : "ft27.aif"
                stopCourseAudio()
                audioQueue = [file]
                playNextAudio()
                guard let actor = actors[label], let player = audio, player.volume == 0,
                      player.url?.lastPathComponent == file else { throw NSError(domain:label,code:3) }
                var frames = [Int](), costs = [Double]()
                let deadline = now()+player.duration+2
                var next = now()
                while actor.mode == "Speak" && now() < deadline {
                    if now() >= next && player.isPlaying {
                        let start = now()
                        // AppKit can run an extra layout pass during one display request.
                        var lastFrame: Int?
                        actor.frameProbe = { lastFrame = $0 }
                        paint()
                        actor.frameProbe = nil
                        if let index = lastFrame { frames.append(index) }
                        costs.append((now()-start)*1000)
                        repeat { next += 0.04 } while next < now()
                    }
                    RunLoop.current.run(until:Date().addingTimeInterval(min(0.005,max(0.001,next-now()))))
                }
                let distinct = Set(frames).count
                let ordered = costs.sorted()
                guard costs.count > 10, frames.count == costs.count, distinct > 10,
                      frames == frames.sorted(), actor.mode == "Idle" else {
                    throw NSError(domain:label+" mode \(actor.mode) count \(frames.count) draws \(costs.count) frames \(frames)",code:4)
                }
                print(label,"draws",costs.count,"distinct",distinct,"p95 ms",ordered[ordered.count*95/100],"over 40 ms",costs.filter{$0>40}.count)
                fflush(stdout)
            }
        }
    }
}
