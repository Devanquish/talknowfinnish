import AppKit

extension CourseView {
    func runModalButtonChecks() throws {
        func require(_ condition: Bool, _ message: String) throws {
            if !condition { throw NSError(domain: "ModalButtonCheck", code: 1,
                userInfo: [NSLocalizedDescriptionKey: message]) }
        }
        gameTesting = true
        defer { gameGeneration += 1; gameTesting = false }
        show("TForm_Menu")
        let before = screen
        showHelp()
        guard let view = helpPanel?.contentView,
              let close = view.subviews.first as? OriginalStripButton else {
            throw NSError(domain: "ModalButtonCheck", code: 2)
        }
        let preview = NSImage(size: NSSize(width: 192, height: 50))
        preview.lockFocusFlipped(true)
        for state in 0...3 {
            close.isEnabled = state != 1
            close.pointerInside = state == 3
            close.cell?.isHighlighted = state == 2
            try require(close.artworkFrame == state, "Original help button frame order")
            NSGraphicsContext.saveGraphicsState()
            let transform = NSAffineTransform(); transform.translateX(by: CGFloat(state*48), yBy: 0); transform.concat()
            close.draw(close.bounds)
            NSGraphicsContext.restoreGraphicsState()
        }
        preview.unlockFocus()
        if let tiff = preview.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
           let png = rep.representation(using: .png, properties: [:]) {
            try png.write(to: URL(fileURLWithPath: "/tmp/eurotalk-modal-button-states.png"))
        }
        close.pointerInside = false; close.cell?.isHighlighted = false
        close.performClick(nil)
        try require(helpPanel == nil && screen == before, "Native help button closes only the help sheet")

        let placeholder = NSImage(size: NSSize(width: 208, height: 53))
        var outcomes: [Bool] = []
        let cancelled = OriginalDeleteDialogView(background: placeholder, lid: placeholder, tick: placeholder, cross: placeholder) { outcomes.append($0) }
        let cancel = cancelled.subviews[1] as! OriginalStripButton
        try require(cancel.keyEquivalent == "\u{1b}", "Cancel keeps Escape")
        cancel.performClick(nil)
        try require(outcomes == [false] && !cancelled.lidOpen, "Cancel must not start deletion animation")
        let confirmed = OriginalDeleteDialogView(background: placeholder, lid: placeholder, tick: placeholder, cross: placeholder) { outcomes.append($0) }
        let confirm = confirmed.subviews[0] as! OriginalStripButton
        try require(confirm.accessibilityLabel() == "Удалить ученика", "Delete button has a native accessible name")
        confirm.performClick(nil)
        confirmed.cancelOperation(nil)
        try require(confirmed.lidOpen && !confirm.isEnabled && outcomes == [false], "Confirmation animates before completion and rejects duplicate actions")
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        try require(outcomes == [false, true], "Deletion confirmation completes once after the original lid delay")
        print("Modal button checks passed: four original frames, help dismissal, native button actions, Escape, accessibility and single deletion completion.")
    }
}
