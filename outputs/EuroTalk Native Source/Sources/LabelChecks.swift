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
        let fit = labelLayout(name,in:frame)
        try require(name.string("Caption").size(withAttributes:[.font:fit.font]).width <= frame.width,"Complete learner name fits")
        learnerProfiles = (0..<18).map { i in
            LearnerProfile(id:String(i),name:"Student \(i+1)",createdAt:now,lastUsed:now,sessions:2,bestScores:["TForm_WordsEasy":i*100])
        }
        currentProfileID = "0"
        show("TForm_Records")
        try require(recordsOffset == 6 && recordSelectedIndex == 0 && !canActivate(root.find("DIBBS_Down")!),"Last learner in view")
        try require(recordOrder == Array((0...17).reversed()),"Ranked without reordering stored profiles")
        scrollRecords(by:-100)
        for score in [1500,1200,900,800] {
            lastClickPoint = NSPoint(x:240,y:262+(17-score/100-recordsOffset)*18)
            activate(root.find("DIBI_List")!)
            try require(recordSelectedIndex == score/100,"Select row")
            for (id,threshold) in [("Bronze",900),("Silver",1200),("Gold",1500)] {
                try require(root.find("DIBI_"+id)?.visible == (score >= threshold),"Medal "+id)
            }
            try exportSnapshot(to:folder.appendingPathComponent("records-\(score).png").path)
        }
        activate(root.find("DIBBS_Flag")!)
        try require(screen == "TForm_Language","Records flag opens languages")
        selectSourceLanguage(2)
        activate(root.find("DIBBS_Exit")!)
        try require(screen == "TForm_Records" && recordSelectedIndex == 8 && currentProfileID == "0" && learnerProfiles.allSatisfy{$0.sessions == 2},"Flag return preserves selection and sessions")
        scrollRecords(by:-100)
        try require(recordsOffset == 0 && !canActivate(root.find("DIBBS_Up")!) && canActivate(root.find("DIBBS_Down")!),"Top scroll limit")
        beginRecordsScroll(1,now:0)
        try require(recordsPixelOffset(now:0.2) == 9,"Half row after 200 ms")
        for (now,duration) in [(0.401,300),(0.701,200),(0.901,100),(1.001,100)] {
            advanceRecordsScroll(now:now)
            try require(recordsMotion?.milliseconds == duration,"Repeat speed")
        }
        endRecordsScroll()
        advanceRecordsScroll(now:1.101)
        try require(recordsOffset == 5 && recordsMotion == nil,"Release completes one row")
        beginRecordsScroll(-1,now:ProcessInfo.processInfo.systemUptime-0.2)
        endRecordsScroll()
        lastClickPoint = NSPoint(x:240,y:255)
        _ = handleRecordsEvent("DIBI_ListClick")
        try require(recordSelectedIndex == recordOrder[4],"Click visible moving row")
        lastClickPoint.y = 468
        _ = handleRecordsEvent("DIBI_ListClick")
        try require(recordSelectedIndex == recordOrder[16],"Partial thirteenth row")
        show("TForm_Menu")
        try require(recordsMotion == nil,"Navigation clears movement")
        learnerProfiles = []; currentProfileID = nil
        show("TForm_Records")
        try require(root.find("DIBI_Cover")?.visible == true && !canActivate(root.find("DIBBS_Delete")!),"Empty list")
        // 00527b2c..00527c37 uses inclusive thresholds for the three small
        // medals and picks only the highest earned medal for DIBI_BigAward.
        learnerProfiles = [LearnerProfile(id:"threshold",name:"Test",createdAt:now,lastUsed:now,sessions:1,bestScores:[:])]
        currentProfileID = "threshold"
        show("TForm_Records")
        for score in [0,899,900,901,1199,1200,1201,1499,1500,1501,1800,899] {
            learnerProfiles[0].bestScores = ["TForm_FoodEasy":score]
            configureRecordsScreen()
            let medals = ["bronze","silver","gold"]
            let earned = [900,1200,1500].filter { score >= $0 }.count
            for (index,medal) in medals.enumerated() {
                try require(root.find("DIBI_"+medal.capitalized)?.visible == (index < earned),"Small medal at "+String(score))
            }
            guard let big = root.find("DIBI_BigAward") else { throw NSError(domain:"LabelCheck",code:4) }
            try require(big.visible == (earned > 0),"Large medal visibility at "+String(score))
            if earned > 0 {
                try require(asset(big)?["source"] as? String == "interface/records/"+medals[earned-1]+".png","Medal artwork at "+String(score))
            }
            try exportSnapshot(to:folder.appendingPathComponent("threshold-"+String(score)+".png").path)
        }
        print("Records checks passed: active learner, scroll limits, language round trip, sessions and medals.")
        print("Label checks passed: date, 5-digit session count, 6-digit score, original bold font and fixed-width long name.")
    }
}
