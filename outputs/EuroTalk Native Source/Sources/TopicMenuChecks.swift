import AppKit

extension CourseView {
    func checkTopicMenus() throws {
        guard diagnosticLaunch, playbackVolume == 0 else { throw NSError(domain:"TopicMenu",code:1) }
        gameTesting = true
        defer { gameTesting = false; gameGeneration += 1 }
        let controls = [("Practice",441,272),("Speak",590,281),("Easy",440,383),
                        ("Hard",589,383),("Print",517,490),("Quit",980,728),("Help",43,728)]
        for topic in sections.dropLast() {
            section = topic
            let menu = "TForm_"+topic+"Menu"
            for (action,x,y) in controls {
                show(menu)
                let name = (action == "Quit" || action == "Help" ? "DIBButton_" : "DIBBS_")+action
                if action == "Practice", let dir = ProcessInfo.processInfo.environment["EUROTALK_MENU_CAPTURES"] {
                    try exportSnapshot(to:URL(fileURLWithPath:dir).appendingPathComponent(topic+"Menu.png").path)
                }
                let canvas = NSImage(size:bounds.size)
                canvas.lockFocusFlipped(true)
                displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
                canvas.unlockFocus()
                let location = convert(NSPoint(x:origin.x+CGFloat(x)*canvasScale,y:origin.y+CGFloat(y)*canvasScale),to:nil)
                func event(_ type:NSEvent.EventType) throws -> NSEvent {
                    guard let e = NSEvent.mouseEvent(with:type,location:location,modifierFlags:[],timestamp:0,
                        windowNumber:window?.windowNumber ?? 0,context:nil,eventNumber:1,clickCount:1,pressure:1),
                        let target = hit(e), target.name == name, target.string("OnClick") == name+"Click"
                    else { throw NSError(domain:menu+" missed "+name,code:x) }
                    return e
                }
                let down = try event(.leftMouseDown)
                if action == "Print" {
                    guard safePrintCatalog()[topic] != nil else { throw NSError(domain:topic+" print",code:2) }
                    continue
                }
                mouseDown(with:down)
                mouseUp(with:try event(.leftMouseUp))
                let expected: String
                switch action {
                case "Help":
                    guard helpPanel != nil else { throw NSError(domain:topic+" help",code:3) }
                    closeOriginalHelp()
                    expected = menu
                case "Quit": expected = "TForm_Menu"
                case "Speak": expected = "TForm_Speak"
                case "Practice": expected = "TForm_"+topic+"Practice"
                default: expected = "TForm_"+(topic == "Phrases" ? "Words" : topic)+action
                }
                guard screen == expected && (action == "Quit" || section == topic)
                else { throw NSError(domain:menu+" "+action+" opened "+screen,code:4) }
                gameGeneration += 1
            }
            print(topic,"menu passed")
        }
    }
}
