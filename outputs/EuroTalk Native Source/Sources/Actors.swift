import AppKit

// The supplied Finnish CD contains two male and two female performers.
// Its actor form has eight placeholders per side for larger editions.
extension CourseView {
    func chooseActor(voice: String, number: Int) {
        guard (1...2).contains(number) else { return }
        if let selected = actors["\(voice)\(number)"] { actors[voice] = selected }
        if voice == "m" {
            selectedMaleActor = number
            coursePreferences.set(number,forKey:"SelectedMaleActor")
        } else {
            selectedFemaleActor = number
            coursePreferences.set(number,forKey:"SelectedFemaleActor")
        }
    }

    func configureActorScreen() {
        guard let bytes = try? Data(contentsOf:resources.appendingPathComponent("actors.json")),
              let catalog = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:[String:[String:Any]]]] else { return }
        // FormCreate 00508fc6 loads the grid matching the installed pair count.
        let grid = "data/interface/chooseact/2thumbs.png"
        replaceAsset(3, ["source":grid, "file":"chooseact-2thumbs.png", "width":896, "height":226])
        for (voice,first) in [("m",6),("f",14)] {
            for number in 1...8 {
                let side = voice == "m" ? "L" : "R"
                let thumb = root.find("DIBI_\(side)Thumb\(number)")
                thumb?.properties["Visible"] = number <= 2
                if number <= 2, let image = catalog[voice]?[String(number)]?["thumb"] {
                    // 0050932e, 00508e50: single row for two performers per side.
                    thumb?.properties["Left"] = (side == "L" ? 181 : 652) + (number-1)*109
                    thumb?.properties["Top"] = 475
                    replaceAsset(first+number-1,image)
                    if let portrait = catalog[voice]?[String(number)]?["portrait"] {
                        replaceAsset((voice == "m" ? 22 : 23) + (number-1)*2, portrait)
                    }
                }
            }
        }
        for side in ["L","R"] {
            let selected = side == "L" ? selectedMaleActor : selectedFemaleActor
            for number in 1...2 {
                guard let picture = root.find("DIBI_\(side)Pic\(number)"),
                      let target = root.find("PB_\(side)Target") else { continue }
                picture.properties["Visible"] = selected == number
                setPortraitFrame(picture, from:target, to:target, progress:1)
            }
            highlightPortrait(side, selected)
        }
        needsDisplay = true
    }

    private func highlightPortrait(_ side:String, _ number:Int) {
        guard let thumb = root.find("DIBI_\(side)Thumb\(number)"),
              let highlight = root.find("DIBI_\(side)HiLite") else { return }
        highlight.properties["Left"] = thumb.number("Left") - 6
        highlight.properties["Top"] = thumb.number("Top") - 7
    }

    private func setPortraitFrame(_ picture:Element, from:Element, to:Element, progress:Double) {
        for key in ["Left","Top","Width","Height"] {
            picture.properties[key] = (from.number(key)*(1-progress) + to.number(key)*progress).rounded()
        }
    }

    // 00509b54 / 00509cf4 exchange two layers. 00508df4 runs both for 200 ms.
    func switchPortrait(side:String, number:Int) {
        let previous = side == "L" ? selectedMaleActor : selectedFemaleActor
        guard previous != number, (1...2).contains(number),
              let target = root.find("PB_\(side)Target"),
              let oldThumb = root.find("DIBI_\(side)Thumb\(previous)"),
              let newThumb = root.find("DIBI_\(side)Thumb\(number)"),
              let outgoing = root.find("DIBI_\(side)Pic\(previous)"),
              let incoming = root.find("DIBI_\(side)Pic\(number)") else { return }
        chooseActor(voice:side == "L" ? "m" : "f", number:number)
        highlightPortrait(side, number)
        bringToFront(incoming)
        incoming.properties["Visible"] = true
        outgoing.properties["Visible"] = true
        let start = ProcessInfo.processInfo.systemUptime
        target.properties["PortraitStart"] = start
        func tick() {
            guard screen == "TForm_Actor", root.find(target.name) === target,
                  target.number("PortraitStart") == start else { return }
            let t = min(1,(ProcessInfo.processInfo.systemUptime-start)/0.2)
            setPortraitFrame(outgoing, from:target, to:oldThumb, progress:t)
            setPortraitFrame(incoming, from:newThumb, to:target, progress:t)
            needsDisplay = true
            if t < 1 { DispatchQueue.main.asyncAfter(deadline:.now()+0.01) { tick() } }
            else { outgoing.properties["Visible"] = false }
        }
        tick()
    }
}
