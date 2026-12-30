import AppKit

extension CourseView {
    func runNameEntryChecks(to folder:URL) throws {
        func require(_ value:Bool,_ message:String) throws {
            if !value { throw NSError(domain:"NameEntryCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        learnerProfiles = []; currentProfileID = nil
        requestNewLearnerName()
        submitNameEntry(nil)
        try require(screen == "TForm_NewUser" && currentLearner?.name == "" && currentLearner?.sessions == 1,
                    "TypeName accepts an unnamed first session")
        learnerProfiles = []; currentProfileID = nil
        show("TForm_StartNew")
        guard let start = root.find("DIBBS_Start") else { throw NSError(domain:"NameEntryCheck",code:9) }
        activate(start)
        try require(screen == "TForm_TypeName" && !typeNameFromRecords,"First local Start uses TypeName mode 1")
        try require(helpContent()?.tiffRepresentation == helpContent(page:37)?.tiffRepresentation && helpContent() != nil,"First name entry uses help 37")
        guard let firstCancel = root.find("DIBBS_Exit") else { throw NSError(domain:"NameEntryCheck",code:13) }
        activate(firstCancel)
        try require(screen == "TForm_StartNew" && learnerProfiles.isEmpty,"First-name cancellation returns to Start without creating learner")
        guard let restart = root.find("DIBBS_Start") else { throw NSError(domain:"NameEntryCheck",code:14) }
        activate(restart)
        guard let firstField = nameEntry else { throw NSError(domain:"NameEntryCheck",code:10) }
        firstField.stringValue = "First learner"
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:firstField))
        submitNameEntry(nil)
        try require(screen == "TForm_NewUser" && currentLearner?.sessions == 1,"First learner sees NewUser")
        try require(root.find("Label_Name")?.properties["Visible"] as? Bool == true && root.find("Label_Name")?.properties["Caption"] as? String == "First learner","NewUser displays learner name")
        try exportSnapshot(to:folder.appendingPathComponent("new-user.png").path)
        guard let help = root.find("DIBBS_Help") else { throw NSError(domain:"NewUserHelp",code:1) }
        activate(help)
        guard let view = helpPanel?.contentView,
              let close = view.subviews.first as? OriginalStripButton,
              let rep = view.bitmapImageRepForCachingDisplay(in:view.bounds) else {
            throw NSError(domain:"NewUserHelp",code:2)
        }
        view.cacheDisplay(in:view.bounds,to:rep)
        guard let png = rep.representation(using:.png,properties:[:]) else { throw NSError(domain:"NewUserHelp",code:3) }
        try png.write(to:folder.appendingPathComponent("intro-help.png"))
        close.performClick(nil)
        try require(helpPanel == nil && screen == "TForm_Menu" && currentLearner?.sessions == 1,"Intro help returns to Menu")
        show("TForm_StartNew")
        guard let returningStart = root.find("DIBBS_Start") else { throw NSError(domain:"NameEntryCheck",code:11) }
        activate(returningStart)
        try require(screen == "TForm_ChooseName","Returning local Start uses ChooseName")
        try require(nameSelectedIndex == 0 && canActivate(root.find("DIBBS_Button")!) && currentLearner?.sessions == 1,"Only learner is ready without login")
        try require(!canActivate(root.find("DIBBS_Up")!) && !canActivate(root.find("DIBBS_Down")!), "Single row disables scrolling")
        try exportSnapshot(to:folder.appendingPathComponent("single-learner.png").path)
        func pointer(_ type:NSEvent.EventType, x:CGFloat) throws -> NSEvent {
            let pt = CGPoint(x:origin.x+x*canvasScale,y:origin.y+482*canvasScale)
            guard let event = NSEvent.mouseEvent(with:type,location:convert(pt,to:nil),modifierFlags:[],
                timestamp:ProcessInfo.processInfo.systemUptime,windowNumber:window?.windowNumber ?? 0,
                context:nil,eventNumber:1,clickCount:1,pressure:1) else { throw NSError(domain:"NamePointer",code:1) }
            return event
        }
        mouseDown(with:try pointer(.leftMouseDown,x:795))
        try require(pressed == "DIBBS_Button","ChooseName arrow hit")
        try exportSnapshot(to:folder.appendingPathComponent("single-learner-down.png").path)
        mouseUp(with:try pointer(.leftMouseUp,x:900))
        try require(screen == "TForm_ChooseName" && currentLearner?.sessions == 1,"Release outside cancels confirmation")
        guard let returningCancel = root.find("DIBBS_Exit") else { throw NSError(domain:"NameEntryCheck",code:15) }
        activate(returningCancel)
        try require(screen == "TForm_StartNew","Returning-name cancellation returns to Start")
        show("TForm_StartNew")
        guard let records = root.find("DIBBS_Records") else { throw NSError(domain:"NameEntryCheck",code:12) }
        activate(records)
        try require(screen == "TForm_Records","Student Records remains a separate action")
        let now = Date()
        learnerProfiles = [LearnerProfile(id:"name-check",name:String(repeating:"Длинное имя äö ",count:5),createdAt:now,lastUsed:now,sessions:1,bestScores:[:])]
        learnerProfiles.append(LearnerProfile(id:"second",name:"Second",createdAt:now,lastUsed:now,sessions:0,bestScores:[:]))
        currentProfileID = nil
        show("TForm_ChooseName")
        guard let field = nameEntry, let confirm = root.find("DIBBS_Button") else { throw NSError(domain:"NameEntryCheck",code:2) }
        func clickRow(_ y: Double, count: Int) throws {
            let canvas = NSImage(size:bounds.size)
            canvas.lockFocusFlipped(true)
            displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
            canvas.unlockFocus()
            let point = convert(NSPoint(x:origin.x+410*canvasScale,y:origin.y+y*canvasScale),to:nil)
            for kind in [NSEvent.EventType.leftMouseDown,.leftMouseUp] {
                guard let e = NSEvent.mouseEvent(with:kind, location:point, modifierFlags:[], timestamp:0,
                    windowNumber:window?.windowNumber ?? 0, context:nil, eventNumber:1, clickCount:count, pressure:1)
                    else { throw NSError(domain:"NameEntryCheck",code:16) }
                if kind == .leftMouseDown { mouseDown(with:e) } else { mouseUp(with:e) }
            }
        }
        try clickRow(300,count:1)
        try clickRow(300,count:2)
        try require(screen == "TForm_ChooseName" && nameSelectedIndex == nil && !canActivate(confirm),
                    "Empty double-click leaves disabled chooser alone")
        func type(_ value:String) {
            field.stringValue = value
            controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:field))
        }
        try require(!canActivate(confirm),"Empty name disables confirmation")
        submitNameEntry(nil)
        try require(screen == "TForm_ChooseName" && currentProfileID == nil,"Enter on an empty name is inert")
        type("   ")
        try require(!canActivate(confirm),"Whitespace disables confirmation")
        lastClickPoint = NSPoint(x:410,y:150)
        _ = handleChooseNameEvent("DIBI_ListClick")
        try require(canActivate(confirm) && recordOrder == [1,0] && nameSelectedIndex == 1,"First tied row selects second stored learner")
        type("  ")
        try require(!canActivate(confirm),"Whitespace edit disables confirmation even after list selection")
        submitNameEntry(nil)
        try require(screen == "TForm_ChooseName" && currentProfileID == nil,"Enter cannot bypass disabled confirmation")
        type("Новый ученик äö")
        try require(canActivate(confirm) && nameSelectedIndex == nil,"Typing clears list selection and enables confirmation")
        try exportSnapshot(to:folder.appendingPathComponent("choose-name.png").path)
        type(String(repeating:"ä",count:30))
        try require(field.stringValue.count == 24,"Original name length limit")
        type("Новый ученик äö")
        activate(confirm)
        try require(screen == "TForm_Menu" && currentLearner?.name == "Новый ученик äö","Mouse confirmation creates learner and opens course")
        let count = learnerProfiles.count
        show("TForm_ChooseName")
        guard let nextField = nameEntry, let nextConfirm = root.find("DIBBS_Button") else { throw NSError(domain:"NameEntryCheck",code:3) }
        nextField.stringValue = "Новый ученик äö"
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:nextField))
        activate(nextConfirm)
        try require(learnerProfiles.count == count && nextField.stringValue.isEmpty && !canActivate(nextConfirm),"Duplicate name resets disabled confirmation without creating learner")
        let priorID = currentProfileID
        let priorSessions = learnerProfiles.map { $0.sessions }
        nextField.stringValue = "  НОВЫЙ УЧЕНИК ÄÖ  "
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:nextField))
        submitNameEntry(nextField)
        try require(screen == "TForm_ChooseName" && learnerProfiles.count == count &&
                    currentProfileID == priorID && learnerProfiles.map { $0.sessions } == priorSessions &&
                    nextField.stringValue.isEmpty && !canActivate(nextConfirm),"Case-only duplicate at login")
        nextField.stringValue = "Keyboard learner"
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:nextField))
        submitNameEntry(nil)
        try require(screen == "TForm_Menu" && currentLearner?.name == "Keyboard learner","Enabled Enter opens course")
        show("TForm_TypeName")
        guard let typeField = nameEntry else { throw NSError(domain:"NameEntryCheck",code:4) }
        let expectedY = origin.y + 469*canvasScale
        let expectedEdit = NSRect(x:origin.x+359*canvasScale,y:expectedY,
                                  width:306*canvasScale,height:32*canvasScale)
        try require(typeField.frame == expectedEdit,"TypeName matches the original TEdit rectangle")
        typeField.stringValue = "Тест äö"
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:typeField))
        try exportSnapshot(to:folder.appendingPathComponent("type-name.png").path)
        show("TForm_Records")
        guard let create = root.find("DIBBS_Create") else { throw NSError(domain:"NameEntryCheck",code:5) }
        activate(create)
        try require(screen == "TForm_TypeName" && typeNameFromRecords,"Records Create uses TypeName mode 4")
        try require(helpContent()?.tiffRepresentation == helpContent(page:38)?.tiffRepresentation && helpContent() != nil,"Records name entry uses original help 38")
        guard let recordsField = nameEntry else { throw NSError(domain:"NameEntryCheck",code:6) }
        let recordsCount = learnerProfiles.count
        recordsField.stringValue = "keyboard LEARNER"
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:recordsField))
        submitNameEntry(recordsField)
        try require(screen == "TForm_TypeName" && learnerProfiles.count == recordsCount &&
                    recordsField.stringValue.isEmpty,"Case-only duplicate from Records")
        recordsField.stringValue = "Record without session"
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:recordsField))
        try exportSnapshot(to:folder.appendingPathComponent("records-create-name.png").path)
        submitNameEntry(nil)
        try require(screen == "TForm_Records" && currentLearner?.name == "Record without session" && currentLearner?.sessions == 0,"Records creation returns to Records without starting a session")
        let afterCreate = learnerProfiles.count
        requestNewLearnerName(fromRecords:true)
        guard let cancel = root.find("DIBBS_Exit") else { throw NSError(domain:"NameEntryCheck",code:7) }
        activate(cancel)
        try require(screen == "TForm_Records" && learnerProfiles.count == afterCreate,"Records name cancellation returns without creating learner")
        guard let flag = root.find("DIBBS_Flag") else { throw NSError(domain:"NameEntryCheck",code:8) }
        activate(flag)
        try require(screen == "TForm_Language" && currentLearner?.sessions == 0,"Records flag changes language without logging in")
        activate(root.find("DIBBS_Exit")!)
        try require(screen == "TForm_Records","Language returns to Records")
        activate(root.find("DIBBS_Exit")!)
        activate(root.find("DIBBS_Start")!)
        try require(screen == "TForm_ChooseName","Start opens learner selection")
        guard let createdRow = recordOrder.firstIndex(of:afterCreate-1) else { throw NSError(domain:"Missing learner",code:16) }
        scrollNameList(by:createdRow)
        lastClickPoint = NSPoint(x:410,y:150+(createdRow-nameListOffset)*18)
        activate(root.find("DIBI_List")!)
        activate(root.find("DIBBS_Button")!)
        try require(screen == "TForm_Menu" && currentLearner?.name == "Record without session" && currentLearner?.sessions == 1,"Session starts only when the new learner enters course")
        learnerProfiles = (1...17).map { LearnerProfile(id:String($0),name:"Student \($0)",createdAt:now,lastUsed:now,sessions:0,bestScores:["TForm_WordsEasy":$0]) }
        recordsOffset = 5
        show("TForm_ChooseName")
        let up = root.find("DIBBS_Up")!, down = root.find("DIBBS_Down")!
        try require(nameListOffset == 0 && !canActivate(up) && canActivate(down),"Fresh chooser ignores Records offset")
        for _ in 0..<5 { activate(down) }
        try require(nameListOffset == 5 && canActivate(up) && !canActivate(down),"Bottom boundary")
        lastClickPoint = NSPoint(x:410,y:348)
        activate(root.find("DIBI_List")!)
        try require(nameSelectedIndex == 0 && recordOrder == Array((0...16).reversed()),"Last visible learner is the lowest score")
        try exportSnapshot(to:folder.appendingPathComponent("last-learner.png").path)
        for _ in 0..<5 { activate(up) }
        try require(nameListOffset == 0 && !canActivate(up) && canActivate(down),"Top boundary")
        beginRecordsScroll(1,now:ProcessInfo.processInfo.systemUptime-0.2)
        endRecordsScroll()
        lastClickPoint = NSPoint(x:410,y:357)
        activate(root.find("DIBI_List")!)
        try require(nameSelectedIndex == recordOrder[12],"Partially visible chooser row")
        try require(recordsOffset == 5,"Chooser preserves Records offset")
        activate(down)
        show("TForm_ChooseName")
        try require(nameListOffset == 0 && nameSelectedIndex == nil,"Reopening resets scroll and selection")
        lastClickPoint = NSPoint(x:410,y:150)
        activate(root.find("DIBI_List")!)
        activate(root.find("DIBBS_Button")!)
        try require(currentLearner?.id == "17" && currentLearner?.sessions == 1 && learnerProfiles.first?.sessions == 0,"Login uses the ranked learner, not its row number")
        show("TForm_ChooseName")
        try clickRow(160,count:1)
        try require(nameSelectedIndex == recordOrder[0],"First click chooses profile")
        try clickRow(162,count:2)
        try require(screen == "TForm_Menu" && currentLearner?.id == "17" && currentLearner?.sessions == 2,
                    "Crossing row boundary on second click must not switch learner or double count")
        print("Name-entry checks passed: empty/whitespace, selection, typing, length limit, mouse submission, duplicate handling and original TypeName position.")
    }
}

extension CourseView {
    func checkNameKeyboard() throws {
        guard diagnosticLaunch, let window else { throw NSError(domain:"NameKeyboard",code:1) }
        func edit(_ text:String, cancel:Bool = false) throws {
            guard let field = nameEntry, window.makeFirstResponder(field),
                  let editor = field.currentEditor() as? NSTextView else {
                throw NSError(domain:"FieldEditor-"+screen,code:2)
            }
            if !text.isEmpty { editor.insertText(text,replacementRange:NSRange(location:0,length:0)) }
            editor.doCommand(by:cancel ? #selector(NSResponder.cancelOperation(_:)) : #selector(NSResponder.insertNewline(_:)))
        }
        learnerProfiles = []; currentProfileID = nil
        requestNewLearnerName()
        try edit("Aino")
        guard screen == "TForm_NewUser", currentLearner?.name == "Aino" else {
            throw NSError(domain:"FirstReturn-"+screen,code:3)
        }
        show("TForm_ChooseName")
        try edit("")
        guard screen == "TForm_Menu", currentLearner?.sessions == 2 else {
            throw NSError(domain:"SelectedReturn-"+screen,code:4)
        }
        typeNameFromRecords = true
        show("TForm_TypeName")
        try edit("   ")
        guard screen == "TForm_TypeName", learnerProfiles.count == 1 else {
            throw NSError(domain:"EmptyReturn-"+screen,code:5)
        }
        guard nameEntry?.currentEditor() != nil else { throw NSError(domain:"DisabledReturnLostFocus",code:8) }
        try edit("Eero")
        guard screen == "TForm_Records", learnerProfiles.count == 2 else {
            throw NSError(domain:"RecordsReturn-"+screen,code:6)
        }
        show("TForm_ChooseName")
        try edit("Discard",cancel:true)
        guard screen == "TForm_StartNew", learnerProfiles.count == 2 else {
            throw NSError(domain:"CancelChoice-"+screen,code:7)
        }
        show("TForm_ChooseName")
        let longName = "Ääkköset и кириллица 1234567890"
        try edit(longName)
        guard screen == "TForm_Menu", currentLearner?.name == String(longName.prefix(24)) else {
            throw NSError(domain:"LongNameReturn-"+screen,code:9)
        }
        for records in [false,true] {
            typeNameFromRecords = records
            show("TForm_TypeName")
            try edit("Discard",cancel:true)
            guard screen == (records ? "TForm_Records" : "TForm_StartNew"), learnerProfiles.count == 3 else {
                throw NSError(domain:"CancelTypeName-"+screen,code:10)
            }
        }
        print("Name field editor checks passed for Return, whitespace, length and cancellation.")
    }
}
