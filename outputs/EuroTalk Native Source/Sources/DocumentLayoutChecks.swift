import AppKit

extension CourseView {
    func runDocumentLayoutChecks(to folder: URL) throws {
        func require(_ value: Bool, _ message: String) throws {
            if !value { throw NSError(domain: "DocumentLayoutCheck", code: 1,
                userInfo: [NSLocalizedDescriptionKey: message]) }
        }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let savedFrame = frame
        defer { frame = savedFrame; show("TForm_StartNew") }
        for filename in ["PCReadMe.rtf", "Licence.rtf"] {
            show("TForm_StartNew"); showStartDocument(filename)
            guard let scroll = startDocument, let text = scroll.documentView as? NSTextView,
                  let manager = text.layoutManager, let container = text.textContainer else {
                throw NSError(domain: "DocumentLayoutCheck", code: 2)
            }
            var referenceWidth: CGFloat?
            var referenceHeight: CGFloat?
            for size in [NSSize(width:1024,height:768), NSSize(width:640,height:500),
                         NSSize(width:1536,height:1152), NSSize(width:1024,height:768)] {
                frame = NSRect(origin:.zero,size:size)
                layoutStartDocument(); layoutSubtreeIfNeeded()
                manager.ensureLayout(for:container)
                let used = manager.usedRect(for:container)
                if let width = referenceWidth, let height = referenceHeight {
                    try require(abs(container.containerSize.width-width)<0.1 && abs(used.height-height)<0.1,
                                "Resizing must preserve original document wrapping: \(filename) at \(size)")
                } else { referenceWidth = container.containerSize.width; referenceHeight = used.height }
                let mapped = text.convert(NSRect(x:0,y:0,width:100,height:100),to:self)
                try require(abs(mapped.width-100*canvasScale)<0.1 && abs(mapped.height-100*canvasScale)<0.1,
                            "Text must scale with canvas, not only its containing frame")
                let expected = NSRect(x:origin.x+342*canvasScale,y:origin.y+212*canvasScale,
                                      width:341*canvasScale,height:265*canvasScale)
                try require(scroll.frame == expected,"Document remains aligned with original panel")
                let picture = NSImage(size:size)
                picture.lockFocusFlipped(true)
                displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
                picture.unlockFocus()
                if let tiff = picture.tiffRepresentation,
                   let rep = NSBitmapImageRep(data:tiff), let png = rep.representation(using:.png,properties:[:]) {
                    try png.write(to:folder.appendingPathComponent("\(filename)-\(Int(size.width)).png"))
                }
            }
            guard let close = root.find("DIBBS_BoxExit") else { throw NSError(domain:"DocumentLayoutCheck",code:3) }
            activate(close)
            try require(startDocument == nil && scroll.superview == nil,"Leaving removes document overlay")
        }
        print("Document layout checks passed: both original RTFs at three window sizes, stable wrapping, matching text/canvas scale and overlay removal.")
    }
}
