import AppKit

extension CourseView {
    // TForm_Start moves these components from their off-screen design positions
    // into the built-in Information box; its artwork already contains the text.
    func showStartInformation() {
        guard screen == "TForm_Start" || screen == "TForm_StartNew" else { return }
        for name in ["DIBBS_Start", "DIBBS_Records", "DIBBS_Licence", "DIBBS_Information", "DIBBS_ReadMe", "DIBBS_ChangeLang", "DIBBS_iPodUpper", "DIBBS_iPodLower", "DIBBS_iPodMulti"] {
            root.find(name)?.properties["Visible"] = false
        }
        root.find("DIBI_Box")?.properties["Visible"] = true
        root.find("DIBI_Box")?.properties["Left"] = 0
        root.find("DIBI_InfoBox")?.properties["Visible"] = true
        root.find("DIBI_InfoBox")?.properties["Left"] = 688
        root.find("DIBBS_BoxExit")?.properties["Visible"] = true
        root.find("DIBBS_BoxExit")?.properties["Left"] = 976
        needsDisplay = true
    }

    func showOriginalDocument(_ filename: String, title: String) {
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
