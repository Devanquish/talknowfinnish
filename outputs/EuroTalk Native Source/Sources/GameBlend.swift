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
    func beginMenuWipe(_ previous:CGImage,forward:Bool) {
        menuWipe = (NSImage(cgImage:previous,size:NSSize(width:1024,height:768)),ProcessInfo.processInfo.systemUptime,forward)
        let generation = gameGeneration
        func tick() {
            guard generation == self.gameGeneration, let wipe = self.menuWipe else { return }
            self.needsDisplay = true
            if ProcessInfo.processInfo.systemUptime - wipe.start >= 0.5 {
                self.menuWipe = nil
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
