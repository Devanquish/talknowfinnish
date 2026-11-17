import AppKit

extension CourseView {
    func configureStartExportControls(_ start: Element) {
        // FUN_0054224c: Upper is visible when the language list is hidden;
        // Lower is visible when it is shown. The multi-disc variant is separate.
        let languageListVisible = start.find("ListBox_Lang")?.visible == true
        for name in ["DIBI_iPodUpper", "DIBBS_iPodUpper"] {
            start.find(name)?.properties["Visible"] = !languageListVisible
        }
        for name in ["DIBI_iPodLower", "DIBBS_iPodLower"] {
            start.find(name)?.properties["Visible"] = languageListVisible
        }
    }

    func captureAudioExportBackdrop() {
        if screen == "TForm_StartNew" {
            audioExportBackdrop = root
            audioExportBackdropLists = lists
        } else if let raw = forms["TForm_StartNew"] {
            let start = Element(raw)
            configureStartExportControls(start)
            audioExportBackdrop = start
            audioExportBackdropLists = raw["imageLists"] as? [String: [Any]] ?? [:]
        }
    }

    func renderAudioExportBackdrop() {
        guard let backdrop = audioExportBackdrop else { return }
        let popup = root, popupLists = lists
        root = backdrop; lists = audioExportBackdropLists
        render(backdrop, offset: .zero, isRoot: true)
        root = popup; lists = popupLists
        // FormCreate stretches BlackMask to the full client area; its DFM
        // opacity is 153/255. Only the popup contributes live hit targets.
        NSColor.black.withAlphaComponent(153.0/255.0).setFill()
        NSRect(x: 0, y: 0, width: 1024, height: 768).fill()
        hitRegions.removeAll()
    }

    func runExportLayoutChecks(to folder: URL) throws {
        func require(_ condition: Bool, _ message: String) throws {
            if !condition { throw NSError(domain: "ExportLayoutCheck", code: 1,
                userInfo: [NSLocalizedDescriptionKey: message]) }
        }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        show("TForm_StartNew")
        guard let launch = root.find("DIBBS_iPodUpper") else { throw NSError(domain: "ExportLayoutCheck", code: 2) }
        try require(canActivate(launch), "Export must be reachable from the normal start screen")
        try exportSnapshot(to: folder.appendingPathComponent("start-export.png").path)
        activate(launch)
        try require(screen == "TForm_iPod" && audioExportBackdrop != nil, "Export keeps its start-screen backdrop")
        try exportSnapshot(to: folder.appendingPathComponent("export-popup.png").path)
        try require(!canActivate(launch), "Background controls must be inactive under export")
        try require(hitRegions.count == 3, "Only cancel and the two format controls are interactive")
        guard let cancel = root.find("DIBBS_Cancel"),
              let region = hitRegions.first(where: { $0.0 === cancel }) else {
            throw NSError(domain: "ExportLayoutCheck", code: 3)
        }
        try require(region.1.minX == 282 && region.1.minY == 526, "Popup hit targets use original parent-relative position")
        activate(cancel)
        try require(screen == "TForm_StartNew" && audioExportBackdrop == nil,
                    "Cancel returns to Start and releases popup state")
        print("Export layout checks passed: reachable start button, original popup position, dimmed background, three hit targets and return route.")
    }
}
