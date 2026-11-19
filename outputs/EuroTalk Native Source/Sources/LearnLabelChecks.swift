import AppKit

extension CourseView {
    func runLearnLabelChecks() throws {
        let previous = selectedSourceLanguage
        defer { selectedSourceLanguage = previous; sourceLanguageFiles.removeAll() }
        func select(_ id: Int) { selectedSourceLanguage = id; sourceLanguageFiles.removeAll() }
        select(13)
        let reference: [String:Any] = ["source":"sources/7source/general/default13.png","file":"learn-fallback-reference"]
        guard let expected = localizedSourceImage(reference,fallback:nil)?.tiffRepresentation else {
            throw NSError(domain:"LearnLabelCheck",code:1)
        }
        let label: [String:Any] = ["source":"sources/7source/general/learn13.png","file":"learn-fallback-check"]
        for id in [77,106] {
            select(id)
            guard localizedSourceImage(label,fallback:nil)?.tiffRepresentation == expected else {
                throw NSError(domain:"LearnLabelCheck",code:2,userInfo:[NSLocalizedDescriptionKey:"Source \(id) must use Finnish default13 pixels"])
            }
        }
        select(2)
        guard let english = localizedSourceImage(label,fallback:nil)?.tiffRepresentation,
              sourceLanguageFiles["general/learn13.png"] != nil, english == expected else {
            throw NSError(domain:"LearnLabelCheck",code:3,userInfo:[NSLocalizedDescriptionKey:"Existing English course label must remain localized"])
        }
        // The disc's default13 is byte-identical to the English label.
        // Source3 supplies a distinct existing translation and must keep it.
        select(3)
        guard let translated = localizedSourceImage(label,fallback:nil)?.tiffRepresentation, translated != expected else {
            throw NSError(domain:"LearnLabelCheck",code:4)
        }
        print("Learn label checks passed: sources 77/106 use original Finnish default13 pixels; existing English and source3 labels are preserved.")
    }
}
