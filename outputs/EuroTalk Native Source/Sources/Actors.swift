import AppKit

// The supplied Finnish CD contains two male and two female performers.
// Its actor form has eight placeholders per side for larger editions.
extension CourseView {
    func chooseActor(voice: String, number: Int) {
        guard (1...2).contains(number) else { return }
        if let selected = actors["\(voice)\(number)"] { actors[voice] = selected }
        if voice == "m" {
            selectedMaleActor = number
            UserDefaults.standard.set(number,forKey:"SelectedMaleActor")
        } else {
            selectedFemaleActor = number
            UserDefaults.standard.set(number,forKey:"SelectedFemaleActor")
        }
    }

    func configureActorScreen() {
        guard let bytes = try? Data(contentsOf:resources.appendingPathComponent("actors.json")),
              let catalog = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:[String:[String:Any]]]] else { return }
        for (voice,first) in [("m",6),("f",14)] {
            for number in 1...8 {
                let side = voice == "m" ? "L" : "R"
                let thumb = root.find("DIBI_\(side)Thumb\(number)")
                thumb?.properties["Visible"] = number <= 2
                if number <= 2, let image = catalog[voice]?[String(number)]?["thumb"] {
                    replaceAsset(first+number-1,image)
                }
            }
        }
        let male = selectedMaleActor, female = selectedFemaleActor
        if let portrait = catalog["m"]?[String(male)]?["portrait"] { replaceAsset(22,portrait);replaceAsset(24,portrait) }
        if let portrait = catalog["f"]?[String(female)]?["portrait"] { replaceAsset(23,portrait);replaceAsset(25,portrait) }
        root.find("DIBI_LPic1")?.properties["Visible"] = male == 1
        root.find("DIBI_RPic1")?.properties["Visible"] = female == 1
        root.find("DIBI_LPic2")?.properties["Visible"] = male == 2
        root.find("DIBI_RPic2")?.properties["Visible"] = female == 2
        root.find("DIBI_LHiLite")?.properties["Left"] = male == 1 ? 66 : 176
        root.find("DIBI_RHiLite")?.properties["Left"] = female == 1 ? 537 : 647
        needsDisplay = true
    }
}
