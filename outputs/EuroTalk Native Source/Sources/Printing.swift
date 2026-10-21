import AppKit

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
