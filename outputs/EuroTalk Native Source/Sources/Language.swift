import AppKit

extension CourseView {
    var installedSourceIDs: [Int] {
        let path = resources.appendingPathComponent("Original Disc Data/data/sources/sources.TXT")
        guard let data = try? String(contentsOf:path,encoding:.utf8) else { return [7] }
        return data.split(whereSeparator: { $0.isWhitespace }).compactMap { Int($0) }
    }
    func configureLanguageList() {
        let selected = installedSourceIDs.firstIndex(of:7) ?? 0
        root.find("DIBI_Cursor")?.properties["Visible"] = selected >= languageScrollRow && selected < languageScrollRow + 7
        root.find("DIBI_Cursor")?.properties["Top"] = 392 + (selected-languageScrollRow)*30
        needsDisplay = true
    }
    func renderInstalledLanguage() {
        // Original flags bitmap includes the language names.
    }
    func selectLanguageRow() {
        let row = languageScrollRow + Int((lastClickPoint.y - 392) / 30)
        guard installedSourceIDs.indices.contains(row) else { return }
        if installedSourceIDs[row] != 7 {
            notice("Переключение языка подсказок ещё не перенесено. Сейчас используется русский.")
        }
    }
}
