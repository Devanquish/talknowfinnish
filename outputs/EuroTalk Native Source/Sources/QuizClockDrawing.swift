import AppKit

extension CourseView {
    static let quizCoverAngles: [Double] = [0, 42, 73, 99, 127, 162, 203, 238, 265, 290, 320, 359]

    var displayedQuizCoverAngle: Double {
        if quizPreviewCounting {
            return quizCoverAngle * quizPreviewClock.remaining() / Double(max(1, quizSpreadSize))
        }
        if quizClockHasStarted { return min(359, quizAnswerClock.remaining() * 31) }
        return quizCoverAngle
    }

    // FUN_00504fbc copies Cover into PartCover, then opens an elliptical
    // sector from the top towards the left with the white transparency key.
    // This exposes the scene below, NOT the design-time PartCover bitmap.
    func drawQuizClock(frame: NSRect) {
        guard let art = lists["DIBVIL_General"], art.indices.contains(21),
              let entry = art[21] as? [String: Any], let file = entry["file"] as? String else { return }
        let closed: NSImage?
        if let cached = images[file] { closed = cached }
        else {
            closed = NSImage(contentsOf: resources.appendingPathComponent("assets/" + file))
            images[file] = closed
        }
        // Cover is an opaque source bitmap, whereas the destination PartCover
        // uses white transparency. Keep its outside corners off the scene.
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(ovalIn: frame).addClip()
        let angle = max(0, min(359, displayedQuizCoverAngle))
        if angle > 0 {
            let wedge = NSBezierPath()
            wedge.move(to: .zero)
            wedge.appendArc(withCenter: .zero, radius: 1, startAngle: -90,
                            endAngle: CGFloat(-90 - angle), clockwise: true)
            wedge.close()
            var transform = AffineTransform(translationByX: frame.midX, byY: frame.midY)
            transform.scale(x: frame.width / 2, y: frame.height / 2)
            wedge.transform(using: transform)
            let covered = NSBezierPath(rect: frame)
            covered.append(wedge)
            covered.windingRule = .evenOdd
            covered.addClip()
        }
        closed?.draw(in: frame, from: .zero, operation: .sourceOver, fraction: 1,
                     respectFlipped: true, hints: [.interpolation: NSImageInterpolation.high])
        NSGraphicsContext.restoreGraphicsState()
    }
}
