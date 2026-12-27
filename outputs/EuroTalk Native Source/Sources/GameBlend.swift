import AppKit

extension CourseView {
    // Capture both scenes at the Windows canvas size. Blending a translucent
    // full-window image on a Retina backing store can stall an entire transition.
    private func captureGameScene() -> CGImage? {
        guard let context = gameBitmap() else { return nil }
        let regions = hitRegions
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState(); hitRegions = regions }
        context.translateBy(x:0,y:768)
        context.scaleBy(x:1,y:-1)
        NSGraphicsContext.current = NSGraphicsContext(cgContext:context,flipped:true)
        NSColor.black.setFill(); NSRect(x:0,y:0,width:1024,height:768).fill()
        render(root,offset:.zero,isRoot:true)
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
