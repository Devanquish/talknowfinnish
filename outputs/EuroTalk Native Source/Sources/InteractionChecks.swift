import AppKit

extension CourseView {
    func runInteractionChecks() throws {
        func require(_ value:Bool,_ message:String) throws {
            if !value { throw NSError(domain:"InteractionCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        section = "Food"; show("TForm_FoodPractice")
        guard let record = root.find("DIBButton_Record"), let back = root.find("DIBButton_Quit") else {
            throw NSError(domain:"InteractionCheck",code:2)
        }
        try require(!canActivate(record),"Record is disabled before choosing a word")
        let accessibility = CourseButtonAccessibility(); accessibility.course = self; accessibility.node = record
        try require(!accessibility.accessibilityPerformPress(),"Accessibility cannot activate disabled button")
        selectFood(1,play:false)
        try require(canActivate(record),"Record is enabled after selecting a word")
        root.properties["Enabled"] = false
        try require(!canActivate(record),"Disabled ancestor blocks child actions")
        root.properties["Enabled"] = true
        back.properties["Visible"] = false
        activate(back)
        try require(screen == "TForm_FoodPractice","Hidden back button is inert")
        back.properties["Visible"] = true
        show("TForm_Menu")
        activate(back)
        try require(screen == "TForm_Menu" && !canActivate(back),"Previous screen button is inert")

        gameTesting = true; show("TForm_FoodEasy"); gameTesting = false
        var updates = 0
        var completed = false
        animateNative(0.05,update:{ _ in updates += 1 },done:{ completed = true })
        let beforeLeaving = updates
        show("TForm_Menu")
        RunLoop.current.run(until:Date().addingTimeInterval(0.15))
        try require(updates == beforeLeaving && !completed,"Leaving game cancels pending animation")
        print("Interaction checks passed: disabled/hidden/ancestor/stale buttons, Accessibility and game-animation cancellation.")
    }
}
