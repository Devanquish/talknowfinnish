import AppKit
import AVFoundation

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
        awardAnimationSerial += 1
        awardScalePlayer?.stop(); awardEffectPlayer?.stop()
        // TForm_Award is a four-stage state list: 0→900, 900→1200,
        // 1200→1500 and 1500→1800.  1800 is the Perfect threshold, not a
        // cap: the EXE preserves and displays any higher accumulated score.
        let score = currentLearner?.total ?? 0
        root.find("Label_Name")?.properties["Caption"] = currentLearner?.name ?? "Ученик"
        root.find("Label_Score")?.properties["Caption"] = "0"
        root.find("DIBI_YesNo")?.properties["Visible"] = true
        root.find("DIBI_YesNo")?.properties["NativeAsset"] = awardResources()[score >= 900 ? "awardok" : "awardno"]
        for name in ["Bronze","Silver","Gold"] {
            let medal = root.find("DIBIS_\(name)")
            medal?.properties["ImageIndex"] = 0
            medal?.properties["Opacity"] = 120
        }
        root.find("DIBBS_Print")?.properties["Visible"] = false
        needsDisplay = true
        startAwardSequence(score)
    }

    private func playAwardTrack(_ name: String, into slot: Bool) -> Double {
        guard let player = try? AVAudioPlayer(contentsOf: resources.appendingPathComponent("audio/" + name)) else { return 0 }
        player.volume = courseVolume
        player.play()
        if slot { awardScalePlayer = player } else { awardEffectPlayer = player }
        return player.duration
    }

    private func awardLater(_ delay: Double, _ action: @escaping () -> Void) {
        let serial = awardAnimationSerial
        DispatchQueue.main.asyncAfter(deadline:.now()+delay) { [weak self] in
            guard let self, self.screen == "TForm_Award", self.awardAnimationSerial == serial else { return }
            action()
        }
    }

    private func animateAwardScore(from: Int, to: Int, duration: Double, done: @escaping () -> Void) {
        let start = ProcessInfo.processInfo.systemUptime
        func tick() {
            let fraction = min(1, max(0, (ProcessInfo.processInfo.systemUptime-start)/max(0.001,duration)))
            root.find("Label_Score")?.properties["Caption"] = String(Int((Double(from)+Double(to-from)*fraction).rounded()))
            needsDisplay = true
            if fraction < 1 { awardLater(1.0/30.0,tick) } else { done() }
        }
        tick()
    }

    private func startAwardSequence(_ score: Int) {
        // The original scales each completed point range by Scale.wav / 1800.
        let scaleDuration = max(0.1, playAwardTrack("scale.wav",into:true))
        advanceAwardStage(score,from:0,to:900,scaleDuration:scaleDuration,medal:nil,effect:nil)
    }

    private func advanceAwardStage(_ score: Int, from: Int, to: Int, scaleDuration: Double, medal: String?, effect: String?) {
        // GoldEntry uses the actual total (not min(total, 1800)); 1800 only
        // selects the following Perfect state.
        let endpoint = to == 1800 ? score : min(score,to)
        let duration = Double(max(0,endpoint-from)) * scaleDuration / 1800.0
        // Bronze/Silver/Gold state entries reveal their medal and play the
        // corresponding ding at the start of the following score interval.
        if let medal, score >= from {
            root.find("DIBIS_\(medal)")?.properties["Opacity"] = 255
            if let effect { _ = playAwardTrack(effect,into:false) }
        }
        animateAwardScore(from:from,to:endpoint,duration:duration) {
            guard score >= to else { self.finishAwardSequence(score); return }
            switch to {
            case 900: self.advanceAwardStage(score,from:900,to:1200,scaleDuration:scaleDuration,medal:"Bronze",effect:"bading.wav")
            case 1200: self.advanceAwardStage(score,from:1200,to:1500,scaleDuration:scaleDuration,medal:"Silver",effect:"sading.wav")
            case 1500: self.advanceAwardStage(score,from:1500,to:1800,scaleDuration:scaleDuration,medal:"Gold",effect:"gading.wav")
            default:
                _ = self.playAwardTrack("applause.wav",into:false)
                self.finishAwardSequence(score)
            }
        }
    }

    private func finishAwardSequence(_ score: Int) {
        root.find("Label_Score")?.properties["Caption"] = String(score)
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
