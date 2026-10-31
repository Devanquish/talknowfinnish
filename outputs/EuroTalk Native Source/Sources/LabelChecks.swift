import AppKit

extension CourseView {
    func runLabelChecks(to folder:URL) throws {
        func require(_ value:Bool,_ message:String) throws {
            if !value { throw NSError(domain:"LabelCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        let now = Date()
        learnerProfiles = [LearnerProfile(id:"label-check",name:String(repeating:"Длинное имя äö ",count:8),createdAt:now,lastUsed:now,sessions:12345,bestScores:["TForm_FoodEasy":123456])]
        currentProfileID = "label-check"; recordSelectedIndex = 0; show("TForm_Records")
        for name in ["Label_LastUsed","Label_Sessions","Label_Score"] {
            guard let node = root.find(name) else { throw NSError(domain:"LabelCheck",code:2) }
            let original = NSRect(x:node.number("Left"),y:node.number("Top"),width:node.number("Width"),height:node.number("Height"))
            let layout = labelLayout(node,in:original)
            let measured = node.string("Caption").size(withAttributes:[.font:layout.font]).width
            try require(layout.frame.width >= measured,"AutoSize fits " + name)
            try require(NSFontManager.shared.traits(of:layout.font).contains(.boldFontMask),"Original bold style retained")
        }
        guard let name = root.find("Label_Name") else { throw NSError(domain:"LabelCheck",code:3) }
        let frame = NSRect(x:name.number("Left"),y:name.number("Top"),width:name.number("Width"),height:name.number("Height"))
        try require(labelLayout(name,in:frame).frame.width == frame.width,"Fixed-width name remains bounded")
        try exportSnapshot(to:folder.appendingPathComponent("records-labels.png").path)
        print("Label checks passed: date, 5-digit session count, 6-digit score, original bold font and fixed-width long name.")
    }
}
