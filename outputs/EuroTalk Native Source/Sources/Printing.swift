import AppKit

final class EuroTalkStudyPrintView: NSView {
    var localize: (([String:Any],NSImage) -> NSImage?)?
    override var isFlipped: Bool { true }
    let resources: URL
    let layout: [[String:Any]]
    let icon: [String:Any]
    let items: [[String:Any]]
    let section: String
    let pageWidth: CGFloat = 595
    let pageHeight: CGFloat = 842
    let originalWidth: CGFloat = 1107
    let originalHeight: CGFloat = 1570
    let pictureRect: NSRect
    var pageCount: Int { max(1,(items.count+9)/10) }

    init(resources:URL,layout:[[String:Any]],catalog:[String:Any],section:String) {
        self.resources = resources; self.layout = layout; self.section = section
        self.icon = catalog["icon"] as? [String:Any] ?? [:]
        self.items = catalog["items"] as? [[String:Any]] ?? []
        let pictureFrames:[String:NSRect] = [
            "Words":NSRect(x:219,y:135,width:186,height:145),
            "Food":NSRect(x:226,y:135,width:173,height:148),
            "Colours":NSRect(x:217,y:135,width:191,height:148),
            "Phrases":NSRect(x:219,y:135,width:186,height:145),
            "Body":NSRect(x:250,y:146,width:125,height:130),
            "Numbers":NSRect(x:250,y:146,width:125,height:130),
            "Time":NSRect(x:250,y:146,width:125,height:130),
            "Shopping":NSRect(x:218,y:135,width:189,height:148),
            "Countries":NSRect(x:245,y:174,width:135,height:80)]
        pictureRect = pictureFrames[section] ?? NSRect(x:219,y:135,width:186,height:145)
        super.init(frame:NSRect(x:0,y:0,width:595,height:CGFloat(max(1,(items.count+9)/10))*842))
    }
    required init?(coder:NSCoder) { fatalError("Not used") }
    override func knowsPageRange(_ range:NSRangePointer) -> Bool {
        range.pointee = NSRange(location:1,length:pageCount); return true
    }
    override func rectForPage(_ page:Int) -> NSRect {
        NSRect(x:0,y:CGFloat(page-1)*pageHeight,width:pageWidth,height:pageHeight)
    }
    func drawAsset(_ asset:[String:Any],_ rect:NSRect,fit:Bool = false) {
        guard let file=asset["file"] as? String,
              let fallback=NSImage(contentsOf:resources.appendingPathComponent("assets/"+file)),
              let image=localize?(asset,fallback) ?? fallback as NSImage? else { return }
        var target=rect
        if fit {
            let size=image.size
            guard size.width>0 && size.height>0 else { return }
            let scale=min(rect.width/size.width,rect.height/size.height)
            target=NSRect(x:rect.midX-size.width*scale/2,y:rect.midY-size.height*scale/2,width:size.width*scale,height:size.height*scale)
        }
        image.draw(in:target,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
    }
    override func draw(_ dirtyRect:NSRect) {
        NSColor.white.setFill(); dirtyRect.fill()
        let scale=min(pageWidth/originalWidth,pageHeight/originalHeight)
        for page in 0..<pageCount {
            let pageRect=NSRect(x:0,y:CGFloat(page)*pageHeight,width:pageWidth,height:pageHeight)
            guard dirtyRect.intersects(pageRect) else { continue }
            func draw(_ art:[String:Any],_ rect:NSRect,fit:Bool=false) {
                drawAsset(art,NSRect(x:rect.minX*scale,y:pageRect.minY+rect.minY*scale,width:rect.width*scale,height:rect.height*scale),fit:fit)
            }
            // Entry zero is the Delphi designer's sample sheet, with food,
            // a sample title/page number and transliteration fields baked in.
            // Build the actual page from its independent original components.
            if layout.indices.contains(1) { draw(layout[1],NSRect(x:0,y:0,width:1107,height:139)) }
            if layout.indices.contains(2) { draw(layout[2],NSRect(x:0,y:1506,width:1107,height:64)) }
            draw(icon,NSRect(x:39,y:32,width:56,height:57))
            if layout.indices.contains(6) { draw(layout[6],NSRect(x:482,y:28,width:143,height:47)) }
            for cell in 0..<10 {
                let itemIndex=page*10+cell
                guard items.indices.contains(itemIndex) else { break }
                let item=items[itemIndex]
                // 004f7946 advances Top five times per column, then resets Top.
                let x=CGFloat(cell/5)*489, y=CGFloat(cell%5)*276
                if layout.indices.contains(3) { draw(layout[3],NSRect(x:81+x,y:282+y,width:470,height:91)) }
                if let picture=item["picture"] as? [String:Any] {
                    draw(picture,pictureRect.offsetBy(dx:x,dy:y),fit:true)
                }
                for (key,top) in [("target",290.0),("source",331.0)] {
                    if let words=item[key] as? [String:Any] {
                        draw(words,NSRect(x:162+x,y:top+y,width:300,height:24),fit:true)
                    }
                }
            }
            let number=String(page+1)
            let font=NSFont(name:"Arial-BoldMT",size:29*scale) ?? NSFont.boldSystemFont(ofSize:29*scale)
            let bounds = NSRect(x:540*scale,y:pageRect.minY+1526*scale,width:31*scale,height:29*scale)
            let label = NSAttributedString(string:number,attributes:[.font:font,.foregroundColor:NSColor.black])
            label.draw(at:NSPoint(x:bounds.midX-label.size().width/2,y:bounds.midY-label.size().height/2))
        }
    }
}

final class EuroTalkRecordsPrintView: NSView {
    var localize: (([String:Any],NSImage) -> NSImage?)?
    override var isFlipped: Bool { true }
    let resources: URL
    let images: [String:Any]
    let learners: [LearnerProfile]
    let pageWidth: CGFloat = 595
    let pageHeight: CGFloat = 842
    let originalWidth: CGFloat = 1097
    let originalHeight: CGFloat = 1474
    var pageCount: Int { max(1,(learners.count+27)/28) }
    init(resources:URL,images:[String:Any],learners:[LearnerProfile]) {
        self.resources = resources; self.images = images; self.learners = learners
        super.init(frame:NSRect(x:0,y:0,width:595,height:CGFloat(max(1,(learners.count+27)/28))*842))
    }
    required init?(coder:NSCoder) { fatalError("Not used") }
    func original(_ index:Int,at rect:NSRect) {
        guard let array = images["DIBVIL_General"] as? [[String:Any]],
              array.indices.contains(index), let file = array[index]["file"] as? String,
              let fallback = NSImage(contentsOf:resources.appendingPathComponent("assets/"+file)),
              let image = localize?(array[index],fallback) ?? fallback as NSImage? else { return }
        image.draw(in:rect,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
    }
    override func knowsPageRange(_ range:NSRangePointer) -> Bool {
        range.pointee = NSRange(location:1,length:pageCount); return true
    }
    override func rectForPage(_ page:Int) -> NSRect {
        NSRect(x:0,y:CGFloat(page-1)*pageHeight,width:pageWidth,height:pageHeight)
    }
    override func draw(_ dirtyRect:NSRect) {
        NSColor.white.setFill(); dirtyRect.fill()
        let scale=min(pageWidth/originalWidth,pageHeight/originalHeight)
        let xOffset=(pageWidth-originalWidth*scale)/2
        let yOffset=(pageHeight-originalHeight*scale)/2
        let date = DateFormatter();date.dateStyle = .short;date.timeStyle = .none
        let rowFont = NSFont(name:"Arial-ItalicMT",size:24*scale) ?? NSFont.systemFont(ofSize:24*scale)
        for page in 0..<pageCount {
            let pageRect=NSRect(x:0,y:CGFloat(page)*pageHeight,width:pageWidth,height:pageHeight)
            guard dirtyRect.intersects(pageRect) else { continue }
            func rect(_ x:CGFloat,_ y:CGFloat,_ width:CGFloat,_ height:CGFloat) -> NSRect {
                NSRect(x:xOffset+x*scale,y:pageRect.minY+yOffset+y*scale,width:width*scale,height:height*scale)
            }
            // All fixed rules and headings are embedded in Layout.  The
            // remaining original controls overlay localized labels and rows.
            original(0,at:rect(0,0,1097,1474))
            // Keep original rules, but remove baked-in sample headings/learner.
            NSColor.white.setFill()
            rect(0,0,1097,195).fill()
            rect(40,206,1030,50).fill()
            rect(0,275,1097,1080).fill()
            rect(400,1400,300,60).fill()
            original(4,at:rect(430,4,228,177))
            original(7,at:rect(40,141,143,47))
            original(6,at:rect(909,141,143,47))
            original(8,at:rect(44,206,1030,50))
            original(2,at:rect(457,1412,169,28))
            for (row,learner) in learners.dropFirst(page*28).prefix(28).enumerated() {
                let y=CGFloat(317+row*36)
                // Keep all 24 characters and leave a gap before LastUsed at x=441.
                let nameBox = rect(47,y,380,24)
                let width = learner.name.size(withAttributes:[.font:rowFont]).width
                let font = width > nameBox.width
                    ? NSFontManager.shared.convert(rowFont,toSize:rowFont.pointSize*nameBox.width/width)
                    : rowFont
                let offset = (rowFont.ascender - font.ascender)
                learner.name.draw(at:NSPoint(x:nameBox.minX,y:nameBox.minY+offset),
                                  withAttributes:[.font:font,.foregroundColor:NSColor.black])
                date.string(from:learner.lastUsed).draw(in:rect(441,y,180,24),withAttributes:[.font:rowFont,.foregroundColor:NSColor.black])
                String(learner.total).draw(in:rect(667,y,120,24),withAttributes:[.font:rowFont,.foregroundColor:NSColor.black])
                // 0052648c draws each earned medal in its own column.
                let total = learner.total
                if total >= 900 { original(1,at:rect(865,y-4,32,32)) }
                if total >= 1200 { original(5,at:rect(900,y-4,32,32)) }
                if total >= 1500 { original(3,at:rect(934,y-4,32,32)) }
            }
        }
    }
}

extension CourseView {
    func printStudySection() {
        let catalog = safePrintCatalog()[section]
        let sourceForm = forms["TForm_Print"] ?? forms["TForm_\(section)Print"]
        guard let catalog,
              let imageLists=sourceForm?["imageLists"] as? [String:Any],
              let rawGeneral=imageLists["DIBVIL_General"] as? [Any] else {
            notice("Не удалось подготовить страницы для печати этого раздела."); return
        }
        let general = rawGeneral.compactMap { $0 as? [String:Any] }
        let page=EuroTalkStudyPrintView(resources:resources,layout:general,catalog:catalog,section:section)
        page.localize = { [weak self] in self?.localizedSourceImage($0,fallback:$1) }
        let info=NSPrintInfo.shared.copy() as! NSPrintInfo
        info.paperSize=NSSize(width:595,height:842)
        info.leftMargin=0;info.rightMargin=0;info.topMargin=0;info.bottomMargin=0
        let operation=NSPrintOperation(view:page,printInfo:info)
        operation.showsPrintPanel=true
        let topic = section, learnerID = currentProfileID
        finishStudyPrint(success:operation.run(),topic:topic,learnerID:learnerID)
    }
    func safePrintCatalog() -> [String:[String:Any]] {
        guard let bytes=try? Data(contentsOf:resources.appendingPathComponent("print.json")),
              var catalog=try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] else { return [:] }
        // WordsPrint 004f875c and 004f7694 skip FW16/17 before pagination.
        if let words = catalog["Words"]?["items"] as? [[String:Any]] {
            catalog["Words"]?["items"] = words.enumerated().compactMap { index, item in
                excludesFirstWord(index + 1) ? nil : item
            }
        }
        return catalog
    }
    func printLearnerRecords() {
        let lists = learnerRecordsPrintImages()
        let page = EuroTalkRecordsPrintView(resources:resources,images:lists,learners:recordOrder.map { learnerProfiles[$0] })
        page.localize = { [weak self] in self?.localizedSourceImage($0,fallback:$1) }
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.paperSize = NSSize(width:595,height:842)
        info.leftMargin = 0;info.rightMargin = 0;info.topMargin = 0;info.bottomMargin = 0
        let operation = NSPrintOperation(view:page,printInfo:info)
        operation.showsPrintPanel = true
        operation.run()
    }
    func learnerRecordsPrintImages() -> [String:Any] {
        var lists = forms["TForm_RecordsPrint"]?["imageLists"] as? [String:Any] ?? [:]
        if var general = lists["DIBVIL_General"] as? [[String:Any]],
           general.indices.contains(6),let target = awardResources()["target"] {
            general[6] = target
            lists["DIBVIL_General"] = general
        }
        return lists
    }
}
