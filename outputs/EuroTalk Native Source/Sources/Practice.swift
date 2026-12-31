import AppKit

extension CourseView {
    var otherPractice: Bool { screen.hasSuffix("Practice") && practice[section] != nil }
    // Disc Config.txt leaves Filter1 at 2 and Filter1List at "92".
    // 00547f04 evaluates the source language, never the Finnish target.
    func excludesFirstWord(_ id: Int) -> Bool { selectedSourceLanguage == 92 && (16...17).contains(id) }
    func lessonCardIDs(_ ids: [Int]) -> [Int] {
        guard section == "Words" else { return ids }
        return ids.filter { !excludesFirstWord($0) }
    }
    var practiceOrder: [Int] { lessonCardIDs(practice[section]?["order"] as? [Int] ?? []) }
    var practicePrefix: String { section == "Numbers" ? "sc" : practice[section]?["prefix"] as? String ?? "" }
    func practiceItem(_ id: Int) -> [String:Any] { (practice[section]?["items"] as? [String:[String:Any]])?[String(id)] ?? [:] }
    func stopPracticeAudio() {
        stopCourseAudio()
    }
    // 004e8e00 and 004e8e34 dispatch the same next-card method on start and completion.
    func advancePracticeSequence() {
        guard sequential else { return }
        if screen == "TForm_FoodPractice" {
            selectFood(selectedFood >= 41 ? 1 : selectedFood + 1)
        } else if section == "Body" {
            // 00514558 looks up the current illustration in the table at
            // 0054fe14. Manual hotspots still use ordinary one-based IDs.
            let sequence = [16, 1, 4, 12, 9, 15, 6, 18, 14, 5, 17, 13, 3, 11, 2, 8, 10, 7]
            let position = practiceSelectedID.flatMap { sequence.firstIndex(of:$0) } ?? -1
            let next = sequence[(position + 1) % sequence.count]
            if let index = practiceOrder.firstIndex(of:next) { selectPractice(index) }
        } else if otherPractice, !practiceOrder.isEmpty {
            selectPractice((practiceIndex + 1) % practiceOrder.count,animateGlobe:false)
        } else {
            stopPracticeAudio()
        }
    }
    func displayBodyPart(_ id:Int?) {
        for i in 1...18 { root.find("DIBImage\(i)")?.properties["Visible"] = i == id }
        needsDisplay = true
    }
    func configurePractice() {
        practiceIndex = -1; practiceStart = 0; practiceHour = 1; easyVoice = "m"
        if section == "Body" { displayBodyPart(nil) }
        for name in ["EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(name)?.properties["Visible"] = true }
        root.find("DIBButton_Record")?.properties["Enabled"] = false
        root.find("DIBButton_Play")?.properties["Enabled"] = false
        if section == "Words" || section == "Phrases" {
            // Finnish has no transliteration row. Keep the target bar in the background.
            for name in ["DIBI_Lozenge", "DIBI_TLIT"] { root.find(name)?.properties["Visible"] = false }
            root.find("DIBI_List")?.properties["Visible"] = false
            root.find("DIBI_Cursor")?.properties["Visible"] = false
            root.find("DIBBS_Up")?.properties["OnClick"] = "PracticePrevious"
            root.find("DIBBS_Down")?.properties["OnClick"] = "PracticeNext"
        }
        if section == "Countries" {
            root.find("DIBI_Flags")?.properties["Visible"] = false
            root.find("DIBBS_Back")?.properties["OnClick"] = "PracticePrevious"
            root.find("DIBBS_Forward")?.properties["OnClick"] = "PracticeNext"
        }
        updatePracticePage()
        if section == "Time" {
            // TForm_TimePractice.FormCreate leaves all minute controls and
            // both hands hidden. The first hour click opens its three minute
            // choices; it does not preselect hour one.
            setTimePracticeFlash(phase:1)
        }
    }
    func addPracticeCell(name: String, asset: Any, x: Double, y: Double, width: Double, height: Double, index: Int) {
        root.children.append(Element(["name":name,"className":"TDIBImage","properties":["Left":x,"Top":y,"Width":width,"Height":height,"NativeAsset":asset,"OnClick":"PracticeSelect","Tag":index]]))
    }
    func updatePracticePage() {
        root.children.removeAll { $0.name.hasPrefix("NativePractice") }
        if section == "Words" || section == "Phrases" {
            for slot in -1...7 where practiceOrder.indices.contains(practiceStart+slot) {
                let index = practiceStart+slot
                if let a = practiceItem(practiceOrder[index])["source"] {
                    addPracticeCell(name:"NativePractice\(slot)",asset:a,x:342,y:380+Double(slot*32),width:300,height:24,index:index)
                }
            }
            root.find("DIBBS_Up")?.properties["Enabled"] = practiceStart > 0
            root.find("DIBBS_Down")?.properties["Enabled"] = practiceStart+7 < practiceOrder.count
        } else if section == "Countries" {
            for slot in -1...5 where practiceOrder.indices.contains(practiceStart+slot) {
                let index = practiceStart+slot
                if let a = practiceItem(practiceOrder[index])["flag"] {
                    addPracticeCell(name:"NativePractice\(slot)",asset:a,x:152+Double(slot*135),y:69,width:135,height:80,index:index)
                }
            }
            root.find("DIBBS_Back")?.properties["Enabled"] = practiceStart > 0
            root.find("DIBBS_Forward")?.properties["Enabled"] = practiceStart+5 < practiceOrder.count
        } else if section == "Shopping" {
            for slot in 0..<18 {
                let i = practiceStart+slot
                root.find("DIBButton\(slot+1)")?.properties["Visible"] = i < practiceOrder.count
                if i < practiceOrder.count, let a = practiceItem(practiceOrder[i])["button"] { replaceAsset(slot+6,a) }
            }
            root.find("DIBButton_Left")?.properties["Visible"] = practiceStart > 0
            root.find("DIBButton_Right")?.properties["Visible"] = practiceStart+18 < practiceOrder.count
        }
        updatePracticeCursor()
        needsDisplay = true
    }
    func updatePracticeCursor() {
        guard ["Words","Phrases","Countries"].contains(section), let cursor = root.find("DIBI_Cursor") else { return }
        let count = section == "Countries" ? 5 : 7
        cursor.properties["Visible"] = practiceIndex >= 0 && ((practiceStart..<practiceStart+count).contains(practiceIndex) || practiceShift != 0)
        if section == "Countries" { cursor.properties["Left"] = 152+(practiceIndex-practiceStart)*135 }
        else { cursor.properties["Top"] = 376+(practiceIndex-practiceStart)*32 }
    }
    func scrollPracticeViewport(by direction: Int) {
        let visible = section == "Countries" ? 5 : 7
        practiceStart = min(max(0,practiceStart+direction),max(0,practiceOrder.count-visible))
        updatePracticePage()
    }
    func beginPracticeScroll(_ direction: Int) {
        stopPracticeAudio()
        practiceScrollDirection = direction
        practiceScrollSerial += 1
        let hold = practiceScrollSerial
        let stride: CGFloat = section == "Countries" ? 135 : 32
        // 004fe0bc and 00515560 reduce each completed step by 100 ms.
        func step(_ ms: Int) {
            let from = practiceStart
            let shift = practiceShift
            scrollPracticeViewport(by:direction)
            guard from != practiceStart else { return }
            practiceMotionSerial += 1
            let motion = practiceMotionSerial
            let delta = shift + CGFloat(practiceStart-from)*stride
            let start = ProcessInfo.processInfo.systemUptime
            func tick() {
                guard motion == practiceMotionSerial, otherPractice else { return }
                let t = min(1,(ProcessInfo.processInfo.systemUptime-start)*1000/Double(ms))
                practiceShift = (delta * CGFloat(1-t)).rounded()
                updatePracticeCursor()
                needsDisplay = true
                if t < 1 {
                    DispatchQueue.main.asyncAfter(deadline:.now()+0.015) { tick() }
                } else if hold == practiceScrollSerial && practiceScrollDirection == direction {
                    step(max(100,ms-100))
                }
            }
            tick()
        }
        step(400)
    }
    func endPracticeScroll() {
        practiceScrollDirection = 0
        practiceScrollSerial += 1
    }
    func selectPractice(_ index: Int, play: Bool = true, animateGlobe: Bool = true, animateClock: Bool = false) {
        guard practiceOrder.indices.contains(index) else { return }
        practiceMotionSerial += 1; practiceShift = 0
        let previousIndex = practiceIndex
        if practiceIndex != index { stopPracticeCapture() }
        practiceIndex = index
        let id = practiceOrder[index], item = practiceItem(id)
        if section == "Numbers" {
            // 005178d0 skips imports when the selected number is unchanged,
            // including a repeat after an earlier failed source-label import.
            if previousIndex == index {
                if play {
                    easyVoice = easyVoice == "m" ? "f" : "m"
                    playPractice([easyVoice])
                }
                return
            }
            // 005175c4 imports target, then source, then picture. A source
            // failure retains the old source/picture and their visibility.
            if let target = item["target"] { replaceAsset(2,target) }
            if let source = item["source"] as? [String:Any], let file = source["file"] as? String {
                let prepared = NSImage(contentsOf:resources.appendingPathComponent("assets/"+file))
                if localizedSourceImage(source,fallback:prepared,allowMissingFallback:false) == nil {
                    let path = (source["source"] as? String ?? "number label")
                        .replacingOccurrences(of:"sources/7source/",with:"sources/\(selectedSourceLanguage)source/")
                    needsDisplay = true
                    notice("Import of \(path) failed.")
                    return
                }
            }
        }
        for (i,key) in [(1,"source"),(2,"target")] { if let a = item[key] { replaceAsset(i,a) } }
        for name in ["DIBI_Source", "DIBI_Target"] { root.find(name)?.properties["Visible"] = true }
        if let a = item["picture"] {
            replaceAsset(section == "Countries" ? 8 : 3,a)
            for name in ["DIBI_Picture","DIBI_Image"] { root.find(name)?.properties["Visible"] = true }
        }
        if section == "Body" { displayBodyPart(id) }
        if section == "Countries", previousIndex != index || !animateGlobe {
            startCountryGlobe(for:id,animated:animateGlobe)
        }
        let size = section == "Shopping" ? 18 : (section == "Countries" ? 5 : 7)
        if section == "Countries", sequential || !((practiceStart..<practiceStart+size).contains(index)) {
            // 005155c8 keeps the automatically advanced flag near the fourth
            // position, shifting the five-flag viewport one item at a time.
            practiceStart = min(max(0,index-3),max(0,practiceOrder.count-size))
            updatePracticePage()
        } else if sequential && ["Words","Phrases"].contains(section) {
            // 004fe4c8 moves the list one row when the selection reaches row seven.
            practiceStart = min(max(0,index-5),max(0,practiceOrder.count-size))
            updatePracticePage()
        } else if ["Words","Phrases","Shopping"].contains(section) && !(practiceStart..<practiceStart+size).contains(index) {
            practiceStart = section == "Shopping" ? (index/size)*size : min((index/size)*size,max(0,practiceOrder.count-size)); updatePracticePage()
        }
        updatePracticeCursor()
        root.find("DIBButton_Record")?.properties["Enabled"] = true
        root.find("DIBButton_Play")?.properties["Enabled"] = practiceRecordingURL().map { FileManager.default.fileExists(atPath:$0.path) } ?? false
        if section == "Time", let times = practiceTables["time"] {
            if let pair = stride(from:1,to:times.count,by:2).first(where:{ times[$0] == id }) {
                setPracticeHour(pair/6+1)
                setTimePracticeFlash(phase:0)
                setTimePracticeClock(hour:practiceHour,minutes:times[pair-1],animated:animateClock)
            }
        }
        needsDisplay = true
        // Practice's picture/list path calls FUN_004e7b08 with selector 3.
        // Selector 3 alternates one speaker; it never queues both voices.
        if play {
            easyVoice = easyVoice == "m" ? "f" : "m"
            playPractice([easyVoice])
        }
    }
    func startCountryGlobe(for id: Int, animated: Bool) {
        // 00514b63 uses two equivalent cue positions one revolution apart.
        // Begin at the current movie position, including interrupted turns.
        let now = ProcessInfo.processInfo.systemUptime
        if let began = globeStarted, let range = globeCue {
            globePosition = min(range[1], range[0] + max(0,now-began))
        }
        globeTimer?.invalidate(); globeTimer = nil
        globeSerial += 1
        let serial = globeSerial
        globeStarted = nil; globeCue = nil
        root.find("EtCM_Globe")?.properties["Visible"] = false
        root.find("DIBI_Glass")?.properties["Visible"] = true
        needsDisplay = true
        guard animated, let cue = globeCues["cy\(id)"], cue.count == 2,
              cue[1] > cue[0], globeFrameCount > 0 else { return }
        if globePosition > cue[1] { globePosition = max(0,globePosition-Double(globeFrameCount)/(2*globeFPS)) }
        let target = globePosition <= cue[0] ? cue[0] : cue[1]
        let duration = target-globePosition
        guard duration >= 0.010 else { return }
        globeCue = [globePosition,target]; globeStarted = now
        root.find("EtCM_Globe")?.properties["Visible"] = true
        root.find("DIBI_Glass")?.properties["Visible"] = false
        // The global 25 Hz presenter timer cannot show every globe frame.
        globeTimer = Timer.scheduledTimer(withTimeInterval: 1/globeFPS, repeats: true) { [weak self] timer in
            guard let self, self.globeSerial == serial else { timer.invalidate(); return }
            self.needsDisplay = true
        }
        // Practice is not a game. The game-only later() helper discards this callback.
        DispatchQueue.main.asyncAfter(deadline:.now()+duration) { [weak self] in
            guard let self, self.screen == "TForm_CountriesPractice", self.globeSerial == serial else { return }
            self.globeTimer?.invalidate(); self.globeTimer = nil
            self.globePosition = target
            self.globeStarted = nil; self.globeCue = nil
            self.root.find("EtCM_Globe")?.properties["Visible"] = false
            self.root.find("DIBI_Glass")?.properties["Visible"] = true
            self.needsDisplay = true
        }
    }
    func setPracticeHour(_ hour: Int) {
        practiceHour = hour
        guard let times = practiceTables["time"] else { return }
        let minutes = stride(from:(hour-1)*6,to:hour*6,by:2).map { times[$0] }
        for m in stride(from:0,to:60,by:5) { root.find("DIBBS_Min\(m)")?.properties["Visible"] = minutes.contains(m) }
        needsDisplay = true
    }
    // 005198b4 uses whole degrees and centres both sprites at (511,434).
    func positionPracticeHands(_ total: Int) {
        practiceClockMinutes = total
        for (name,angle) in [("DIBI_LittleHand",total/2 % 360),("DIBI_BigHand",total*6 % 360)] {
            guard let hand = root.find(name) else { continue }
            hand.properties["Left"] = 511 - Int(hand.number("Width"))/2
            hand.properties["Top"] = 434 - Int(hand.number("Height"))/2
            hand.properties["PracticeRotation"] = Double(angle)
        }
        needsDisplay = true
    }
    // TForm_Screen creates the animation timer with 0x14 ms (004e79c4).
    static let practiceTickMilliseconds = 20

    // 004a6cdc measures elapsed milliseconds. 004a72d7 divides the signed
    // displacement before adding the start, truncating towards zero.
    static func clockMinute(from: Int, to: Int, elapsedMS: Int) -> Int {
        let duration = abs(to-from)*10
        guard elapsedMS < duration else { return to }
        return from + (to-from)*max(0,elapsedMS)/duration
    }
    func setTimePracticeClock(hour: Int, minutes: Int, animated: Bool = false, hourOnly: Bool = false) {
        practiceClockSerial += 1
        let serial = practiceClockSerial
        let from = practiceClockMinutes, target = hour*60 + minutes
        root.find("DIBI_LittleHand")?.properties["Visible"] = true
        root.find("DIBI_BigHand")?.properties["Visible"] = !hourOnly
        // 00519784 cancels any current movement and allows 10 ms per minute.
        guard animated, from != target else { positionPracticeHands(target); return }
        let start = DispatchTime.now()
        let interval = Self.practiceTickMilliseconds
        func tick() {
            guard practiceClockSerial == serial, screen == "TForm_TimePractice" else { return }
            let elapsed = Int((DispatchTime.now().uptimeNanoseconds-start.uptimeNanoseconds)/1_000_000)
            let value = Self.clockMinute(from:from,to:target,elapsedMS:elapsed)
            if value != practiceClockMinutes { positionPracticeHands(value) }
            if value != target {
                // Keep ticks anchored to the start, skipping any missed frames.
                let next = (elapsed/interval+1)*interval
                DispatchQueue.main.asyncAfter(deadline:start + .milliseconds(next)) { tick() }
            }
        }
        tick()
    }
    func setTimePracticeFlash(phase: Int) {
        timePracticeFlashPhase = phase
        timePracticeFlashVisible = true
        timePracticeFlashNext = ProcessInfo.processInfo.systemUptime + 0.5
        for name in ["DIBI_LeftBlue","DIBI_RightBlue"] { root.find(name)?.properties["Visible"] = phase == 1 }
        for name in ["DIBI_LeftRed","DIBI_RightRed"] { root.find(name)?.properties["Visible"] = phase == 2 }
        needsDisplay = true
    }
    func advanceTimePracticeFlash() {
        guard screen == "TForm_TimePractice", timePracticeFlashPhase != 0,
              ProcessInfo.processInfo.systemUptime >= timePracticeFlashNext else { return }
        timePracticeFlashVisible.toggle()
        timePracticeFlashNext = ProcessInfo.processInfo.systemUptime + 0.5
        let names = timePracticeFlashPhase == 1 ? ["DIBI_LeftBlue","DIBI_RightBlue"] : ["DIBI_LeftRed","DIBI_RightRed"]
        for name in names { root.find(name)?.properties["Visible"] = timePracticeFlashVisible }
        needsDisplay = true
    }
    func playPractice(_ voices: [String], picture: Bool = false) {
        guard practiceOrder.indices.contains(practiceIndex) else { return }
        guard practiceRecorder == nil else { return }
        // Invalidate pending microphone permission callbacks even before a player exists.
        stopPracticeCapture()
        // 004e7bea remembers explicit speaker choices for the next alternation.
        if let voice = voices.last { easyVoice = voice }
        audio?.stop(); audioGeneration += 1; audioCompletion = nil
        // NumbersPractice 00517994 plays NU for the illustration only.
        let prefix = section == "Numbers" && picture ? "nu" : practicePrefix
        audioQueue = voices.map { "\($0)\(prefix)\(practiceOrder[practiceIndex]).aif" }; playNextAudio()
    }
    func activatePractice(_ node: Element) -> Bool {
        let event = node.string("OnClick")
        if event == "DIBButton_RecordClick" || event == "Recordmixer1Click" { togglePracticeRecording(); return true }
        if event == "DIBButton_PlayClick" || event == "PlayMixer1Click" { playPracticeRecording(); return true }
        if event == "PracticeSelect" { stopPracticeAudio(); selectPractice(Int(node.number("Tag"))); return true }
        if event == "DIBI_FlagsClick", section == "Countries" {
            stopPracticeAudio()
            let index = Int(node.number("Tag")) - 1
            if practiceOrder.indices.contains(index) { selectPractice(index) }
            return true
        }
        if event == "DIBI_GlassClick", section == "Countries" {
            // 005155b0 calls 004e7b78 with selector 3 to repeat this country.
            stopPracticeAudio()
            guard practiceOrder.indices.contains(practiceIndex) else { return true }
            playPractice([easyVoice == "m" ? "f" : "m"])
            return true
        }
        if ["PracticePrevious","PracticeNext","DIBButton_LeftClick","DIBButton_RightClick"].contains(event) {
            stopPracticeAudio()
            let back = event == "PracticePrevious" || event.contains("Left")
            if section == "Shopping" {
                practiceStart = max(0,min(36,practiceStart+(back ? -18 : 18)))
                updatePracticePage()
            } else { scrollPracticeViewport(by:back ? -1 : 1) }
            return true
        }
        if event == "DIBButtonClick" || event == "DIBButtonStripClick" {
            stopPracticeAudio(); selectPractice((section == "Shopping" ? practiceStart : 0)+Int(node.number("Tag"))-1); return true
        }
        if event == "DIBBS_HourClick" {
            stopPracticeAudio(); let h = Int(node.number("Tag")); setPracticeHour(h); setTimePracticeClock(hour:h,minutes:0,hourOnly:true)
            // 00519718 turns off the flashing blue hour arrows and starts
            // Timer_Flash on the red minute pair.
            if timePracticeFlashPhase == 1 { setTimePracticeFlash(phase:2) }
            // The original Hour handler only moves the hands and reveals the
            // three minute choices; it does not select or speak a word until
            // DIBBS_MinClick is used.
            return true
        }
        if event == "DIBBS_MinClick", let times = practiceTables["time"] {
            stopPracticeAudio()
            let m = Int(node.number("Tag"))
            if let p = stride(from:(practiceHour-1)*6,to:practiceHour*6,by:2).first(where:{times[$0]==m}), let i = practiceOrder.firstIndex(of:times[p+1]) {
                // 00519784 disables Timer_Flash after accepting a minute.
                selectPractice(i,animateClock:true)
            }
            return true
        }
        if event == "DIBButton_SeqClick" {
            if sequential { stopPracticeAudio() }
            else { sequential = true; advancePracticeSequence() }
            return true
        }
        if event.contains("SpeakerClick") || ["DIBI_PictureClick","DIBI_TargetClick","DIBI_ImageClick","DIBImageClick"].contains(event) {
            // 004e7b78 only repeats a selected item. Numbers uses its own
            // -1 sentinel (00517a5c/00517a9c), so index zero is valid too.
            guard practiceOrder.indices.contains(practiceIndex) else { return true }
            stopPracticeAudio()
            let voices: [String]
            if event.contains("FemaleSpeaker") { voices = ["f"] }
            else if event.contains("MaleSpeaker") { voices = ["m"] }
            else { easyVoice = easyVoice == "m" ? "f" : "m"; voices = [easyVoice] }
            playPractice(voices,picture:event == "DIBI_PictureClick")
            return true
        }
        return false
    }
}
