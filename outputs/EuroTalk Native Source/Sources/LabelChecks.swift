import AppKit
import PDFKit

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
        for (scores, expected) in [([0,0,0,0,0,0],[3,4,5,0,1,2]), ([10,20,10,20,0,10],[3,1,5,0,2,4])] {
            learnerProfiles = scores.enumerated().map { i,score in
                LearnerProfile(id:String(i),name:"Student \(i)",createdAt:now,lastUsed:now,sessions:1,bestScores:["TForm_WordsEasy":score])
            }
            currentProfileID = "0"
            show("TForm_Records")
            try require(recordOrder == expected && currentLearner?.id == "0","Records ties")
            show("TForm_ChooseName")
            try require(recordOrder == expected,"ChooseName ties")
            try require(awardRows().map { $0.id } == expected.map(String.init),"Award ties")
            try require(learnerProfiles.map { $0.id } == scores.indices.map(String.init),"Stored profile order")
        }
        // Original 00421360 swaps tied pairs on both sides of each midpoint.
        // 00524df4 scrolls by 18 * max(0, zeroBasedRank - 9).
        let ties = [10,9,8,11,14,13,12,7,2,1,0,3,6,5,4]
        learnerProfiles = (0..<15).map { i in
            LearnerProfile(id:String(i),name:"Student \(i)",createdAt:now,lastUsed:now,sessions:1,bestScores:["TForm_WordsEasy":42])
        }
        let tiedURL = folder.appendingPathComponent("award-ties.json")
        try LearnerStore.save(learnerProfiles,to:tiedURL)
        learnerProfiles = try LearnerStore.load(tiedURL)
        for (rank,id) in ties.enumerated() {
            currentProfileID = String(id)
            show("TForm_Award")
            let rows = awardRows().map { $0.id }
            let start = max(0,rank-9)
            try require(rows == ties[start..<(start+10)].map(String.init), "Award tied viewport \(rank)")
            try require(rows[min(9,rank)] == currentProfileID, "Award active learner \(rank)")
            try exportSnapshot(to:folder.appendingPathComponent("award-row-\(rank).png").path)
        }
        print("Award ranking and scrolling passed for 15 tied learners after reload")
        print("Equal and mixed score rankings passed for Records, ChooseName and Award")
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

extension CourseView {
    func checkRecordsPDF(in directory:URL) throws {
        guard diagnosticLaunch else { throw NSError(domain:"RecordsPDF",code:1) }
        try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
        selectedSourceLanguage = 7
        let date = Date(timeIntervalSince1970:1700000000)
        let thresholds = [899,900,1199,1200,1499,1500]
        for count in [0,1,27,28,29,56,57] {
            learnerProfiles = (0..<count).map { index in
                LearnerProfile(id:String(index),name:String(format:"Student%03d",index),
                    createdAt:date,lastUsed:date,sessions:1,bestScores:["TForm_WordsEasy":thresholds[index%6]])
            }
            refreshRecordOrder()
            let view = EuroTalkRecordsPrintView(resources:resources,images:learnerRecordsPrintImages(),
                                                learners:recordOrder.map { learnerProfiles[$0] })
            view.localize = { self.localizedSourceImage($0,fallback:$1) }
            let url = directory.appendingPathComponent("records-\(count).pdf")
            let pdf = try saveDiagnosticPDF(view,to:url,expected:max(1,(count+27)/28))
            print("Records PDF",count,"learners,",pdf.numberOfPages,"pages")
        }
        let wideNames = [String(repeating:"W",count:24),String(repeating:"Ш",count:24),"Ääkköset и кириллица"]
        let learners = wideNames.map { name in
            LearnerProfile(id:name,name:name,createdAt:date,lastUsed:date,sessions:1,bestScores:["TForm_WordsEasy":1800])
        }
        let view = EuroTalkRecordsPrintView(resources:resources,images:learnerRecordsPrintImages(),learners:learners)
        let url = directory.appendingPathComponent("wide-names.pdf")
        _ = try saveDiagnosticPDF(view,to:url,expected:1)
        guard let text = PDFDocument(url:url)?.string, wideNames.allSatisfy({ text.contains($0) }),
              text.components(separatedBy:"1800").count == 4 else {
            throw NSError(domain:"RecordsPDFText",code:1)
        }
    }
}

extension CourseView {
    private func saveDiagnosticPDF(_ view:NSView,to url:URL,expected:Int) throws -> CGPDFDocument {
        guard diagnosticLaunch else { throw NSError(domain:"DiagnosticPDF",code:1) }
        guard !FileManager.default.fileExists(atPath:url.path) else { throw CocoaError(.fileWriteFileExists) }
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.paperSize = NSSize(width:595,height:842)
        info.leftMargin = 0; info.rightMargin = 0; info.topMargin = 0; info.bottomMargin = 0
        info.jobDisposition = .save
        info.dictionary()[NSPrintInfo.AttributeKey.jobSavingURL] = url
        let operation = NSPrintOperation(view:view,printInfo:info)
        operation.showsPrintPanel = false
        operation.showsProgressPanel = false
        guard operation.printInfo.jobDisposition == .save, operation.run(),
              let pdf = CGPDFDocument(url as CFURL), pdf.numberOfPages == expected else {
            throw NSError(domain:"PDF-"+url.lastPathComponent,code:expected)
        }
        return pdf
    }

    func checkStudyPDF(in directory:URL) throws {
        try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
        selectedSourceLanguage = 7
        let catalog = safePrintCatalog()
        for (topic,count) in [("Words",44),("Food",41),("Colours",12),("Phrases",30),("Body",18),
                              ("Numbers",20),("Time",36),("Shopping",49),("Countries",24)] {
            let form = forms["TForm_Print"] ?? forms["TForm_\(topic)Print"]
            guard let item = catalog[topic], let lists = form?["imageLists"] as? [String:Any],
                  let raw = lists["DIBVIL_General"] as? [Any] else { throw NSError(domain:topic,code:1) }
            let view = EuroTalkStudyPrintView(resources:resources,layout:raw.compactMap { $0 as? [String:Any] },
                                               catalog:item,section:topic)
            view.localize = { self.localizedSourceImage($0,fallback:$1) }
            guard view.items.count == count else { throw NSError(domain:topic,code:2) }
            let pdf = try saveDiagnosticPDF(view,to:directory.appendingPathComponent(topic+".pdf"),expected:(count+9)/10)
            print(topic,count,"cards,",pdf.numberOfPages,"pages")
        }
    }
}

extension CourseView {
    func checkCertificatePDF(in directory:URL) throws {
        try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
        selectedSourceLanguage = 7
        for score in [899,900,999,1000,1199,1200,1499,1500,1800] {
            let name = score == 900 ? "Aino" : String(repeating:"W",count:24)
            let profile = LearnerProfile(id:"test",name:name,createdAt:Date(),lastUsed:Date(),sessions:1,
                                         bestScores:["TForm_WordsEasy":score])
            let medal = score >= 1500 ? "gold" : score >= 1200 ? "silver" : "bronze"
            guard let view = certificatePage(for:profile) else {
                if score == 899 { continue }
                throw NSError(domain:"MissingCertificate",code:score)
            }
            guard score >= 900, view.medal == medal else { throw NSError(domain:"CertificateMedal",code:score) }
            let url = directory.appendingPathComponent("certificate-\(score).pdf")
            _ = try saveDiagnosticPDF(view,to:url,expected:1)
            guard let text = PDFDocument(url:url)?.string, text.contains(String(score)), text.contains(name) else {
                throw NSError(domain:"CertificateText",code:score)
            }
        }
    }
}
