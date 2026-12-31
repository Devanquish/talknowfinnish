import AppKit
import AVFoundation

extension Delegate {
    func runScrollChecks(folder: URL) throws {
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        func require(_ ok: Bool, _ text: String) throws {
            if !ok { throw NSError(domain:"PracticeScroll",code:1,userInfo:[NSLocalizedDescriptionKey:text]) }
        }
        for name in ["Words","Phrases","Countries"] {
            course.show("TForm_\(name)Practice")
            if name != "Countries" {
                try require(course.root.find("DIBI_Lozenge")?.visible == false, "No extra bar before selection in "+name)
            }
            course.selectPractice(0,play:false)
            if name != "Countries" {
                try require(course.root.find("DIBI_Lozenge")?.visible == false &&
                            course.root.find("DIBI_Target")?.visible == true, "Only Finnish target visible in "+name)
            }
            try course.exportSnapshot(to:folder.appendingPathComponent(name+"-top.png").path)
            let flags = name == "Countries"
            let back = course.root.find(flags ? "DIBBS_Back" : "DIBBS_Up")!
            let forward = course.root.find(flags ? "DIBBS_Forward" : "DIBBS_Down")!
            try require(back.visible && !course.canActivate(back) && course.canActivate(forward),"Initial arrows "+name)
            let cells = course.hitRegions.filter { $0.0.name.hasPrefix("NativePractice") }
            try require(cells.count == (flags ? 5 : 7) && cells.allSatisfy { flags ? $0.1.width == 135 : $0.1.height == 32 },"Full hit regions "+name)
            course.beginPracticeScroll(1)
            RunLoop.current.run(until:Date().addingTimeInterval(0.17))
            try require(course.practiceShift > 0 && course.practiceShift < (flags ? 135 : 32),"Intermediate offset "+name)
            try course.exportSnapshot(to:folder.appendingPathComponent(name+"-moving.png").path)
            course.endPracticeScroll()
            RunLoop.current.run(until:Date().addingTimeInterval(0.45))
            try require(course.practiceStart == 1 && course.practiceShift == 0 && course.canActivate(back),"Release and reverse "+name)
            course.scrollPracticeViewport(by:1000)
            try require(forward.visible && !course.canActivate(forward) && course.canActivate(back),"End arrows "+name)
            course.scrollPracticeViewport(by:-1000)
            if flags {
                course.selectPractice(4,play:false,animateGlobe:false)
                try require(course.practiceStart == 0,"Direct flag selection keeps viewport")
            } else {
                course.sequential = true
                course.selectPractice(6,play:false)
                try require(course.practiceStart == 1,"Auto advance by one row")
                course.sequential = false
            }
            course.selectPractice(0,play:false)
            try course.exportSnapshot(to:folder.appendingPathComponent(name+"-settled.png").path)
        }
        course.show("TForm_CountriesPractice")
        let globe = course.root.find("EtCM_Globe")!
        let glass = course.root.find("DIBI_Glass")!
        course.activate(course.root.find("NativePractice0")!)
        try require(course.globeFPS == 30 && course.globeFrameCount == 144 && course.globeTimer?.isValid == true, "Globe movie cadence")
        try require(globe.visible && !glass.visible && course.globeCue == [0,0.8],"First rotation")
        RunLoop.current.run(until:Date().addingTimeInterval(0.95))
        try require(!globe.visible && glass.visible && course.globeStarted == nil && course.globeTimer == nil,"Globe completion")
        try course.exportSnapshot(to:folder.appendingPathComponent("Countries-glass.png").path)
        let voice = course.easyVoice
        course.activate(glass)
        try require(course.practiceIndex == 0 && course.speakingVoice != nil && course.easyVoice != voice && glass.visible,"Magnifier repeats current country")
        course.activate(course.root.find("NativePractice1")!)
        try require(course.globeCue == [0.8,1.6],"Continue from last position")
        course.activate(course.root.find("DIBButton_Seq")!)
        try require(course.practiceIndex == 2 && !globe.visible && glass.visible && course.globeStarted == nil,"Sequence suppresses globe")
        course.stopPracticeAudio()
        course.show("TForm_CountriesPractice")
        course.selectPractice(1,play:false)
        RunLoop.current.run(until:Date().addingTimeInterval(0.9))
        try require(globe !== course.root.find("EtCM_Globe") && course.globeStarted != nil,"Stale completion ignored")
        course.selectPractice(2,play:false)
        try require(course.globeCue?.last == course.globeCues["cy3"]?.last,"Second revolution")
        course.show("TForm_Menu")
        guard let times = course.practiceTables["time"] else { throw NSError(domain:"PracticeClock",code:1) }
        try require(CourseView.practiceTickMilliseconds == 20,"Recovered clock timer")
        var samples = 0
        for hour in 1...12 {
            let choices = (0..<3).map { hour*60 + times[(hour-1)*6 + $0*2] }
            for start in choices {
                for end in choices {
                    for ms in stride(from:0,through:abs(end-start)*10+20,by:20) {
                        let expected = start + (end-start).signum()*min(ms/10,abs(end-start))
                        try require(CourseView.clockMinute(from:start,to:end,elapsedMS:ms) == expected,"Clock step")
                        samples += 1
                    }
                }
            }
        }
        try require(CourseView.clockMinute(from:100,to:60,elapsedMS:39) == 97 &&
                    CourseView.clockMinute(from:60,to:100,elapsedMS:39) == 63,"Late tick rounding")
        print("Clock interpolation passed \(samples) samples in 108 transitions.")
        course.show("TForm_TimePractice")
        let small = course.root.find("DIBI_LittleHand")!, big = course.root.find("DIBI_BigHand")!
        try require(!small.visible && !big.visible && course.timePracticeFlashPhase == 1,"Initial hands")
        course.activate(course.root.find("DIBBS_Hour1")!)
        try require(small.visible && !big.visible && course.timePracticeFlashPhase == 2,"Only hour hand")
        try course.exportSnapshot(to:folder.appendingPathComponent("Time-hour.png").path)
        course.activate(course.root.find("DIBBS_Min40")!)
        RunLoop.current.run(until:Date().addingTimeInterval(0.13))
        try require(big.visible && course.timePracticeFlashPhase == 0 && (61..<100).contains(course.practiceClockMinutes),"Moving minute hand")
        RunLoop.current.run(until:Date().addingTimeInterval(0.36))
        try require(course.practiceClockMinutes == 100,"Reached 1:40")
        try course.exportSnapshot(to:folder.appendingPathComponent("Time-minute.png").path)
        course.activate(course.root.find("DIBBS_Min0")!)
        course.activate(course.root.find("DIBBS_Hour2")!)
        RunLoop.current.run(until:Date().addingTimeInterval(0.46))
        try require(!big.visible && course.practiceClockMinutes == 120 && course.timePracticeFlashPhase == 0,"Cancelled movement and completed tutorial")
        course.show("TForm_TimePractice")
        course.activate(course.root.find("DIBButton_Seq")!)
        try require(course.timePracticeFlashPhase == 0 && course.root.find("DIBI_BigHand")?.visible == true,"Sequence ends clock tutorial")
        course.stopPracticeAudio()
        print("Practice clock passed hour, minute, interruption and sequence checks.")
        print("Practice scroll passed for Words, Phrases and Countries.")
    }
    func runPracticeChecks(folder: URL) throws {
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        func require(_ ok: Bool, _ text: String) throws { if !ok { throw NSError(domain:"PracticeCheck",code:1,userInfo:[NSLocalizedDescriptionKey:text]) } }
        var counts: [String:Int] = [:]; var audioCount = 0
        for name in ["Words","Phrases","Colours","Body","Numbers","Time","Shopping","Countries"] {
            course.show("TForm_Menu")
            let menuButton = course.root.find("DIBIS_Sect\(course.sections.firstIndex(of:name)!+1)")!
            course.activate(menuButton)
            try require(course.screen == "TForm_\(name)Menu", "Menu navigation: \(name)")
            course.activate(course.root.find("DIBBS_Practice")!)
            try require(course.screen == "TForm_\(name)Practice" && course.otherPractice, "Practice navigation: \(name)")
            let order = course.practiceOrder; counts[name] = order.count
            try require(!order.isEmpty && Set(order).count == order.count,"Unique practice IDs")
            for (index,id) in order.enumerated() {
                course.selectPractice(index,play:false)
                try require(course.practiceIndex == index,"Selection")
                for (key,value) in course.practiceItem(id) {
                    guard let asset = value as? [String:Any], let file = asset["file"] as? String else { throw NSError(domain:"Asset",code:1) }
                    try require(NSImage(contentsOf:course.resources.appendingPathComponent("assets/"+file)) != nil,"Image \(name)/\(id)/\(key)")
                }
                for voice in ["m","f"] {
                    let audio = try AVAudioPlayer(contentsOf:course.resources.appendingPathComponent("audio/\(voice)\(course.practicePrefix)\(id).aif"))
                    try require(audio.duration > 0,"Audio \(name)/\(id)"); audioCount += 1
                }
                if name == "Time", let times = course.practiceTables["time"] {
                    let m = times[index*2]
                    try require(course.root.find("DIBBS_Min\(m)")?.visible == true,"Time minute choice")
                    try require(course.practiceHour == index/3+1,"Time hour")
                    let total = (index/3+1)*60 + m
                    try require(course.root.find("DIBI_LittleHand")?.number("PracticeRotation") == Double((total/2)%360) &&
                                course.root.find("DIBI_BigHand")?.number("PracticeRotation") == Double((total*6)%360),"Clock angles")
                }
            }
            try course.exportSnapshot(to:folder.appendingPathComponent("\(name)-last.png").path)
            course.selectPractice(0,play:false)
            try course.exportSnapshot(to:folder.appendingPathComponent("\(name)-first.png").path)
            // DIBButton_Play is the learner-recording replay control.  The
            // original course-audio repeat is driven by the picture/speaker
            // route, so invoke that native route directly in this resource
            // check and verify that an original file is queued.
            course.playPractice(["m"])
            try require(course.audio?.url?.lastPathComponent == "m\(course.practicePrefix)\(course.practiceOrder[0]).aif",
                        "Repeat route queues original audio")
            course.stopPracticeAudio()
        }
        try require(counts.values.reduce(0,+)==234 && audioCount==468,"All additional course items covered")
        let report: [String:Any] = ["status":"passed","sections":counts,"items":234,"recordingsDecoded":audioCount,"gamesDeferred":true]
        try JSONSerialization.data(withJSONObject:report,options:[.prettyPrinted,.sortedKeys]).write(to:folder.appendingPathComponent("practice-checks.json"))
        print("All eight additional practice sections passed: 234 items, 468 original recordings.")
    }
}

extension Delegate {
    func startPracticeAudioCheck(target: URL) {
        let names = ["Food","Words","Phrases","Colours","Body","Numbers","Time","Shopping","Countries"]
        var completed: [String] = []
        var previousVoice: String?
        var expectedEnd = 0.0
        var gaps = [String:Int]()
        var failure: String?
        let started = ProcessInfo.processInfo.systemUptime
        func begin(_ name: String) {
            course.show("TForm_\(name)Practice")
            if name == "Food" { course.selectFood(40,play:false) }
            else if name == "Body" { course.selectPractice(9,play:false) } // 10 -> 7 -> 16
            else { course.selectPractice(course.practiceOrder.count-2,play:false) }
            guard let button = course.root.find("DIBButton_Seq") else { failure = "Missing Seq in "+name; return }
            guard let female = course.root.find("EtCM_FemaleSpeaker") else { failure = "Missing speaker in "+name; return }
            course.activate(female)
            guard course.speakingVoice == "f" else { failure = "Manual female speaker in "+name; return }
            course.activate(button)
            let atEnd = name == "Food" ? course.selectedFood == 41 : name == "Body" ? course.practiceSelectedID == 7 : course.practiceIndex == course.practiceOrder.count-1
            previousVoice = course.speakingVoice
            guard let player = course.audio else { failure = "Missing final recording in "+name; return }
            expectedEnd = ProcessInfo.processInfo.systemUptime + (player.duration - player.currentTime)
            if !atEnd || previousVoice != "m" || !course.audioQueue.isEmpty { failure = "Expected final card and one voice in "+name }
        }
        begin(names[0])
        Timer.scheduledTimer(withTimeInterval:0.025,repeats:true) { timer in
            let elapsed = ProcessInfo.processInfo.systemUptime-started
            let name = names[completed.count]
            let first = name == "Food" ? self.course.selectedFood == 1 && self.course.pageStart == 1 : name == "Body" ? self.course.practiceSelectedID == 16 : self.course.practiceIndex == 0
            if first, let voice = self.course.speakingVoice, failure == nil {
                // Includes output latency, card loading and up to one 25 ms polling interval.
                let gap = Int(((ProcessInfo.processInfo.systemUptime - expectedEnd)*1000).rounded())
                gaps[name] = gap
                if gap < -50 || gap >= 550 { failure = "Unexpected playback gap in "+name }
                if voice == previousVoice || !self.course.audioQueue.isEmpty { failure = "Expected alternating voice in "+name }
                if let button = self.course.root.find("DIBButton_Seq") { self.course.activate(button) }
                if self.course.sequential || self.course.audio != nil { failure = "Stop failed in "+name }
                if failure == nil {
                    completed.append(name)
                    if completed.count < names.count { begin(names[completed.count]) }
                }
            }
            if failure != nil || completed.count == names.count || elapsed > 150 {
                timer.invalidate(); self.course.stopPracticeAudio()
                let report: [String:Any] = ["status":completed.count == names.count ? "passed":"failed","sectionsWithBothVoicesAndAutomaticAdvance":completed,"elapsedSeconds":elapsed,"estimatedTransitionMilliseconds":gaps,"failure":failure ?? (elapsed > 150 ? "Timeout in "+name : "")]
                if let data = try? JSONSerialization.data(withJSONObject:report,options:.prettyPrinted) { try? data.write(to:target) }
                NSApp.terminate(nil)
            }
        }
    }
}

extension CourseView {
    func checkPracticeCycles(save:Bool = false) throws {
        func check(_ ok:Bool,_ message:String) throws {
            if !ok { throw NSError(domain:"PracticeCycle",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        try check(diagnosticLaunch && playbackVolume == 0,"Muted diagnostics required")
        var count = 0
        for topic in sections where topic != "Quiz" {
            section = topic
            show("TForm_\(topic)Practice")
            let ids = topic == "Food" ? Array(1...41) :
                topic == "Body" ? [16, 1, 4, 12, 9, 15, 6, 18, 14, 5, 17, 13, 3, 11, 2, 8, 10, 7] : practiceOrder
            let prefix = topic == "Food" ? "fd" : practicePrefix
            guard let button = root.find("DIBButton_Seq"), let first = ids.first else {
                throw NSError(domain:"PracticeCycle-"+topic,code:2)
            }
            activate(button)
            for (index,id) in (ids + [first]).enumerated() {
                let row = index % ids.count
                let voice = index % 2 == 0 ? "f" : "m"
                let label = "\(topic) row \(row) item \(id)"
                try check(sequential && practiceSelectedID == id,label+" selection")
                guard let player = audio else { throw NSError(domain:label,code:3) }
                try check(player.volume == 0 && speakingVoice == voice &&
                          player.url?.lastPathComponent == "\(voice)\(prefix)\(id).aif",label+" recording")
                switch topic {
                case "Body":
                    let visible = (1...18).filter { root.find("DIBImage\($0)")?.visible == true }
                    try check(visible == [id],label+" illustration")
                case "Food": try check(pageStart == row/18*18+1,label+" page")
                case "Shopping": try check(practiceStart == row/18*18,label+" page")
                case "Countries","Words","Phrases":
                    let rows = topic == "Countries" ? 5 : 7
                    try check((practiceStart..<practiceStart+rows).contains(row),label+" viewport")
                default: break
                }
                if index == ids.count { break }
                count += 1
                // Drive the real completion handler without waiting for each clip.
                player.pause()
                audioPlayerDidFinishPlaying(player,successfully:true)
                let deadline = Date().addingTimeInterval(1)
                while audio === player && Date() < deadline {
                    RunLoop.current.run(until:Date().addingTimeInterval(0.003))
                }
            }
            activate(button)
            try check(!sequential && audio == nil,topic+" stop")
            if save {
                let key = screen
                guard let quit = root.find("DIBButton_Quit") else { throw NSError(domain:key+" quit",code:1) }
                activate(quit)
                try check(currentLearner?.bestScores[key] == 0,key+" practice mark")
            }
            print("Practice cycle passed for \(topic), \(ids.count) cards and wraparound")
        }
        try check(count == 275,"Expected 275 cards, got \(count)")
    }
}

extension CourseView {
    func checkPracticePointers() throws {
        guard diagnosticLaunch && playbackVolume == 0 else { throw NSError(domain:"PracticePointer",code:1) }
        let canvas = NSImage(size:bounds.size)
        func redraw() {
            canvas.lockFocusFlipped(true)
            displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
            canvas.unlockFocus()
        }
        func click(_ name:String, refresh:Bool = true) throws {
            if refresh { redraw() }
            guard let frame = hitRegions.first(where:{ $0.0.name == name })?.1 else {
                throw NSError(domain:"Missing-"+section+"-"+name,code:2)
            }
            func pointer(_ type:NSEvent.EventType,_ x:CGFloat,_ y:CGFloat) throws -> NSEvent {
                let p = convert(NSPoint(x:origin.x+x*canvasScale,y:origin.y+y*canvasScale),to:nil)
                guard let e = NSEvent.mouseEvent(with:type,location:p,modifierFlags:[],timestamp:0,
                    windowNumber:window?.windowNumber ?? 0,context:nil,eventNumber:1,clickCount:1,pressure:1)
                else { throw NSError(domain:"PracticePointer",code:3) }
                return e
            }
            if name.hasPrefix("NativePractice") {
                let flags = section == "Countries"
                let slot = Int(name.dropFirst("NativePractice".count))!
                let x = flags ? 152+CGFloat(slot)*135 : 342
                let y = flags ? 69 : 376+CGFloat(slot)*32
                for dx in [CGFloat(0.5),flags ? 134.5 : 299.5] {
                    for dy in [CGFloat(0.5),flags ? 79.5 : 31.5] {
                        let event = try pointer(.mouseMoved,x+dx,y+dy)
                        guard hit(event)?.name == name else { throw NSError(domain:"Edge-"+section+"-"+name,code:4) }
                    }
                }
            }
            let down = try pointer(.leftMouseDown,frame.midX,frame.midY)
            guard hit(down)?.name == name else { throw NSError(domain:"Covered-"+section+"-"+name,code:5) }
            mouseDown(with:down)
            mouseUp(with:try pointer(.leftMouseUp,frame.midX,frame.midY))
        }
        var count = 0
        for topic in sections where topic != "Quiz" {
            show("TForm_\(topic)Practice")
            let ids = topic == "Food" ? Array(1...41) : practiceOrder
            let prefix = topic == "Food" ? "fd" : practicePrefix
            for (row,id) in ids.enumerated() {
                switch topic {
                case "Words","Phrases","Countries":
                    let rows = topic == "Countries" ? 5 : 7
                    if row >= practiceStart+rows { scrollPracticeViewport(by:rows) }
                    try click("NativePractice"+String(row-practiceStart))
                case "Food","Shopping":
                    if row > 0 && row % 18 == 0 { try click("DIBButton_Right") }
                    try click("DIBButton"+String(row%18+1))
                case "Body": try click("DIBButtonStrip"+String(id))
                case "Time":
                    if row%3 == 0 { try click("DIBBS_Hour"+String(row/3+1)) }
                    guard let times = practiceTables["time"] else { throw NSError(domain:"MissingTimes",code:6) }
                    try click("DIBBS_Min"+String(times[row*2]))
                default: try click("DIBButton"+String(row+1))
                }
                guard practiceSelectedID == id, let voice = speakingVoice,
                      audio?.url?.lastPathComponent == voice+prefix+String(id)+".aif", audio?.volume == 0 else {
                    throw NSError(domain:"Pointer-"+topic+"-expected-"+String(id)+"-got-"+String(practiceSelectedID ?? -1),code:7)
                }
                if topic == "Countries", let cue = globeCue {
                    // The Windows magnifier replaces the globe only after it stops.
                    let deadline = Date().addingTimeInterval(cue[1]-cue[0]+1)
                    while globeStarted != nil && Date() < deadline {
                        RunLoop.current.run(until:Date().addingTimeInterval(0.02))
                    }
                }
                redraw()
                var repeats = ["EtCM_MaleSpeaker","DIBI_Target","EtCM_FemaleSpeaker"]
                if !["Words","Phrases"].contains(topic) { repeats.append("DIBI_Source") }
                switch topic {
                case "Time": break
                case "Words","Phrases": repeats.append("DIBI_Image")
                case "Countries": repeats.append("DIBI_Glass")
                case "Body": repeats.append("DIBImage"+String(id))
                default: repeats.append("DIBI_Picture")
                }
                for name in repeats {
                    let before = audio
                    let next = name == "EtCM_MaleSpeaker" ? "m" : name == "EtCM_FemaleSpeaker" ? "f" : (speakingVoice == "m" ? "f" : "m")
                    let code = topic == "Numbers" && name == "DIBI_Picture" ? "nu" : prefix
                    try click(name,refresh:false)
                    guard practiceSelectedID == id, audio !== before, speakingVoice == next,
                          audio?.url?.lastPathComponent == next+code+String(id)+".aif", audio?.volume == 0 else {
                        throw NSError(domain:"Repeat-"+topic+"-"+String(id)+"-"+name,code:8)
                    }
                }
                count += 1
            }
            print("Pointer selections passed for",topic,ids.count)
        }
        stopPracticeSession()
        guard count == 275 else { throw NSError(domain:"PracticePointerCount",code:count) }
    }
}
