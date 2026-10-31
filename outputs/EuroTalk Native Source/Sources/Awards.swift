import AppKit
import AVFoundation

final class EuroTalkCertificateView: NSView {
    var localize: (([String:Any],NSImage) -> NSImage?)?
    override var isFlipped: Bool { true }
    let resources: URL
    let assets: [String:[String:Any]]
    let learner: LearnerProfile
    let medal: String
    // TForm_Certificate's print canvas is 1177 × 1519.  It is intentionally
    // not an A4 redraw: Delphi used poPrintToFit on this exact form canvas.
    let originalWidth: CGFloat = 1177
    let originalHeight: CGFloat = 1519
    init(resources: URL, assets: [String:[String:Any]], learner: LearnerProfile, medal: String) {
        self.resources = resources; self.assets = assets; self.learner = learner; self.medal = medal
        super.init(frame:NSRect(x:0,y:0,width:595,height:842))
    }
    required init?(coder: NSCoder) { fatalError("Not used") }
    func drawAsset(_ key: String, at rect: NSRect) {
        guard let file = assets[key]?["file"] as? String,
              let fallback = NSImage(contentsOf:resources.appendingPathComponent("assets/"+file)),
              let picture = localize?(assets[key] ?? [:],fallback) ?? fallback as NSImage? else { return }
        picture.draw(in:rect,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
    }
    override func draw(_ dirtyRect: NSRect) {
        NSColor.white.setFill(); bounds.fill()
        let scale = min(bounds.width / originalWidth, bounds.height / originalHeight)
        let origin = NSPoint(x:(bounds.width-originalWidth*scale)/2, y:(bounds.height-originalHeight*scale)/2)
        func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> NSRect {
            NSRect(x:origin.x+x*scale, y:origin.y+y*scale, width:width*scale, height:height*scale)
        }
        // The layout already contains the certificate border and fixed
        // artwork.  Dynamic Delphi controls replace the sample medal/name.
        drawAsset("layout",at:rect(98,125,981,1266))
        // The disc's layout contains sample text/signatures. Native dynamic
        // overlays must replace those pixels rather than overprint them.
        NSColor.white.setFill()
        rect(130,934,916,281).fill()
        rect(155,1200,209,155).fill()
        rect(812,1200,209,155).fill()
        drawAsset(medal,at:rect(393,149,633,603))
        drawAsset("score",at:rect(498,752,192,190))
        let centered = NSMutableParagraphStyle(); centered.alignment = .center
        let scoreFont = NSFont(name:"Arial",size:56*scale) ?? NSFont.systemFont(ofSize:56*scale)
        String(learner.total).draw(in:rect(531,812,108,56),withAttributes:[.font:scoreFont,.foregroundColor:NSColor.white,.paragraphStyle:centered])
        drawAsset("toplogo",at:rect(243,135,182,157))
        drawAsset("botlogo",at:rect(417,1285,339,57))
        drawAsset("leftsig",at:rect(155,1200,209,155))
        drawAsset("rightsig",at:rect(812,1200,209,155))
        drawAsset("target",at:rect(199,805,214,70))
        drawAsset("source",at:rect(764,805,214,70))
        let key = medal == "bronze" ? "batext" : (medal == "silver" ? "satext" : "gatext")
        drawAsset(key,at:rect(130,934,916,281))
        let nameFont = NSFont(name:"TimesNewRomanPS-BoldItalicMT",size:56*scale) ?? NSFont.boldSystemFont(ofSize:56*scale)
        learner.name.draw(in:rect(130,984,916,54),withAttributes:[.font:nameFont,.foregroundColor:NSColor.black,.paragraphStyle:centered])
    }
}

extension CourseView {
    func awardResources() -> [String:[String:Any]] {
        guard let bytes = try? Data(contentsOf:resources.appendingPathComponent("award.json")),
              var images = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] else { return [:] }
        if let lists = forms["TForm_Certificate"]?["imageLists"] as? [String:[[String:Any]]],
           let layout = lists["DIBVIL_General"]?.first {
            images["layout"] = layout
            // TForm_Certificate swaps the localized title pair at indices
            // 5/6, then overlays them in the two original positions.
            if let target = lists["DIBVIL_General"]?[6] { images["target"] = target }
            if let source = lists["DIBVIL_General"]?[5] { images["source"] = source }
        }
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
        page.localize = { [weak self] in self?.localizedSourceImage($0,fallback:$1) }
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.paperSize = NSSize(width:595,height:842)
        info.leftMargin = 0; info.rightMargin = 0; info.topMargin = 0; info.bottomMargin = 0
        let operation = NSPrintOperation(view:page,printInfo:info)
        operation.showsPrintPanel = true
        operation.run()
    }
}
