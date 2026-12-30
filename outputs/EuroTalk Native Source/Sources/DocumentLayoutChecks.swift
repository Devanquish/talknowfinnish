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
        func checkBoxControls() throws {
            let active = hitRegions.filter { canActivate($0.0) }.map { $0.0.name }
            try require(active == ["DIBBS_BoxExit"],"Controls behind Start box: \(active)")
        }
        show("TForm_StartNew")
        showStartInformation()
        let info = NSImage(size:bounds.size)
        info.lockFocusFlipped(true)
        displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
        info.unlockFocus()
        try checkBoxControls()
        navigateBack()
        for name in ["DIBBS_Quit","DIBBS_Help","DIBBS_Start"] {
            try require(root.find(name).map(canActivate) == true,"Missing restored control "+name)
        }
        for filename in ["PCReadMe.rtf", "Licence.rtf"] {
            show("TForm_StartNew"); showStartDocument(filename)
            guard let scroll = startDocument, let text = scroll.documentView as? NSTextView,
                  let manager = text.layoutManager, let container = text.textContainer else {
                throw NSError(domain: "DocumentLayoutCheck", code: 2)
            }
            var referenceWidth: CGFloat?
            var referenceHeight: CGFloat?
            var readingPosition: CGFloat?
            for size in [NSSize(width:1024,height:768), NSSize(width:640,height:500),
                         NSSize(width:937,height:703), NSSize(width:1249,height:725),
                         NSSize(width:1536,height:1152), NSSize(width:1024,height:768)] {
                frame = NSRect(origin:.zero,size:size)
                layoutSubtreeIfNeeded()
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
                let windowsWidth: CGFloat = filename == "PCReadMe.rtf" ? 324 : 341
                try require(text.bounds.width == windowsWidth, "Windows RichEdit client width for "+filename)
                let clip = scroll.contentView
                let visible = clip.documentVisibleRect
                let lastLine = used.maxY + text.textContainerInset.height
                try require((lastLine > visible.height) == (filename == "PCReadMe.rtf") && lastLine <= text.bounds.height + 1,
                            "Last line must fit the scrollable document: \(filename) \(lastLine) vs \(text.bounds)")
                if let position = readingPosition {
                    try require(abs(visible.minY-position)<2,
                                "Reading position moved: \(position) to \(visible.minY) at \(size)")
                }
                func scrollTo(_ y: CGFloat) {
                    let proposed = NSRect(x:0,y:y,width:clip.bounds.width,height:clip.bounds.height)
                    clip.scroll(to:clip.constrainBoundsRect(proposed).origin)
                    scroll.reflectScrolledClipView(clip)
                }
                scrollTo(text.bounds.height)
                try require(clip.documentVisibleRect.maxY >= lastLine - 1,
                            "Unreachable last line of \(filename) at \(size)")
                scrollTo(0)
                let picture = NSImage(size:size)
                picture.lockFocusFlipped(true)
                displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
                picture.unlockFocus()
                try checkBoxControls()
                let centre = NSPoint(x:origin.x+518*canvasScale,y:origin.y+505*canvasScale)
                guard let event = NSEvent.mouseEvent(with:.leftMouseDown,location:convert(centre,to:nil),
                        modifierFlags:[],timestamp:0,windowNumber:window?.windowNumber ?? 0,context:nil,
                        eventNumber:1,clickCount:1,pressure:1) else { throw NSError(domain:"DocumentPointer",code:4) }
                try require(hit(event)?.name == "DIBBS_BoxExit" && !scroll.frame.contains(centre),
                            "Return arrow blocked at \(size)")
                if let tiff = picture.tiffRepresentation,
                   let rep = NSBitmapImageRep(data:tiff), let png = rep.representation(using:.png,properties:[:]) {
                    try png.write(to:folder.appendingPathComponent("\(filename)-\(Int(size.width)).png"))
                }
                scrollTo((text.bounds.height-visible.height)*0.45)
                readingPosition = clip.documentVisibleRect.minY
                try require((clip.documentVisibleRect.minY > 1) == (filename == "PCReadMe.rtf"), "Unexpected scroll range")
            }
            guard let close = root.find("DIBBS_BoxExit") else { throw NSError(domain:"DocumentLayoutCheck",code:3) }
            activate(close)
            try require(startDocument == nil && scroll.superview == nil,"Leaving removes document overlay")
        }
        let originalLanguage = selectedSourceLanguage
        defer { selectSourceLanguage(originalLanguage) }
        show("TForm_Language")
        let ids = installedSourceIDs
        for size in [NSSize(width:640,height:500), NSSize(width:1024,height:768), NSSize(width:1536,height:1152)] {
            frame = NSRect(origin:.zero,size:size)
            for first in stride(from:0,to:ids.count,by:7) {
                scrollLanguages(by:first-languageScrollRow)
                let picture = NSImage(size:size)
                picture.lockFocusFlipped(true)
                displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
                picture.unlockFocus()
                for index in first..<min(first+7,ids.count) {
                    let row = index-languageScrollRow
                    let centre = NSPoint(x:490,y:407+30*row)
                    let location = convert(NSPoint(x:origin.x+centre.x*canvasScale,y:origin.y+centre.y*canvasScale),to:nil)
                    guard let event = NSEvent.mouseEvent(with:.leftMouseUp,location:location,modifierFlags:[],timestamp:0,
                            windowNumber:window?.windowNumber ?? 0,context:nil,eventNumber:1,clickCount:1,pressure:0),
                          let node = hit(event) else { throw NSError(domain:"LanguageHit",code:index) }
                    lastClickPoint = point(event)
                    activate(node)
                    try require(selectedSourceLanguage == ids[index] && root.find("DIBI_Cursor")?.number("Top") == Double(392+30*row),
                                "Language row \(index) at \(size) reached \(node.name)")
                }
            }
        }
        print("Checked \(ids.count) language rows at three sizes")
        print("Document layout checks passed: both original RTFs at five window sizes, stable wrapping, matching text/canvas scale and overlay removal.")
    }
}
