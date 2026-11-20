import AppKit

extension CourseView {
    // TBlendTransition blends whole before/after scenes, including overlapping chips.
    func blendGameScene(_ duration: Double, change: () -> Void, done: @escaping () -> Void) {
        if gameTesting { change(); done(); return }
        let previous = NSImage(size:NSSize(width:1024,height:768))
        let regions = hitRegions
        previous.lockFocusFlipped(true)
        NSColor.black.setFill(); NSRect(x:0,y:0,width:1024,height:768).fill()
        render(root,offset:.zero,isRoot:true)
        previous.unlockFocus()
        hitRegions = regions
        change()
        gameBlendImage = previous; gameBlendProgress = 0
        animateNative(duration,update: { progress in
            self.gameBlendProgress = progress
        },done: {
            self.gameBlendImage = nil; self.gameBlendProgress = 1
            done()
        })
    }
}
