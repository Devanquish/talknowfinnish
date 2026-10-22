import AppKit

final class EuroTalkStudyPrintView: NSView {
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
              let image=NSImage(contentsOf:resources.appendingPathComponent("assets/"+file)) else { return }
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
            if layout.indices.contains(0) { draw(layout[0],NSRect(x:0,y:0,width:1107,height:1570)) }
            if layout.indices.contains(1) { draw(layout[1],NSRect(x:0,y:0,width:1107,height:139)) }
            if layout.indices.contains(2) { draw(layout[2],NSRect(x:0,y:1506,width:1107,height:64)) }
            draw(icon,NSRect(x:39,y:32,width:57,height:57))
            if layout.indices.contains(6) { draw(layout[6],NSRect(x:482,y:28,width:143,height:47)) }
            for cell in 0..<10 {
                let itemIndex=page*10+cell
                guard items.indices.contains(itemIndex) else { break }
                let item=items[itemIndex]
                let x=CGFloat(cell%2)*489, y=CGFloat(cell/2)*276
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
            number.draw(in:NSRect(x:540*scale,y:pageRect.minY+1526*scale,width:31*scale,height:29*scale),withAttributes:[.font:font,.foregroundColor:NSColor.black])
        }
    }
}

final class EuroTalkRecordsPrintView: NSView {
    override var isFlipped: Bool { true }
    let resources: URL
    let images: [String:Any]
    let learners: [LearnerProfile]
    init(resources:URL,images:[String:Any],learners:[LearnerProfile]) {
        self.resources = resources; self.images = images; self.learners = learners
        super.init(frame:NSRect(x:0,y:0,width:595,height:842))
    }
    required init?(coder:NSCoder) { fatalError("Not used") }
    func original(_ index:Int,at rect:NSRect) {
        guard let array = images["DIBVIL_General"] as? [[String:Any]],
              array.indices.contains(index), let file = array[index]["file"] as? String,
              let image = NSImage(contentsOf:resources.appendingPathComponent("assets/"+file)) else { return }
        image.draw(in:rect,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
    }
    override func draw(_ dirtyRect:NSRect) {
        NSColor.white.setFill(); bounds.fill()
        NSGraphicsContext.saveGraphicsState()
        let transform = NSAffineTransform()
        transform.translateX(by:0,yBy:20);transform.scale(by:0.542);transform.concat()
        original(4,at:NSRect(x:430,y:4,width:228,height:177))
        original(8,at:NSRect(x:44,y:206,width:1030,height:50))
        original(2,at:NSRect(x:457,y:1412,width:169,height:28))
        NSColor.red.setStroke()
        for y in [198.0,1367.0] { let line=NSBezierPath();line.move(to:NSPoint(x:41,y:y));line.line(to:NSPoint(x:1053,y:y));line.lineWidth=3;line.stroke() }
        let headings = [("Имя",47.0),("Последний вход",441.0),("Баллы",667.0),("Награда",865.0)]
        let headerFont = NSFont(name:"Arial-BoldMT",size:24) ?? NSFont.boldSystemFont(ofSize:24)
        for (title,x) in headings { title.draw(at:NSPoint(x:x,y:267),withAttributes:[.font:headerFont,.foregroundColor:NSColor.black]) }
        let rowFont = NSFont(name:"Arial",size:21) ?? NSFont.systemFont(ofSize:21)
        let date = DateFormatter();date.dateStyle = .short;date.timeStyle = .none
        for (offset,learner) in learners.prefix(28).enumerated() {
            let y = CGFloat(317+offset*36)
            let award = learner.total >= 1500 ? "Золото" : (learner.total >= 1200 ? "Серебро" : (learner.total >= 900 ? "Бронза" : "—"))
            for (value,x,width) in [(learner.name,47.0,380.0),(date.string(from:learner.lastUsed),441,205),(String(learner.total),667,150),(award,865,180)] {
                value.draw(in:NSRect(x:x,y:y,width:width,height:28),withAttributes:[.font:rowFont,.foregroundColor:NSColor.black])
            }
        }
        NSGraphicsContext.restoreGraphicsState()
    }
}

extension CourseView {
    func printStudySection() {
        guard let catalog=safePrintCatalog()[section],
              let layout=forms["TForm_Print"]?["imageLists"] as? [String:[[String:Any]]],
              let general=layout["DIBVIL_General"] else {
            notice("Не удалось подготовить страницы для печати этого раздела."); return
        }
        let page=EuroTalkStudyPrintView(resources:resources,layout:general,catalog:catalog,section:section)
        let info=NSPrintInfo.shared.copy() as! NSPrintInfo
        info.paperSize=NSSize(width:595,height:842)
        info.leftMargin=0;info.rightMargin=0;info.topMargin=0;info.bottomMargin=0
        let operation=NSPrintOperation(view:page,printInfo:info)
        operation.showsPrintPanel=true
        operation.run()
    }
    func safePrintCatalog() -> [String:[String:Any]] {
        guard let bytes=try? Data(contentsOf:resources.appendingPathComponent("print.json")),
              let catalog=try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] else { return [:] }
        return catalog
    }
    func printLearnerRecords() {
        let lists = forms["TForm_RecordsPrint"]?["imageLists"] as? [String:Any] ?? [:]
        let page = EuroTalkRecordsPrintView(resources:resources,images:lists,learners:learnerProfiles)
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.paperSize = NSSize(width:595,height:842)
        info.leftMargin = 0;info.rightMargin = 0;info.topMargin = 0;info.bottomMargin = 0
        let operation = NSPrintOperation(view:page,printInfo:info)
        operation.showsPrintPanel = true
        operation.run()
    }
}
