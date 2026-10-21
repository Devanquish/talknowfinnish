import AppKit

// This single-disc edition contains Finnish as target 13. Keep the original
// language chooser artwork and its sole installed target in the native view.
extension CourseView {
    func renderInstalledLanguage() {
        let font = NSFont(name:"Arial-BoldMT",size:21) ?? NSFont.boldSystemFont(ofSize:21)
        "Finnish — Suomi".draw(in:NSRect(x:417,y:395,width:165,height:32),withAttributes:[.font:font,.foregroundColor:NSColor.black])
    }
}
