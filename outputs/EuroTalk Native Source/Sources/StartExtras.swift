import AppKit

extension CourseView {
    // TForm_Start moves these components from their off-screen design positions
    // into the built-in Information box; its artwork already contains the text.
    func showStartInformation() {
        guard screen == "TForm_Start" || screen == "TForm_StartNew" else { return }
        removeStartDocument()
        for name in ["DIBBS_Quit", "DIBBS_Help", "DIBBS_Start", "DIBBS_Records", "DIBBS_Licence", "DIBBS_Information", "DIBBS_ReadMe", "DIBBS_ChangeLang", "DIBI_iPodUpper", "DIBI_iPodLower", "DIBI_iPodMulti", "DIBBS_iPodUpper", "DIBBS_iPodLower", "DIBBS_iPodMulti"] {
            root.find(name)?.properties["Visible"] = false
        }
        root.find("DIBI_Box")?.properties["Visible"] = true
        root.find("DIBI_Box")?.properties["Left"] = 0
        root.find("DIBI_InfoBox")?.properties["Visible"] = true
        // FormCreate 0050ab78: InfoBox x=0x159; RichEdit1/2 x=0x156.
        root.find("DIBI_InfoBox")?.properties["Left"] = 345
        root.find("DIBBS_BoxExit")?.properties["Visible"] = true
        // StartNew overrides the inherited exit position in 005422a8.
        root.find("DIBBS_BoxExit")?.properties["Left"] = screen == "TForm_StartNew" ? 494 : 489
        root.find("DIBBS_BoxExit")?.properties["Top"] = screen == "TForm_StartNew" ? 481 : 484
        needsDisplay = true
    }

    func showStartDocument(_ filename:String) {
        guard screen == "TForm_Start" || screen == "TForm_StartNew",
              let data=try? Data(contentsOf:resources.appendingPathComponent("docs/"+filename)) else {
            notice("Исходный документ не найден."); return
        }
        showStartInformation()
        root.find("DIBI_InfoBox")?.properties["Visible"] = false
        let text = NSTextView(frame:.zero)
        text.isEditable = false; text.isSelectable = true
        text.drawsBackground = true; text.backgroundColor = .white
        text.textContainerInset = NSSize(width:10,height:10)
        if let rich = try? NSAttributedString(data:data,options:[.documentType:NSAttributedString.DocumentType.rtf],documentAttributes:nil) {
            text.textStorage?.setAttributedString(rich)
        } else { text.string = String(data:data,encoding:.utf8) ?? "" }
        let scroll = NSScrollView(frame:.zero)
        // TalkNow's TRichEdit reserves a 17-unit gutter only for PCReadMe.
        scroll.hasVerticalScroller = filename == "PCReadMe.rtf"
        scroll.borderType = .noBorder; scroll.documentView = text
        startDocument = scroll; addSubview(scroll); layoutStartDocument(); needsDisplay = true
    }

    func layoutStartDocument() {
        guard let scroll=startDocument else { return }
        let scale=canvasScale
        let clip = scroll.contentView
        let readingY = max(0,clip.documentVisibleRect.minY)
        // Original RichEdit bounds: runtime Left=342; DFM Top/Width/Height.
        scroll.frame=NSRect(x:origin.x+342*scale,y:origin.y+212*scale,width:341*scale,height:265*scale)
        // Keep RTF layout in original canvas units. Scaling only the frame
        // changes wrapping and leaves fonts smaller than the surrounding UI.
        scroll.setBoundsSize(NSSize(width:341,height:265))
        scroll.tile()
        if let text = scroll.documentView as? NSTextView {
            text.isVerticallyResizable = true
            text.isHorizontallyResizable = false
            // AppKit pixel-aligns the clip view at fractional scales. Keep
            // that rounding out of text layout so lines do not jump on resize.
            text.autoresizingMask = []
            let textWidth: CGFloat = scroll.hasVerticalScroller ? 324 : 341
            text.setFrameSize(NSSize(width:textWidth,height:max(text.frame.height,265)))
            text.textContainer?.widthTracksTextView = false
            text.textContainer?.containerSize = NSSize(width:textWidth-2*text.textContainerInset.width,height:CGFloat.greatestFiniteMagnitude)
            // AppKit can leave the clip origin negative after a scale change,
            // particularly for the short licence. Restore the document anchor.
            let y = min(readingY, max(0,text.bounds.height-clip.bounds.height))
            clip.scroll(to:NSPoint(x:0,y:y))
            scroll.reflectScrolledClipView(clip)
        }
    }

    func removeStartDocument() { startDocument?.removeFromSuperview(); startDocument=nil }

    func showOriginalDocument(_ filename: String, title: String) {
        if screen == "TForm_Start" || screen == "TForm_StartNew" { showStartDocument(filename); return }
        guard helpPanel == nil, let window = window,
              let data = try? Data(contentsOf:resources.appendingPathComponent("docs/"+filename)) else {
            notice("Исходный документ не найден."); return
        }
        let richText = try? NSAttributedString(data:data,options:[.documentType:NSAttributedString.DocumentType.rtf],documentAttributes:nil)
        let container = NSView(frame:NSRect(x:0,y:0,width:650,height:500))
        let scroller = NSScrollView(frame:NSRect(x:15,y:55,width:620,height:430))
        scroller.hasVerticalScroller = true
        let text = NSTextView(frame:scroller.bounds)
        text.isEditable = false
        text.isSelectable = true
        text.textContainerInset = NSSize(width:12,height:12)
        if let richText = richText { text.textStorage?.setAttributedString(richText) }
        else { text.string = String(data:data,encoding:.utf8) ?? "" }
        scroller.documentView = text
        container.addSubview(scroller)
        let close = NSButton(frame:NSRect(x:545,y:12,width:90,height:32))
        close.title = "Закрыть"
        close.target = self
        close.action = #selector(closeOriginalHelp)
        container.addSubview(close)
        let panel = NSPanel(contentRect:container.bounds,styleMask:[.titled],backing:.buffered,defer:false)
        panel.isReleasedWhenClosed = false
        panel.title = title
        panel.contentView = container
        helpPanel = panel
        window.beginSheet(panel)
    }
}
