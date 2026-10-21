import AppKit

extension CourseView {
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
