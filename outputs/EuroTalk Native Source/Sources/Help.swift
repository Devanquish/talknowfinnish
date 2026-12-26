import AppKit

final class OriginalHelpView: NSView {
    override var isFlipped: Bool { true }
    let background: NSImage
    let content: NSImage
    init(background: NSImage, content: NSImage) {
        self.background = background; self.content = content
        super.init(frame: NSRect(x: 0, y: 0, width: 455, height: 381))
    }
    required init?(coder: NSCoder) { fatalError("Not used") }
    // THelpDlg.DIBI_Help has AutoSize=true and Stretch=false. Six source
    // pages differ from the design size. PNG resolution metadata is irrelevant.
    static func contentFrame(_ image:NSImage) -> NSRect {
        guard let rep = image.representations.first else {
            return NSRect(origin:NSPoint(x:61,y:71),size:image.size)
        }
        return NSRect(x:61,y:71,width:rep.pixelsWide,height:rep.pixelsHigh)
    }
    override func draw(_ dirtyRect: NSRect) {
        background.draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
        content.draw(in: Self.contentFrame(content), from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
    }
}

extension CourseView {
    func helpAsset(page: Int? = nil) -> [String:Any]? {
        // Original help IDs: Menu=4, Submenu=3, FoodPractice=11,
        // FoodEasy=21; FoodHard initializer 005030bc receives 22 at 005460c2.
        let ids = ["TForm_Start":1,"TForm_StartNew":1,"TForm_Language":36,"TForm_Menu": 4,
                   // Every course submenu uses the original shared help page
                   // rendered by TForm_SubMenu, not only Food.
                   "TForm_WordsMenu":3,"TForm_PhrasesMenu":3,"TForm_ColoursMenu":3,"TForm_FoodMenu":3,
                   "TForm_CountriesMenu":3,"TForm_NumbersMenu":3,"TForm_TimeMenu":3,"TForm_BodyMenu":3,"TForm_ShoppingMenu":3,
                   "TForm_FoodPractice": 11,
                   "TForm_FoodEasy": 21, "TForm_FoodHard": 22,
                   "TForm_WordsEasy": section == "Phrases" ? 25 : 19,"TForm_WordsHard":section == "Phrases" ? 26 : 20,"TForm_ColoursEasy":23,"TForm_ColoursHard":24,
                   "TForm_CountriesEasy":33,"TForm_CountriesHard":34,
                   "TForm_NumbersEasy":28,"TForm_NumbersHard":29,
                   "TForm_TimeEasy":30,"TForm_TimeHard":30,
                   // All three picture-hard variants call 005030bc with help
                   // 22: Food 005460c2, Body 0054650d, Shopping 005468f8.
                   "TForm_BodyEasy":27,"TForm_BodyHard":22,
                   "TForm_ShoppingEasy":32,"TForm_ShoppingHard":22,
                   "TForm_QuizMenu":7,"TForm_QuizEasy":8,"TForm_QuizHard":9,
                   "TForm_NewUser":35,"TForm_ChooseName":2,"TForm_TypeName":typeNameFromRecords ? 38 : 37,"TForm_Records":39,
                   "TForm_Speak":6,"TForm_Actor":5,"TForm_Award":38,
                   "TForm_WordsPractice":10,"TForm_PhrasesPractice":13,"TForm_ColoursPractice":12,
                   "TForm_BodyPractice":14,"TForm_NumbersPractice":15,"TForm_TimePractice":16,
                   "TForm_ShoppingPractice":17,"TForm_CountriesPractice":18]
        guard let id = page ?? ids[screen],
              let data = try? Data(contentsOf: resources.appendingPathComponent("help.json")),
              let assets = try? JSONSerialization.jsonObject(with: data) as? [String: [String: Any]] else { return nil }
        return assets[String(id)]
    }
    func helpContent(page: Int? = nil) -> NSImage? {
        guard let asset = helpAsset(page:page), let file = asset["file"] as? String else { return nil }
        // 004e909c imports before showing the modal form. Import failure
        // raises an error; it never substitutes the bundled Russian page.
        return localizedSourceImage(asset, fallback:NSImage(contentsOf:resources.appendingPathComponent("assets/"+file)), allowMissingFallback:false)
    }
    func showHelp(page: Int? = nil) {
        // Every original Practice HelpClick calls 004e8dbc(...,0): stop
        // automatic advancement, but do not stop the current audio player.
        if screen.hasSuffix("Practice") { sequential = false }
        guard helpPanel == nil, let window = window else { return }
        guard let content = helpContent(page:page) else {
            let source = (helpAsset(page:page)?["source"] as? String ?? "help image")
                .replacingOccurrences(of:"sources/7source/",with:"sources/\(selectedSourceLanguage)source/")
            notice("Import of \(source) failed.")
            return
        }
        guard let imageLists = forms["THelpDlg"]?["imageLists"] as? [String: [[String: Any]]],
              let entries = imageLists["DIBVIL_Help"], entries.count >= 2,
              let bg = entries[0]["file"] as? String, let exit = entries[1]["file"] as? String,
              let background = NSImage(contentsOf: resources.appendingPathComponent("assets/" + bg)),
              let strip = NSImage(contentsOf: resources.appendingPathComponent("assets/" + exit)) else {
            notice("Оригинальная справка для этого раздела ещё не перенесена."); return
        }
        let view = OriginalHelpView(background: background, content: content)
        let button = OriginalStripButton(frame: NSRect(x: 205, y: 326, width: 48, height: 50), strip: strip)
        button.setAccessibilityLabel("Закрыть справку")
        button.target = self; button.action = #selector(closeOriginalHelp)
        button.keyEquivalent = "\u{1b}"
        view.addSubview(button)
        let panel = NSPanel(contentRect: view.bounds, styleMask: [.borderless], backing: .buffered, defer: false)
        panel.isReleasedWhenClosed = false; panel.title = "Справка EuroTalk"; panel.contentView = view
        // THelpDlg: bsNone, poScreenCenter, 455x381; virtual slot +0xec
        // resolves to the original modal loop 0047e2ec, not an attached sheet.
        if let screen = window.screen ?? NSScreen.main {
            panel.setFrameOrigin(NSPoint(x: screen.frame.midX - panel.frame.width / 2,
                                         y: screen.frame.midY - panel.frame.height / 2))
        } else { panel.center() }
        helpPanel = panel
        if diagnosticLaunch && CommandLine.arguments.contains("--help-routes-test") { return }
        panel.makeKeyAndOrderFront(nil)
        // Enter from a run-loop timer: nesting runModal inside a main-queue
        // block would prevent the game's queued animation callbacks running.
        let enterModal = Timer(timeInterval: 0, repeats: false) { [weak self, weak panel] _ in
            guard let self = self, let panel = panel, self.helpPanel === panel else { return }
            NSApp.runModal(for: panel)
        }
        RunLoop.main.add(enterModal, forMode: .common)
    }
    @objc func closeOriginalHelp() {
        guard let panel = helpPanel else { return }
        if NSApp.modalWindow === panel { NSApp.stopModal() }
        panel.sheetParent?.endSheet(panel); panel.orderOut(nil); helpPanel = nil
        let continuation = afterHelpClosed
        afterHelpClosed = nil
        continuation?()
    }
}
