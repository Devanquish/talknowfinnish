import AppKit

extension CourseView {
    // Capture both scenes at the Windows canvas size. Blending a translucent
    // full-window image on a Retina backing store can stall an entire transition.
    func captureGameScene() -> CGImage? {
        guard let context = gameBitmap() else { return nil }
        let regions = hitRegions
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState(); hitRegions = regions }
        context.translateBy(x:0,y:768)
        context.scaleBy(x:1,y:-1)
        NSGraphicsContext.current = NSGraphicsContext(cgContext:context,flipped:true)
        NSColor.black.setFill(); NSRect(x:0,y:0,width:1024,height:768).fill()
        render(root,offset:.zero,isRoot:true)
        if screen == "TForm_Speak" { renderSpeakStrip() }
        if screen == "TForm_Records" { renderRecordsNames() }
        if screen == "TForm_ChooseName" { renderChooseNameList() }
        if screen == "TForm_TypeName" || screen == "TForm_ChooseName", let field = nameEntry {
            NSGraphicsContext.saveGraphicsState()
            let transform = NSAffineTransform()
            transform.translateX(by:(field.frame.minX-origin.x)/canvasScale,yBy:(field.frame.minY-origin.y)/canvasScale)
            transform.scale(by:1/canvasScale)
            transform.concat()
            field.draw(field.bounds)
            NSGraphicsContext.restoreGraphicsState()
        }
        if screen == "TForm_Award" { renderAwardScores() }
        return context.makeImage()
    }

    private func gameBitmap() -> CGContext? {
        CGContext(data:nil,width:1024,height:768,bitsPerComponent:8,bytesPerRow:4096,
                  space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue)
    }

    func blendGameScene(_ duration: Double, change: () -> Void, done: @escaping () -> Void) {
        guard !gameTesting, let before = captureGameScene() else { change(); done(); return }
        change()
        guard let after = captureGameScene(), let context = gameBitmap() else { done(); return }
        let rect = CGRect(x:0,y:0,width:1024,height:768)
        animateNative(duration,update: { progress in
            context.setAlpha(1)
            context.draw(before,in:rect)
            context.setAlpha(progress)
            context.draw(after,in:rect)
            if let frame = context.makeImage() {
                self.gameBlendImage = NSImage(cgImage:frame,size:rect.size)
            }
            self.gameBlendProgress = progress
        },done: {
            self.gameBlendImage = nil; self.gameBlendProgress = 1
            done()
        })
    }
}

extension CourseView {
    // All game Stop handlers post 0x8000 with transition 2. Main 005455f0
    // selects TWipeTransition at 005456cf (500 ms, BandWidth 50, direction 2).
    func beginMenuWipe(_ previous:CGImage,effect:MenuEffect) {
        menuWipe = (NSImage(cgImage:previous,size:NSSize(width:1024,height:768)),ProcessInfo.processInfo.systemUptime,effect)
        let generation = gameGeneration
        let enteringName = screen == "TForm_TypeName" || screen == "TForm_ChooseName"
        if enteringName { nameEntry?.isHidden = true }
        func tick() {
            guard generation == self.gameGeneration, let wipe = self.menuWipe else { return }
            self.needsDisplay = true
            if ProcessInfo.processInfo.systemUptime - wipe.start >= wipe.effect.duration {
                self.menuWipe = nil
                if self.screen == "TForm_Award" { self.startAwardSequence(self.currentLearner?.total ?? 0) }
                if enteringName, let field = self.nameEntry {
                    field.isHidden = false
                    self.window?.makeFirstResponder(field)
                }
            } else {
                DispatchQueue.main.asyncAfter(deadline:.now()+1.0/60,execute:tick)
            }
        }
        tick()
    }

    func drawMenuWipe(_ image:NSImage,elapsed:Double,forward:Bool = false) {
        let edge = 1024 - 1074 * min(1,max(0,elapsed/0.5))
        guard edge > -50, let context = NSGraphicsContext.current?.cgContext,
              let gradient = CGGradient(colorsSpace:CGColorSpaceCreateDeviceRGB(),
                colors:[NSColor.black.cgColor,NSColor.clear.cgColor] as CFArray,locations:nil) else { return }
        context.saveGState()
        defer { context.restoreGState() }
        // Main 00545682 uses direction 1 on entry. Reverse only the mask.
        let left = forward ? 1024-edge-50 : 0
        context.clip(to:CGRect(x:left,y:0,width:edge+50,height:768))
        context.beginTransparencyLayer(auxiliaryInfo:nil)
        image.draw(in:NSRect(x:0,y:0,width:1024,height:768),from:.zero,operation:.sourceOver,
                   fraction:1,respectFlipped:true,hints:nil)
        context.setBlendMode(.destinationIn)
        let start = forward ? 1024-edge : edge
        context.drawLinearGradient(gradient,start:CGPoint(x:start,y:0),end:CGPoint(x:start+(forward ? -50 : 50),y:0),
                                   options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
        context.endTransparencyLayer()
    }
}

// Main message 0x8000: selectors 3, 4 and 5 at 54571c, 545769, 5457b3.
enum MenuEffect {
    case right, left, outward, inward, blend, radial

    var duration: TimeInterval { self == .radial ? 2 : 0.5 }

    // 00542b54 reads an integer from the disc Config.txt. The caller at
    // 00543c15 supplies 1 if Defaults/Fancy is missing or malformed.
    static func introEffect(config:String) -> MenuEffect {
        var defaults = false
        for line in config.split(whereSeparator: { $0.isNewline }) {
            let item = line.trimmingCharacters(in:.whitespaces).lowercased()
            if item.hasPrefix("[") {
                defaults = item == "[defaults]"
                continue
            }
            guard defaults, let equals = item.firstIndex(of:"="),
                  item[..<equals].trimmingCharacters(in:.whitespaces) == "fancy" else { continue }
            let value = item[item.index(after:equals)...].trimmingCharacters(in:.whitespaces)
            return Int32(value) == 0 ? .right : .radial
        }
        return .radial
    }

    static func panel(from:String,to:String,intro:MenuEffect) -> MenuEffect? {
        switch (from,to) {
        case ("TForm_NewUser","TForm_Menu"): return intro
        case ("TForm_StartNew","TForm_TypeName"), ("TForm_StartNew","TForm_ChooseName"),
             ("TForm_TypeName","TForm_NewUser"), ("TForm_ChooseName","TForm_Menu"): return .right
        case ("TForm_TypeName","TForm_StartNew"), ("TForm_ChooseName","TForm_StartNew"),
             ("TForm_Menu","TForm_StartNew"): return .left
        case ("TForm_Menu","TForm_Award"), ("TForm_StartNew","TForm_Records"),
             ("TForm_StartNew","TForm_Language"): return .outward
        case ("TForm_Award","TForm_Menu"), ("TForm_Records","TForm_StartNew"),
             ("TForm_Language","TForm_StartNew"): return .inward
        case ("TForm_Records","TForm_TypeName"), ("TForm_TypeName","TForm_Records"),
             ("TForm_Menu","TForm_Actor"), ("TForm_Actor","TForm_Menu"),
             ("TForm_Menu","TForm_Language"), ("TForm_Language","TForm_Menu"),
             ("TForm_Records","TForm_Language"), ("TForm_Language","TForm_Records"): return .blend
        default: return nil
        }
    }
}

extension CourseView {
    func drawTransition(_ image:NSImage,elapsed:Double,effect:MenuEffect) {
        if effect == .right || effect == .left {
            drawMenuWipe(image,elapsed:elapsed,forward:effect == .right)
            return
        }
        let t = min(1,max(0,elapsed/effect.duration))
        let canvas = NSRect(x:0,y:0,width:1024,height:768)
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        if effect == .radial {
            // TRadialTransition 004da3f4, 004db998. Advance along a quarter
            // of the perimeter from both vertical poles, not at constant angle.
            if t >= 1 { return }
            let distance = (896*t).rounded(.toNearestOrEven)
            let x = min(512,distance)
            let y = max(0,distance-512)
            let mask = NSBezierPath(rect:canvas)
            mask.windingRule = .evenOdd
            for top in [true,false] {
                let edge: CGFloat = top ? 0 : 768
                let end = top ? y : 768-y
                mask.move(to:NSPoint(x:512,y:384))
                mask.line(to:NSPoint(x:512-x,y:end))
                mask.line(to:NSPoint(x:512-x,y:edge))
                mask.line(to:NSPoint(x:512+x,y:edge))
                mask.line(to:NSPoint(x:512+x,y:end))
                mask.close()
            }
            mask.addClip()
        } else if effect != .blend {
            // TWipeTransition 4cfc95 computes integer insets from both axes.
            let fraction = effect == .outward ? t : 1-t
            let dx = (1024 - Int((1024*fraction).rounded(.toNearestOrEven))) / 2
            let dy = (768 - Int((768*fraction).rounded(.toNearestOrEven))) / 2
            let centre = canvas.insetBy(dx:CGFloat(dx),dy:CGFloat(dy))
            let mask = NSBezierPath(rect:centre)
            if effect == .outward {
                mask.appendRect(canvas)
                mask.windingRule = .evenOdd
            }
            mask.addClip()
        }
        image.draw(in:canvas,from:.zero,operation:.sourceOver,
                   fraction:effect == .blend ? 1-t : 1,respectFlipped:true,hints:nil)
    }
}
