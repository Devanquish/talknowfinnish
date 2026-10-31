import AppKit

extension CourseView {
    func runNameEntryChecks(to folder:URL) throws {
        func require(_ value:Bool,_ message:String) throws {
            if !value { throw NSError(domain:"NameEntryCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        let now = Date()
        learnerProfiles = [LearnerProfile(id:"name-check",name:String(repeating:"Длинное имя äö ",count:5),createdAt:now,lastUsed:now,sessions:1,bestScores:[:])]
        currentProfileID = nil
        show("TForm_ChooseName")
        guard let field = nameEntry, let confirm = root.find("DIBBS_Button") else { throw NSError(domain:"NameEntryCheck",code:2) }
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
        try require(canActivate(confirm) && nameSelectedIndex == 0,"List selection enables confirmation")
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
        nextField.stringValue = "Keyboard learner"
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:nextField))
        submitNameEntry(nil)
        try require(screen == "TForm_Menu" && currentLearner?.name == "Keyboard learner","Enabled Enter opens course")
        show("TForm_TypeName")
        guard let typeField = nameEntry else { throw NSError(domain:"NameEntryCheck",code:4) }
        let expectedY = origin.y + 469*canvasScale
        try require(abs(typeField.frame.minY-expectedY) < 0.1,"TypeName uses its own original edit position")
        typeField.stringValue = "Тест äö"
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:typeField))
        try exportSnapshot(to:folder.appendingPathComponent("type-name.png").path)
        print("Name-entry checks passed: empty/whitespace, selection, typing, length limit, mouse submission, duplicate handling and original TypeName position.")
    }
}
