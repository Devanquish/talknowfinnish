import AppKit

// Native drawing of TDeleteDlg (244 x 206).  The Windows form does not use a
// system message box: its question mark, bin lid and Tick/Cross strips are
// supplied by the course disc.
final class OriginalDeleteDialogView: NSView {
    override var isFlipped: Bool { true }
    let background: NSImage
    let lid: NSImage
    let tick: NSImage
    let cross: NSImage
    let completion: (Bool) -> Void
    var lidOpen = false
    var resolved = false

    init(background: NSImage, lid: NSImage, tick: NSImage, cross: NSImage,
         completion: @escaping (Bool) -> Void) {
        self.background = background; self.lid = lid; self.tick = tick; self.cross = cross
        self.completion = completion
        super.init(frame: NSRect(x:0,y:0,width:244,height:206))
        let confirm = OriginalStripButton(frame: NSRect(x:109,y:128,width:52,height:53), strip: tick)
        confirm.setAccessibilityLabel("Удалить ученика")
        confirm.target = self; confirm.action = #selector(confirmDeletion)
        addSubview(confirm)
        let cancel = OriginalStripButton(frame: NSRect(x:164,y:128,width:52,height:53), strip: cross)
        cancel.setAccessibilityLabel("Отмена удаления")
        cancel.target = self; cancel.action = #selector(cancelDeletion)
        cancel.keyEquivalent = "\u{1b}"
        addSubview(cancel)
    }
    required init?(coder: NSCoder) { fatalError("Not used") }
    override func cancelOperation(_ sender:Any?) {
        guard !resolved else { return }
        resolved = true; completion(false)
    }

    override func draw(_ dirtyRect: NSRect) {
        background.draw(in:bounds,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
        lid.draw(in:NSRect(x:35,y:36,width:66,height:69),from:NSRect(x:lidOpen ? 66 : 0,y:0,width:66,height:69),operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
    }

    @objc func confirmDeletion() {
        guard !resolved else { return }
            // TDeleteDlg_DIBBS_TickClick opens the lid, repaints, waits 250
            // ms, then returns the affirmative modal result.
            resolved = true; lidOpen = true; needsDisplay = true
            for button in subviews.compactMap({ $0 as? NSButton }) { button.isEnabled = false }
            DispatchQueue.main.asyncAfter(deadline:.now()+0.25) { [completion] in completion(true) }
    }
    @objc func cancelDeletion() { cancelOperation(nil) }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { cancelOperation(nil) }
        else { super.keyDown(with:event) }
    }
    override var acceptsFirstResponder: Bool { true }
}

struct LearnerProfile: Codable {
    var id: String
    var name: String
    var createdAt: Date
    var lastUsed: Date
    var sessions: Int
    // The persisted key is retained for compatibility with earlier native
    // builds, but its values model the EXE score matrix: the most recent
    // completed result for each course/mode, not a personal-best table.
    var bestScores: [String: Int]
    var adaptiveWeights: [String: [String: Int]]?
    // FUN_00548d78 aggregates only the four scored matrix columns: Easy,
    // Hard, Quiz Easy and Quiz Hard. Practice/Speak completion markers are
    // state flags and must not inflate Records or Award totals.
    var total: Int {
        bestScores.reduce(0) { sum, entry in
            let key = entry.key
            let scored = key.contains("Easy") || key.contains("Hard")
            return sum + (scored ? max(0, entry.value) : 0)
        }
    }
}

extension CourseView {
    private func sectionProgressKeys(_ topic: String) -> [String] {
        let shared = topic == "Words" || topic == "Phrases"
        return [
            "TForm_\(topic)Practice", "TForm_Speak-\(topic)",
            shared ? "TForm_WordsEasy-\(topic)" : "TForm_\(topic)Easy",
            shared ? "TForm_WordsHard-\(topic)" : "TForm_\(topic)Hard",
            "TForm_Print-\(topic)"
        ]
    }

    func configureMenuProgressLights() {
        // 0050de54 groups the lights by topic. 0050da54 reads columns
        // 0...4 only. Quiz results are stored separately in columns 5 and 6.
        let scores = currentLearner?.bestScores ?? [:]
        for (row, topic) in sections.dropLast().enumerated() {
            let keys = sectionProgressKeys(topic)
            for (column,key) in keys.enumerated() {
                root.find("DIBIS_Light\(row*5+column+1)")?.properties["Visible"] = (scores[key] ?? -1) >= 0
            }
        }
    }

    // 004f7abc writes a zero in column 4 after the print job completes.
    func finishStudyPrint(success: Bool, topic: String, learnerID: String?) {
        guard success, let learnerID, sections.dropLast().contains(topic),
              let index = learnerProfiles.firstIndex(where: { $0.id == learnerID }) else { return }
        let key = "TForm_Print-"+topic
        guard learnerProfiles[index].bestScores[key] != 0 else { return }
        learnerProfiles[index].bestScores[key] = 0
        saveLearnerProfiles()
    }

    // The original Quit handlers write participation only after selection.
    // Food uses selectedFood instead of the shared practiceIndex.
    func recordPracticeProgress() {
        guard screen.hasSuffix("Practice"), practiceSelectedID != nil,
              let index = learnerProfiles.firstIndex(where: { $0.id == currentProfileID }),
              learnerProfiles[index].bestScores[screen] == nil else { return }
        learnerProfiles[index].bestScores[screen] = 0
        saveLearnerProfiles()
    }

    func configureSectionMenuScores() {
        // FUN_004ea1a0 supplies each TForm_SubMenu with the last Easy and
        // Hard result (matrix columns 2 and 3). Labels stay hidden until a
        // result exists; zero is still a real result.
        let menuSection = screen
            .replacingOccurrences(of:"TForm_",with:"")
            .replacingOccurrences(of:"Menu",with:"")
        let scores = currentLearner?.bestScores ?? [:]
        let values = sectionProgressKeys(menuSection).map { scores[$0].flatMap { $0 >= 0 ? $0 : nil } }
        // 004ea1c7...004ea217 checks columns 0, 1 and 4 for nonnegative values.
        root.find("DIBI_PracticeTick")?.properties["Visible"] = values[0] != nil
        root.find("DIBI_SpeakTick")?.properties["Visible"] = values[1] != nil
        root.find("DIBI_PrintTick")?.properties["Visible"] = values[4] != nil
        let easy = values[2], hard = values[3]
        // The original white captions require their separate purple discs.
        root.find("DIBI_EasyScore")?.properties["Visible"] = easy != nil
        root.find("DIBI_HardScore")?.properties["Visible"] = hard != nil
        root.find("Label_EasyScore")?.properties["Caption"] = easy.map(String.init) ?? "0"
        root.find("Label_EasyScore")?.properties["Visible"] = easy != nil
        root.find("Label_HardScore")?.properties["Caption"] = hard.map(String.init) ?? "0"
        root.find("Label_HardScore")?.properties["Visible"] = hard != nil
    }

    var currentLearner: LearnerProfile? {
        learnerProfiles.first { $0.id == currentProfileID }
    }

    var learnerStoreURL: URL {
        if diagnosticLaunch { return diagnosticDirectory.appendingPathComponent("learners.json") }
        return FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0]
            .appendingPathComponent("EuroTalk Finnish Native",isDirectory:true)
            .appendingPathComponent("learners.json")
    }

    func loadLearnerProfiles() {
        do { learnerProfiles = try LearnerStore.load(learnerStoreURL) }
        catch {
            learnerStoreWritable = false
            notice("Не удалось прочитать сохранённые результаты. Файл оставлен без изменений; сохранение отключено до исправления файла и перезапуска приложения.\n" + learnerStoreURL.path)
        }
        let selected = coursePreferences.string(forKey:"SelectedLearnerID")
        currentProfileID = learnerProfiles.contains(where:{$0.id == selected}) ? selected : learnerProfiles.first?.id
    }

    func saveLearnerProfiles() {
        do {
            guard learnerStoreWritable else {
                notice("Сохранение отключено: исходный файл результатов не удалось прочитать. Он оставлен без изменений."); return
            }
            try LearnerStore.save(learnerProfiles,to:learnerStoreURL)
            coursePreferences.set(currentProfileID,forKey:"SelectedLearnerID")
        } catch { notice("Не удалось сохранить результаты: \(error.localizedDescription)") }
    }

    func selectLearner(_ index: Int) {
        guard learnerProfiles.indices.contains(index) else { return }
        currentProfileID = learnerProfiles[index].id
        learnerProfiles[index].sessions += 1
        learnerProfiles[index].lastUsed = Date()
        recordSelectedIndex = index
        saveLearnerProfiles()
        configureRecordsScreen()
    }

    func requestNewLearnerName(fromRecords:Bool = false) {
        typeNameFromRecords = fromRecords
        // Local Start's original state 2 checks the learner count at
        // 00545b4a: zero -> TypeName mode 1, otherwise ChooseName.
        show(fromRecords || learnerProfiles.isEmpty ? "TForm_TypeName" : "TForm_ChooseName")
    }

    func configureNameEntry() {
        if screen == "TForm_TypeName", typeNameFromRecords,
           let data = try? Data(contentsOf:resources.appendingPathComponent("name-entry.json")),
           let assets = try? JSONSerialization.jsonObject(with:data) as? [String:[String:Any]],
           let instructions = assets["records"] {
            root.find("DIBI_Help")?.properties["NativeAsset"] = instructions
        }
        // ChooseName.FormCreate 0050c1d4 always opens at the top and
        // selects the only existing learner without starting a session.
        nameListOffset = 0
        nameSelectedIndex = screen == "TForm_ChooseName" && learnerProfiles.count == 1 ? 0 : nil
        if screen == "TForm_ChooseName" {
            // Start (00545b3c) prepares the same score order as Records.
            refreshRecordOrder()
            scrollNameList(by:0)
        }
        guard nameEntry == nil else {
            nameEntry?.stringValue = ""; layoutNameEntry(); updateNameConfirmation(); return
        }
        let field = NSTextField(frame:.zero)
        field.font = NSFont(name:"Arial",size:18) ?? NSFont.systemFont(ofSize:18)
        field.isBezeled = false
        field.isBordered = false
        field.focusRingType = .none
        field.drawsBackground = true
        field.backgroundColor = .white
        field.target = self
        field.delegate = self
        field.action = #selector(submitNameEntry(_:))
        nameEntry = field
        addSubview(field)
        layoutNameEntry()
        updateNameConfirmation()
        DispatchQueue.main.async { [weak self] in
            guard self?.nameEntry === field, !field.isHidden else { return }
            self?.window?.makeFirstResponder(field)
        }
    }

    func layoutNameEntry() {
        guard let field=nameEntry else { return }
        let scale=canvasScale
        guard let edit = root.find("Edit_Name") else { return }
        field.font = NSFont(name:edit.string("Font.Name"),size:abs(edit.number("Font.Height",26))*scale)
        field.frame=NSRect(x:origin.x+edit.number("Left")*scale,y:origin.y+edit.number("Top")*scale,width:edit.number("Width")*scale,height:edit.number("Height")*scale)
    }

    func controlTextDidChange(_ notification:Notification) {
        guard let field = notification.object as? NSTextField, field === nameEntry else { return }
        let maximum = Int(root.find("Edit_Name")?.number("MaxLength",24) ?? 24)
        if maximum > 0 && field.stringValue.count > maximum {
            field.stringValue = String(field.stringValue.prefix(maximum))
        }
        if !field.stringValue.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty { nameSelectedIndex = nil }
        updateNameConfirmation(allowSelection:false)
    }

    // The Windows first-start path persists an empty [Student] entry.
    private var allowsUnnamedFirstLearner: Bool {
        screen == "TForm_TypeName" && !typeNameFromRecords && learnerProfiles.isEmpty
    }

    func updateNameConfirmation(allowSelection:Bool = true) {
        let entered = nameEntry?.stringValue.trimmingCharacters(in:.whitespacesAndNewlines) ?? ""
        let selected = allowSelection && screen == "TForm_ChooseName" && nameSelectedIndex.map { learnerProfiles.indices.contains($0) } == true
        root.find("DIBBS_Button")?.properties["Enabled"] = allowsUnnamedFirstLearner || !entered.isEmpty || selected
        needsDisplay = true
    }

    func removeNameEntry() {
        nameEntry?.removeFromSuperview(); nameEntry=nil; nameSelectedIndex=nil
    }

    @objc func submitNameEntry(_ sender: Any?) {
        // Both original Enter handlers invoke the button only when enabled.
        if let confirm = root.find("DIBBS_Button") { activate(confirm) }
    }

    func completeNameSelection() {
        let entered=nameEntry?.stringValue.trimmingCharacters(in:.whitespacesAndNewlines) ?? ""
        let selected = nameSelectedIndex.flatMap { learnerProfiles.indices.contains($0) ? learnerProfiles[$0] : nil }
        if entered.isEmpty, let selected=selected {
            currentProfileID=selected.id
            selectLearner(learnerProfiles.firstIndex(where:{$0.id == selected.id})!)
            show("TForm_Menu"); return
        }
        guard allowsUnnamedFirstLearner || !entered.isEmpty else { notice("Введите имя или выберите ученика из списка."); return }
        // 0054718c calls 00409514 (CompareStringA, NORM_IGNORECASE).
        if learnerProfiles.contains(where: {
            $0.name.compare(entered, options: .caseInsensitive, locale: .current) == .orderedSame
        }) {
            // 0054718c only appends a typed name that is absent from the
            // student list.  The caller beeps and clears its edit control on
            // a case-insensitive duplicate; selecting that learner remains a list
            // action rather than silently entering the course.
            if !diagnosticLaunch { NSSound.beep() }
            nameEntry?.stringValue = ""; updateNameConfirmation(); return
        }
        let now=Date()
        let returnToRecords = screen == "TForm_TypeName" && typeNameFromRecords
        let profile=LearnerProfile(id:UUID().uuidString,name:entered,createdAt:now,lastUsed:now,sessions:returnToRecords ? 0 : 1,bestScores:[:])
        learnerProfiles.append(profile); currentProfileID=profile.id; recordSelectedIndex=learnerProfiles.count-1
        let firstStart = screen == "TForm_TypeName" && !returnToRecords
        saveLearnerProfiles()
        show(returnToRecords ? "TForm_Records" : (firstStart ? "TForm_NewUser" : "TForm_Menu"))
    }

    func renderChooseNameList() {
        let paragraph = NSMutableParagraphStyle(); paragraph.lineBreakMode = .byTruncatingTail
        let pixels = recordsPixelOffset()
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSRect(x:398,y:143,width:188,height:216).clip()
        for (offset,index) in recordOrder.dropFirst(pixels / 18).prefix(13).enumerated() {
            let profile = learnerProfiles[index]
            let rect = NSRect(x:398,y:143+offset*18-pixels%18,width:188,height:18)
            // 0050c034 uses bold red lettering on the original white list.
            let selected = index == nameSelectedIndex
            let font = NSFont(name:selected ? "Arial Bold" : "Arial",size:16) ?? NSFont.systemFont(ofSize:16)
            profile.name.draw(in:rect,withAttributes:[.font:font,.foregroundColor:selected ? NSColor.red : NSColor.black,.paragraphStyle:paragraph])
        }
    }

    func scrollNameList(by direction: Int) {
        nameListOffset = min(max(0, nameListOffset + direction), max(0, learnerProfiles.count - 12))
        root.find("DIBBS_Up")?.properties["Enabled"] = nameListOffset > 0
        root.find("DIBBS_Down")?.properties["Enabled"] = nameListOffset + 12 < learnerProfiles.count
        needsDisplay = true
    }

    func handleChooseNameEvent(_ event:String) -> Bool {
        switch event {
        case "DIBI_ListDblClick":
            // 0050c92c confirms the first click without picking a row again.
            submitNameEntry(nil)
            return true
        case "DIBI_ListClick":
            let row = (Int(lastClickPoint.y-143)+recordsPixelOffset())/18
            if (143..<359).contains(lastClickPoint.y), let index = recordOrder[safe:row] {
                nameSelectedIndex=index; nameEntry?.stringValue=""; updateNameConfirmation()
            }
            return true
        case "DIBBS_UpMouseDown":
            scrollNameList(by:-1); return true
        case "DIBBS_DownMouseDown":
            scrollNameList(by:1); return true
        case "DIBBS_ButtonClick": completeNameSelection(); return true
        case "DIBBS_ExitClick":
            // 0050c514 returns to state 1 (Start), including returning users.
            show("TForm_StartNew"); return true
        default: return false
        }
    }

    func recordGameResult() {
        // Original game Stop handlers save only after an accepted answer;
        // replaying the question or merely opening the form is insufficient.
        if isNativeGame && !gameHasAnswered { return }
        if currentProfileID == nil {
            let now = Date()
            let profile = LearnerProfile(id:UUID().uuidString,name:"Ученик",createdAt:now,lastUsed:now,sessions:1,bestScores:[:])
            learnerProfiles.append(profile)
            currentProfileID = profile.id
        }
        guard let index = learnerProfiles.firstIndex(where:{$0.id == currentProfileID}) else { return }
        let game: String
        if screen.hasPrefix("TForm_Quiz") { game = "\(screen)-\(quizCategory)" }
        else if ["TForm_WordsEasy","TForm_WordsHard"].contains(screen) { game = "\(screen)-\(section)" }
        else { game = screen }
        // FUN_00548b68 writes the supplied result directly into the
        // [section, mode] matrix and recomputes the aggregate.  It does not
        // compare against an earlier high score.
        learnerProfiles[index].bestScores[game] = gameScore
        saveAdaptiveWeights(for:section,at:index)
        if screen == "TForm_QuizEasy" || screen == "TForm_QuizHard" {
            saveQuizAdaptiveWeights(at: index)
        }
        learnerProfiles[index].lastUsed = Date()
        saveLearnerProfiles()
    }

    func restoredAdaptiveWeights(for section:String) -> [Int:Int] {
        guard let stored=currentLearner?.adaptiveWeights?[section] else { return [:] }
        return LearnerStore.normalizedWeights(stored)
    }

    func restoreAdaptiveWeights(for section:String) {
        let values=restoredAdaptiveWeights(for:section)
        switch section {
        case "Food": weights=values
        case "Words": wordsWeights=values
        case "Phrases": phraseWeights=values
        case "Colours": coloursWeights=values
        case "Body": bodyWeights=values
        case "Numbers": numberWeights=values
        case "Time": timeWeights=values
        case "Shopping": shoppingWeights=values
        case "Countries": countriesWeights=values
        default: break
        }
    }

    func saveAdaptiveWeights(for section:String,at profileIndex:Int) {
        let values:[Int:Int]
        switch section {
        case "Food": values=weights
        case "Words": values=wordsWeights
        case "Phrases": values=phraseWeights
        case "Colours": values=coloursWeights
        case "Body": values=bodyWeights
        case "Numbers": values=numberWeights
        case "Time": values=timeWeights
        case "Shopping": values=shoppingWeights
        case "Countries": values=countriesWeights
        default: return
        }
        learnerProfiles[profileIndex].adaptiveWeights = learnerProfiles[profileIndex].adaptiveWeights ?? [:]
        learnerProfiles[profileIndex].adaptiveWeights?[section] = Dictionary(uniqueKeysWithValues: values.map { (String($0.key),$0.value) })
    }

    // State 4 (005459d0) uses the Award ranking (0054709c / 004c0670).
    // Only sort the view. Profile actions must address the stored learner.
    func rankedLearnerIndices() -> [Int] {
        let totals = learnerProfiles.map { $0.total }
        var indices = Array(learnerProfiles.indices)
        // 004c06a4 -> VMT +94 -> 0042146c -> 00421360. Equal scores
        // swap too. Caching the pivot score follows its index through swaps.
        var ranges = [(0, indices.count-1)]
        while let (low, high) = ranges.popLast() {
            guard low < high else { continue }
            let pivot = totals[indices[(low+high)/2]]
            var left = low, right = high
            while left <= right {
                while totals[indices[left]] > pivot { left += 1 }
                while totals[indices[right]] < pivot { right -= 1 }
                if left <= right {
                    indices.swapAt(left,right)
                    left += 1
                    right -= 1
                }
            }
            if left < high { ranges.append((left,high)) }
            if low < right { ranges.append((low,right)) }
        }
        return indices
    }

    func refreshRecordOrder() {
        recordOrder = rankedLearnerIndices()
    }

    func configureRecordsScreen() {
        guard screen == "TForm_Records" else { return }
        scrollRecords(by:0)
        let total = learnerProfiles[safe:recordSelectedIndex]?.total ?? 0
        for (medal,threshold) in [("Bronze",900),("Silver",1200),("Gold",1500)] {
            root.find("DIBI_"+medal)?.properties["Visible"] = total >= threshold
        }
        root.find("DIBBS_Delete")?.properties["Enabled"] = learnerProfiles.indices.contains(recordSelectedIndex)
        if let selected = learnerProfiles[safe:recordSelectedIndex] {
            root.find("Label_Name")?.properties["Caption"] = selected.name
            root.find("Label_Score")?.properties["Caption"] = String(selected.total)
            root.find("Label_Sessions")?.properties["Caption"] = String(selected.sessions)
            let date = DateFormatter(); date.dateStyle = .short; date.timeStyle = .none
            root.find("Label_LastUsed")?.properties["Caption"] = date.string(from:selected.lastUsed)
            // FUN_00527978 swaps the initially embedded gold image for the
            // learner's current medal and hides the control below 900.
            let medal = selected.total < 1200 ? "bronze" : (selected.total < 1500 ? "silver" : "gold")
            let medalURL = resources.appendingPathComponent("records-medals.json")
            if let data = try? Data(contentsOf:medalURL),
               let medals = try? JSONSerialization.jsonObject(with:data) as? [String:[String:Any]],
               let asset = medals[medal] {
                root.find("DIBI_BigAward")?.properties["NativeAsset"] = asset
            }
            root.find("DIBI_BigAward")?.properties["Visible"] = selected.total >= 900
        } else {
            for name in ["Label_Name","Label_Score","Label_Sessions","Label_LastUsed"] {
                root.find(name)?.properties["Caption"] = ""
            }
            root.find("DIBI_BigAward")?.properties["Visible"] = false
        }
        root.find("DIBI_Cover")?.properties["Visible"] = !learnerProfiles.indices.contains(recordSelectedIndex)
        needsDisplay = true
    }

    func renderRecordsNames() {
        let paragraph = NSMutableParagraphStyle(); paragraph.lineBreakMode = .byTruncatingTail
        let pixels = recordsPixelOffset()
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSRect(x:226,y:253,width:188,height:216).clip()
        let visible = recordOrder.dropFirst(pixels / 18).prefix(13)
        for (offset,index) in visible.enumerated() {
            let profile = learnerProfiles[index]
            let rect = NSRect(x:226,y:253+offset*18-pixels%18,width:188,height:18)
            // 005271f0 highlights the current learner in bold red.
            let selected = index == recordSelectedIndex
            let font = NSFont(name:selected ? "Arial Bold" : "Arial",size:16) ?? NSFont.systemFont(ofSize:16)
            profile.name.draw(in:rect,withAttributes:[.font:font,.foregroundColor:selected ? NSColor.red : NSColor.black,.paragraphStyle:paragraph])
        }
    }

    func scrollRecords(by direction: Int) {
        recordsOffset = min(max(0, recordsOffset + direction), max(0, learnerProfiles.count - 12))
        root.find("DIBBS_Up")?.properties["Enabled"] = recordsOffset > 0
        root.find("DIBBS_Down")?.properties["Enabled"] = recordsOffset + 12 < learnerProfiles.count
        needsDisplay = true
    }

    // ChooseName 0050c5b8 and Records 00527820 share timing but have separate offsets.
    private var activeListOffset: Int { screen == "TForm_ChooseName" ? nameListOffset : recordsOffset }

    func recordsPixelOffset(now: Double = ProcessInfo.processInfo.systemUptime) -> Int {
        guard let motion = recordsMotion else { return activeListOffset * 18 }
        let fraction = min(1,max(0,(now-motion.start)*1000/Double(motion.milliseconds)))
        return motion.origin + Int(Double(activeListOffset*18-motion.origin)*fraction)
    }

    private func moveRecordsRow(_ direction:Int, now:Double, milliseconds:Int) {
        let origin = recordsPixelOffset(now:now)
        if screen == "TForm_ChooseName" { scrollNameList(by:direction) }
        else { scrollRecords(by:direction) }
        recordsMotion = origin == activeListOffset*18 ? nil : (origin, now, milliseconds)
    }

    func beginRecordsScroll(_ direction:Int, now:Double = ProcessInfo.processInfo.systemUptime) {
        recordsScrollDirection = direction
        moveRecordsRow(direction,now:now,milliseconds:400)
    }

    func advanceRecordsScroll(now:Double = ProcessInfo.processInfo.systemUptime) {
        guard screen == "TForm_Records" || screen == "TForm_ChooseName", let motion = recordsMotion else { return }
        needsDisplay = true
        let deadline = motion.start + Double(motion.milliseconds)/1000
        guard now >= deadline else { return }
        recordsMotion = nil
        // 00527820 decreases the duration after each completed row.
        if recordsScrollDirection != 0 {
            moveRecordsRow(recordsScrollDirection,now:deadline,milliseconds:max(100,motion.milliseconds-100))
        }
    }

    func endRecordsScroll() {
        recordsScrollDirection = 0
    }

    func deleteConfirmedLearner(id:String) throws {
        guard let index = learnerProfiles.firstIndex(where:{ $0.id == id }),
              let row = recordOrder.firstIndex(of:index) else { return }
        guard learnerStoreWritable else { throw CocoaError(.fileWriteNoPermission) }
        var remaining = learnerProfiles
        remaining.remove(at:index)
        // Keep the displayed selection and preferences intact on a failed write.
        try LearnerStore.save(remaining,to:learnerStoreURL)
        learnerProfiles = remaining
        refreshRecordOrder()
        if currentProfileID == id { currentProfileID = remaining.first?.id }
        coursePreferences.set(currentProfileID,forKey:"SelectedLearnerID")
        // 00527de0 retains the ranked row unless it was the last one.
        recordSelectedIndex = recordOrder[safe:row] ?? -1
        configureRecordsScreen()
    }

    func showOriginalDeleteDialog(for index: Int) {
        guard let window, let panel = makeDeletePanel(for:index) else { return }
        window.beginSheet(panel)
        panel.makeFirstResponder(panel.contentView)
    }

    func makeDeletePanel(for index:Int) -> NSPanel? {
        guard learnerProfiles.indices.contains(index) else { return nil }
        guard let images = forms["TDeleteDlg"]?["imageLists"] as? [String: [[String: Any]]],
              let entries = images["DIBVIL_Delete"], entries.count == 4,
              let backgroundFile = entries[0]["file"] as? String,
              let crossFile = entries[1]["file"] as? String,
              let tickFile = entries[2]["file"] as? String,
              let lidFile = entries[3]["file"] as? String,
              let background = NSImage(contentsOf:resources.appendingPathComponent("assets/"+backgroundFile)),
              let cross = NSImage(contentsOf:resources.appendingPathComponent("assets/"+crossFile)),
              let tick = NSImage(contentsOf:resources.appendingPathComponent("assets/"+tickFile)),
              let lid = NSImage(contentsOf:resources.appendingPathComponent("assets/"+lidFile)) else {
            return nil
        }
        let learnerID = learnerProfiles[index].id
        weak var dialog: NSPanel?
        let view = OriginalDeleteDialogView(background:background,lid:lid,tick:tick,cross:cross) { [weak self] confirmed in
            guard let self, let dialog else { return }
            dialog.sheetParent?.endSheet(dialog); dialog.orderOut(nil)
            guard confirmed else { return }
            do { try self.deleteConfirmedLearner(id:learnerID) }
            catch { self.notice("Не удалось удалить ученика. Список сохранён без изменений. " + error.localizedDescription) }
        }
        let panel = NSPanel(contentRect:view.bounds,styleMask:[.borderless],backing:.buffered,defer:false)
        panel.isReleasedWhenClosed = false; panel.contentView = view; dialog = panel
        return panel
    }

    func handleRecordsEvent(_ event: String) -> Bool {
        switch event {
        case "DIBI_ListClick":
            let row = (Int(lastClickPoint.y-253)+recordsPixelOffset())/18
            if (253..<469).contains(lastClickPoint.y), let index = recordOrder[safe:row] {
                recordSelectedIndex = index
                configureRecordsScreen()
            }
            return true
        case "DIBBS_UpMouseDown":
            // 005278e0/00527924 move the twelve-row Records viewport one
            // row per arrow action (with repeat while held), not one page.
            scrollRecords(by:-1); return true
        case "DIBBS_DownMouseDown":
            scrollRecords(by:1); return true
        case "DIBBS_CreateClick":
            requestNewLearnerName(fromRecords:true); return true
        case "DIBBS_FlagClick":
            // 00527da0 opens the language picker with return state 4.
            languageReturnScreen = screen
            show("TForm_Language")
            return true
        case "DIBBS_DeleteClick":
            showOriginalDeleteDialog(for:recordSelectedIndex)
            return true
        case "DIBBS_ExitClick": show("TForm_StartNew"); return true
        case "DIBBS_PrintClick": printLearnerRecords(); return true
        default: return false
        }
    }
}

private extension Collection {
    subscript(safe index: Index) -> Self.Element? { indices.contains(index) ? self[index] : nil }
}
