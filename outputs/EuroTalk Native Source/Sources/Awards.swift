import AppKit

final class EuroTalkCertificateView: NSView {
    override var isFlipped: Bool { true }
    let resources: URL
    let assets: [String:[String:Any]]
    let learner: LearnerProfile
    let medal: String
    init(resources: URL, assets: [String:[String:Any]], learner: LearnerProfile, medal: String) {
        self.resources = resources; self.assets = assets; self.learner = learner; self.medal = medal
        super.init(frame:NSRect(x:0,y:0,width:595,height:842))
    }
    required init?(coder: NSCoder) { fatalError("Not used") }
    func drawAsset(_ key: String, at rect: NSRect) {
        guard let file = assets[key]?["file"] as? String,
              let picture = NSImage(contentsOf:resources.appendingPathComponent("assets/"+file)) else { return }
        picture.draw(in:rect,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
    }
    override func draw(_ dirtyRect: NSRect) {
        NSColor.white.setFill(); bounds.fill()
        NSGraphicsContext.saveGraphicsState()
        let transform = NSAffineTransform()
        transform.translateX(by:3,yBy:40)
        transform.scale(by:0.6); transform.concat()
        let border = NSBezierPath(rect:NSRect(x:22,y:22,width:937,height:1222))
        border.lineWidth = 5; NSColor.darkGray.setStroke(); border.stroke()
        drawAsset("toplogo",at:NSRect(x:145,y:10,width:182,height:157))
        drawAsset(medal,at:NSRect(x:303,y:184,width:376,height:410))
        drawAsset("score",at:NSRect(x:400,y:625,width:181,height:181))
        let centered = NSMutableParagraphStyle(); centered.alignment = .center
        let scoreFont = NSFont(name:"Arial-BoldMT",size:48) ?? NSFont.boldSystemFont(ofSize:48)
        String(learner.total).draw(in:NSRect(x:415,y:680,width:150,height:80),withAttributes:[.font:scoreFont,.foregroundColor:NSColor.white,.paragraphStyle:centered])
        let key = medal == "bronze" ? "batext" : (medal == "silver" ? "satext" : "gatext")
        drawAsset(key,at:NSRect(x:76,y:815,width:829,height:254))
        let nameFont = NSFont(name:"TimesNewRomanPS-BoldItalicMT",size:45) ?? NSFont.boldSystemFont(ofSize:45)
        learner.name.draw(in:NSRect(x:115,y:900,width:750,height:65),withAttributes:[.font:nameFont,.foregroundColor:NSColor.black,.paragraphStyle:centered])
        drawAsset("leftsig",at:NSRect(x:60,y:1080,width:200,height:149))
        drawAsset("rightsig",at:NSRect(x:720,y:1080,width:200,height:149))
        drawAsset("botlogo",at:NSRect(x:321,y:1161,width:339,height:57))
        NSGraphicsContext.restoreGraphicsState()
    }
}

extension CourseView {
    func awardResources() -> [String:[String:Any]] {
        guard let bytes = try? Data(contentsOf:resources.appendingPathComponent("award.json")),
              let images = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] else { return [:] }
        return images
    }

    func configureAwardScreen() {
        let score = currentLearner?.total ?? 0
        root.find("Label_Name")?.properties["Caption"] = currentLearner?.name ?? "Ученик"
        root.find("Label_Score")?.properties["Caption"] = String(score)
        root.find("DIBI_YesNo")?.properties["Visible"] = true
        root.find("DIBI_YesNo")?.properties["NativeAsset"] = awardResources()[score >= 900 ? "awardok" : "awardno"]
        for (name,threshold) in [("Bronze",900),("Silver",1200),("Gold",1500)] {
            let medal = root.find("DIBIS_\(name)")
            medal?.properties["ImageIndex"] = 0
            medal?.properties["Opacity"] = score >= threshold ? 255 : 120
        }
        root.find("DIBBS_Print")?.properties["Visible"] = score >= 900
        needsDisplay = true
    }

    func renderAwardScores() {
        guard let learner = currentLearner else { return }
        let font = NSFont(name:"Arial",size:13) ?? NSFont.systemFont(ofSize:13)
        let rows = learner.bestScores.sorted { $0.key < $1.key }.prefix(9)
        for (offset,entry) in rows.enumerated() {
            let game = entry.key.replacingOccurrences(of:"TForm_",with:"")
            let label = "\(game)  \(entry.value)"
            label.draw(in:NSRect(x:138,y:546+offset*18,width:293,height:18),withAttributes:[.font:font,.foregroundColor:NSColor.black])
        }
    }

    func printAward() {
        guard let learner = currentLearner, learner.total >= 900 else { return }
        let medal = learner.total >= 1500 ? "gold" : (learner.total >= 1200 ? "silver" : "bronze")
        let page = EuroTalkCertificateView(resources:resources,assets:awardResources(),learner:learner,medal:medal)
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.paperSize = NSSize(width:595,height:842)
        info.leftMargin = 0; info.rightMargin = 0; info.topMargin = 0; info.bottomMargin = 0
        let operation = NSPrintOperation(view:page,printInfo:info)
        operation.showsPrintPanel = true
        operation.run()
    }
}
