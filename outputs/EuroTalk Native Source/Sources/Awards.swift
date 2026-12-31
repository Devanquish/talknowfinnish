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
    // Certificate is a single Windows print canvas. AppKit's automatic
    // pagination can otherwise spill the final fraction of a point onto page 2.
    override func knowsPageRange(_ range:NSRangePointer) -> Bool {
        range.pointee = NSRange(location:1,length:1)
        return true
    }
    override func rectForPage(_ page:Int) -> NSRect { bounds }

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
        // Keep the entire value on one line inside the original label.
        func drawLabel(_ text:String, in box:NSRect, font:NSFont, color:NSColor) {
            guard !text.isEmpty else { return }
            let size = text.size(withAttributes:[.font:font])
            let ratio = min(1,box.width/max(1,size.width),box.height/max(1,size.height))
            let fitted = NSFontManager.shared.convert(font,toSize:font.pointSize*ratio)
            let label = NSAttributedString(string:text,attributes:[.font:fitted,.foregroundColor:color])
            let measured = label.size()
            label.draw(at:NSPoint(x:box.midX-measured.width/2,y:box.midY-measured.height/2))
        }
        let scoreFont = NSFont(name:"Arial",size:56*scale) ?? NSFont.systemFont(ofSize:56*scale)
        drawLabel(String(learner.total),in:rect(531,812,108,56),font:scoreFont,color:.white)
        drawAsset("toplogo",at:rect(243,135,182,157))
        drawAsset("botlogo",at:rect(417,1285,339,57))
        drawAsset("leftsig",at:rect(155,1200,209,155))
        drawAsset("rightsig",at:rect(812,1200,209,155))
        drawAsset("target",at:rect(199,805,214,70))
        drawAsset("source",at:rect(764,805,214,70))
        let key = medal == "bronze" ? "batext" : (medal == "silver" ? "satext" : "gatext")
        drawAsset(key,at:rect(130,934,916,281))
        let nameFont = NSFont(name:"TimesNewRomanPS-BoldItalicMT",size:56*scale) ?? NSFont.boldSystemFont(ofSize:56*scale)
        drawLabel(learner.name,in:rect(130,984,916,54),font:nameFont,color:.black)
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
            medal?.properties["Opacity"] = 255
        }
        root.find("DIBBS_Print")?.properties["Enabled"] = false
        needsDisplay = true
        // 00546c0d dispatches 0x8000 after the form transition. Award
        // starts its state list in 00525324, not in FormCreate.
        if menuWipe == nil { startAwardSequence(score) }
    }

    private func playAwardTrack(_ name: String, into slot: Bool) -> Double {
        guard let player = try? AVAudioPlayer(contentsOf: resources.appendingPathComponent("audio/" + name)) else { return 0 }
        player.volume = playbackVolume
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

    private func setAwardScore(_ score:Int) {
        // 00525368: angle constants 0052544c/5c, centre (513,389), radius 129.
        let angle = Double(score) * 4.27 / 1800 + 1.01
        let blob = root.find("DIBI_Blob")
        blob?.properties["Left"] = Int((513 - 129*sin(angle)).rounded(.toNearestOrEven)) - 9
        blob?.properties["Top"] = Int((389 + 129*cos(angle)).rounded(.toNearestOrEven)) - 9
        root.find("Label_Score")?.properties["Caption"] = String(score)
        needsDisplay = true
    }

    // 004a72d7 uses elapsed whole milliseconds and signed integer division.
    private static func awardValue(from: Int, to: Int, elapsed: Int, duration: Int) -> Int {
        guard duration > 0, elapsed < duration else { return to }
        return from + (to-from) * max(0,elapsed) / duration
    }

    private func animateAwardScore(from: Int, to: Int, duration: Int, done: @escaping () -> Void) {
        let start = ProcessInfo.processInfo.systemUptime
        func tick() {
            let elapsed = Int((ProcessInfo.processInfo.systemUptime-start)*1000)
            setAwardScore(Self.awardValue(from:from,to:to,elapsed:elapsed,duration:duration))
            if elapsed < duration {
                awardLater(min(1.0/30, Double(duration-elapsed)/1000), tick)
            } else { done() }
        }
        tick()
    }

    func startAwardSequence(_ score: Int) {
        // The original scales each completed point range by Scale.wav / 1800.
        let scaleDuration = Int(max(0.1, playAwardTrack("scale.wav",into:true))*1000)
        advanceAwardStage(score,from:0,to:900,scaleDuration:scaleDuration,medal:nil,effect:nil)
    }

    private func advanceAwardStage(_ score: Int, from: Int, to: Int, scaleDuration: Int, medal: String?, effect: String?) {
        // GoldEntry uses the actual total (not min(total, 1800)); 1800 only
        // selects the following Perfect state.
        let endpoint = to == 1800 ? score : min(score,to)
        let duration = max(0,endpoint-from) * scaleDuration / 1800
        // Bronze/Silver/Gold state entries reveal their medal and play the
        // corresponding ding at the start of the following score interval.
        if let medal, score >= from {
            // 005255d0 / 00525698 / 00525760 run strip frames 0...11 over
            // 0x4b0 ms independently of the remaining score interval.
            if let strip = root.find("DIBIS_\(medal)") {
                for frame in 1...11 {
                    awardLater(1.2 * Double(frame) / 11) {
                        strip.properties["ImageIndex"] = frame
                        self.needsDisplay = true
                    }
                }
            }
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
        setAwardScore(score)
        // FinishedEntry 0052583c stops the scale and selects WRDK/WRDN
        // from the same threshold that controls the print button.
        awardScalePlayer?.stop()
        let printable = score >= 900
        root.find("DIBBS_Print")?.properties["Enabled"] = printable
        needsDisplay = true
        playStandaloneAudio(printable ? "7wrdk.mp3" : "7wrdn.mp3")
    }

    // 00524cec draws learners, not game keys. Comparator 004c0670 sorts
    // by descending total. Keep the current row in the ten-line viewport.
    func awardRows() -> [LearnerProfile] {
        let sorted = rankedLearnerIndices().map { learnerProfiles[$0] }
        let current = sorted.firstIndex { $0.id == currentProfileID } ?? 0
        return Array(sorted.dropFirst(max(0,current-9)).prefix(10))
    }

    func renderAwardScores() {
        guard let list = root.find("DIBI_List"), list.visible else { return }
        let area = NSRect(x:list.number("Left"),y:list.number("Top"),width:list.number("Width"),height:list.number("Height"))
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        area.clip()
        for (index,learner) in awardRows().enumerated() {
            let selected = learner.id == currentProfileID
            let font = NSFont(name:selected ? "Arial Bold" : "Arial",size:16) ?? NSFont.systemFont(ofSize:16)
            let style:[NSAttributedString.Key:Any] = [.font:font,.foregroundColor:selected ? NSColor.red : NSColor.black]
            let y = area.minY + CGFloat(index*18)
            let points = String(learner.total)
            points.draw(at:NSPoint(x:area.minX+40-points.size(withAttributes:style).width,y:y),withAttributes:style)
            learner.name.draw(at:NSPoint(x:area.minX+60,y:y),withAttributes:style)
        }
    }

    func certificatePage(for learner:LearnerProfile) -> EuroTalkCertificateView? {
        guard learner.total >= 900 else { return nil }
        let medal = learner.total >= 1500 ? "gold" : (learner.total >= 1200 ? "silver" : "bronze")
        let page = EuroTalkCertificateView(resources:resources,assets:awardResources(),learner:learner,medal:medal)
        page.localize = { [weak self] in self?.localizedSourceImage($0,fallback:$1) }
        return page
    }

    func printAward() {
        guard let learner = currentLearner, let page = certificatePage(for:learner) else { return }
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.paperSize = NSSize(width:595,height:842)
        info.leftMargin = 0; info.rightMargin = 0; info.topMargin = 0; info.bottomMargin = 0
        let operation = NSPrintOperation(view:page,printInfo:info)
        operation.showsPrintPanel = true
        operation.run()
    }
}

extension CourseView {
    func runAwardVoiceChecks(to folder:URL) throws {
        // Scale.wav = 9334 whole ms. Check every boundary without relying on
        // AppKit scheduling. Each integer value must own its entire interval.
        var samples = 0
        for (start,end,ms) in [(0,900,4667),(900,1200,1555),(1200,1500,1555),(1500,1800,1555),(900,900,0),(900,901,5)] {
            for t in 0...ms {
                let value = Self.awardValue(from:start,to:end,elapsed:t,duration:ms)
                let scaled = (end-start)*t
                guard t == ms ? value == end :
                        ((value-start)*ms <= scaled && scaled < (value-start+1)*ms) else {
                    throw NSError(domain:"Award interpolation at \(start) + \(t)ms",code:value)
                }
                samples += 1
            }
        }
        print("Award integer interpolation",samples,"samples")
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        courseVolume = 0
        for (language,score) in [(7,0),(7,899),(7,900),(102,1200),(2,1500),(7,1800),(153,0)] {
            selectSourceLanguage(language)
            learnerProfiles = [LearnerProfile(id:"test",name:"Alex",createdAt:Date(),lastUsed:Date(),
                sessions:1,bestScores:["TForm_WordsEasy":score])]
            if score == 900 {
                for n in 1...11 {
                    learnerProfiles.append(LearnerProfile(id:String(n),name:"Student \(n)",createdAt:Date(),lastUsed:Date(),
                        sessions:1,bestScores:["TForm_WordsEasy":900+n]))
                }
            }
            currentProfileID = "test"
            show("TForm_Award")
            guard let button = root.find("DIBBS_Print"), button.visible, !canActivate(button) else {
                throw NSError(domain:"AwardVoice.initialButton",code:score)
            }
            let deadline = Date().addingTimeInterval((awardScalePlayer?.duration ?? 0)+3)
            while awardScalePlayer?.isPlaying == true || (audio == nil && language != 153) {
                guard Date() < deadline else { throw NSError(domain:"AwardVoice.timeout",code:score) }
                RunLoop.current.run(until:Date().addingTimeInterval(0.02))
            }
            let expected = language == 153 ? nil : "\(language)wrd\(score >= 900 ? "k" : "n").mp3"
            let points = [0:[395,449],899:[504,251],900:[504,251],1200:[589,283],1500:[632,361],1800:[613,449]]
            guard let xy = points[score], let blob = root.find("DIBI_Blob"),
                  Int(blob.number("Left")) == xy[0], Int(blob.number("Top")) == xy[1],
                  score != 900 || awardRows().map({$0.total}) == Array((900...909).reversed()),
                  canActivate(button) == (score >= 900),
                  root.find("Label_Score")?.string("Caption") == String(score),
                  audio?.url?.lastPathComponent.lowercased() == expected,
                  expected == nil || audio?.isPlaying == true else {
                throw NSError(domain:"AwardVoice.\(language)",code:score)
            }
            if score >= 900 {
                RunLoop.current.run(until:Date().addingTimeInterval(1.35))
            }
            for (name,threshold) in [("Bronze",900),("Silver",1200),("Gold",1500)] {
                guard root.find("DIBIS_\(name)")?.number("ImageIndex") == (score >= threshold ? 11 : 0) else {
                    throw NSError(domain:"AwardVoice.medal."+name,code:score)
                }
            }
            try exportSnapshot(to:folder.appendingPathComponent("award-\(language)-\(score).png").path)
            guard let label = root.find("Label_Score") else { throw NSError(domain:"AwardVoice.label",code:score) }
            let frame = NSRect(x:0,y:0,width:label.number("Width"),height:label.number("Height"))
            let layout = labelLayout(label,in:frame)
            let hit = hitRegions.reversed().first { $0.1.contains(NSPoint(x:512,y:715)) && canActivate($0.0) }?.0
            guard String(score).size(withAttributes:[.font:layout.font]).width <= frame.width,
                  (hit === button) == (score >= 900) else { throw NSError(domain:"AwardVoice.layout",code:score) }
            let recording = audio
            show("TForm_Menu")
            guard recording?.isPlaying != true else { throw NSError(domain:"AwardVoice.exit",code:score) }
        }
        print("Award voice checks passed for seven results, print threshold, missing speech and exit")
    }
}
