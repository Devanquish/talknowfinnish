import AppKit

// Original TDIBButtonStrip artwork with AppKit's normal press/release,
// keyboard activation and accessibility semantics for modal dialogs.
final class OriginalStripButton: NSButton {
    private var frames: [NSImage] = []
    var pointerInside = false { didSet { needsDisplay = true } }
    var artworkFrame: Int {
        OriginalButtonStrip.frame(enabled: isEnabled, pressed: cell?.isHighlighted == true, hovered: pointerInside)
    }

    init(frame: NSRect, strip: NSImage) {
        super.init(frame: frame)
        isBordered = false; title = ""; setButtonType(.momentaryChange)
        if let cg = strip.cgImage(forProposedRect: nil, context: nil, hints: nil), cg.width >= 4 {
            let width = cg.width/4
            frames = (0..<4).compactMap { index in
                cg.cropping(to: CGRect(x: index*width, y: 0, width: width, height: cg.height)).map {
                    NSImage(cgImage: $0, size: NSSize(width: width, height: cg.height))
                }
            }
        }
    }
    required init?(coder: NSCoder) { fatalError("Not used") }
    override func draw(_ dirtyRect: NSRect) {
        guard frames.indices.contains(artworkFrame) else { return }
        frames[artworkFrame].draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1,
                                 respectFlipped: true, hints: [.interpolation: NSImageInterpolation.high])
    }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach { removeTrackingArea($0) }
        addTrackingArea(NSTrackingArea(rect: bounds,
            options: [.mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect], owner: self, userInfo: nil))
    }
    override func mouseEntered(with event: NSEvent) { pointerInside = true }
    override func mouseExited(with event: NSEvent) { pointerInside = false }
}
