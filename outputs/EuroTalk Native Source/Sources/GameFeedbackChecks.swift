import AppKit

extension CourseView {
    func runGameFeedbackChecks() throws {
        func require(_ ok: Bool,_ message: String) throws {
            if !ok { throw NSError(domain:"GameFeedbackCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        defer { stopCourseAudio(); gameGeneration += 1; gameTesting = false }
        let routes = [("Words","Easy"),("Words","Hard"),("Phrases","Easy"),("Phrases","Hard"),("Body","Easy"),("Shopping","Easy"),("Colours","Easy"),("Countries","Easy"),("Time","Easy"),("Time","Hard"),("Countries","Hard")]
        func endRecording() throws {
            guard let player = audio else { throw NSError(domain:"GameFeedbackCheck",code:2) }
            player.stop(); audioPlayerDidFinishPlaying(player,successfully:true)
            let deadline = Date().addingTimeInterval(8)
            while audio === player && audioCompletion != nil && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            try require(audio !== player || audioCompletion == nil,"Movie/audio completion advances state")
        }
        for (topic,mode) in routes where topic != "Time" && !(topic == "Countries" && mode == "Hard") {
            gameTesting = false; section = topic; show("TForm_\(topic)Menu")
            let deadline = Date().addingTimeInterval(2)
            while menuWipe != nil && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            try require(menuWipe == nil,"Return transition still active")
            activate(root.find("DIBBS_\(mode)")!)
            try require(gameAsked.isEmpty && gameBusy,"\(topic) \(mode) starts with PauseAtStart")
            RunLoop.current.run(until:Date().addingTimeInterval(0.2))
            try require(gameAsked.isEmpty,"\(topic) \(mode) does not set a question during first 200ms")
            RunLoop.current.run(until:Date().addingTimeInterval(0.4))
            try require(!gameAsked.isEmpty,"\(topic) \(mode) begins after 500ms")
        }
        for topic in ["Words","Phrases"] {
            gameTesting = false; section = topic; show("TForm_\(topic)Menu")
            let deadline = Date().addingTimeInterval(2)
            while menuWipe != nil && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            try require(menuWipe == nil,"Return transition still active")
            activate(root.find("DIBBS_Hard")!)
            func shown() -> Int { (1...10).filter { root.find("DIBImage\($0)")?.visible == true }.count }
            RunLoop.current.run(until:Date().addingTimeInterval(0.85))
            try require((1...9).contains(shown()) && gameBusy && root.find("DIBI_Target")?.visible == false,"Partial picture reveal before prompt")
            let until = Date().addingTimeInterval(4)
            while gameBusy && Date() < until { RunLoop.current.run(until:Date().addingTimeInterval(0.02)) }
            try require(shown() == 10 && !gameBusy && root.find("DIBI_Target")?.visible == true,"All pictures precede prompt")
        }
        for topic in ["Words","Phrases"] {
            gameTesting = true; section = topic; show("TForm_\(topic)Menu")
            activate(root.find("DIBBS_Easy")!)
            let male = root.find("EtCM_MaleSpeaker")!, female = root.find("EtCM_FemaleSpeaker")!
            try require(male.visible && !female.visible,"Easy question speaker")
            answerWordsEasy(gameChoices.firstIndex(of:gameAnswer)!)
            try require(gameQuestion == 1 && male.visible && !female.visible,"Easy second question speaker")
            gameGeneration += 1; gameTesting = false; gameBusy = true
            for i in 5...8 { root.find("DIBI_Word\(i)")?.properties["Visible"] = false }
            male.properties["Visible"] = false; female.properties["Visible"] = true
            root.find("DIBI_Cover")?.properties["Visible"] = false
            coverWordsEasy()
            try require(!male.visible && !female.visible && gameBlendImage != nil && (5...8).allSatisfy { root.find("DIBI_Word\($0)")?.visible == true },"Easy cover and answers blend together")
            let blendStart = Date()
            while gameBlendImage != nil && Date().timeIntervalSince(blendStart) < 3 {
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            try require(Date().timeIntervalSince(blendStart) >= 0.45 && male.visible && !female.visible && !gameBusy && gameBlendImage == nil,"Easy male prompt follows blend \(topic) male=\(male.visible) female=\(female.visible) busy=\(gameBusy) elapsed=\(Date().timeIntervalSince(blendStart))")
        }
        for (topic,mode) in routes {
            func enter() {
                gameTesting = true; section = topic; show("TForm_\(topic)Menu")
                activate(root.find("DIBBS_\(mode)")!)
                gameGeneration += 1; gameBusy = false; gameScore = 3; gameTesting = false
            }
            func answer(_ correct: Bool) {
                let slot = gameChoices.firstIndex(where:{ ($0 == gameAnswer) == correct })!
                switch topic {
                case "Words","Phrases": if mode == "Hard" { answerWordsHard(slot) } else { answerWordsEasy(slot) }
                case "Body": answerBodyEasy(slot)
                case "Shopping": answerShoppingEasy(slot)
                case "Colours": answerColoursEasy(slot)
                case "Time": if mode == "Hard" { answerTimeHard(slot) } else { answerTimeEasy(slot) }
                default: if mode == "Hard" { answerCountriesHard(slot) } else { answerCountriesEasy(slot) }
                }
            }
            func verifyWordMarker(_ name:String) throws {
                guard topic == "Words" || topic == "Phrases" else { return }
                let slot = gameChoices.firstIndex(where:{ ($0 == gameAnswer) == (name == "DIBI_Tick") })!
                let choice = root.find(mode == "Easy" ? "DIBI_Word\(slot+5)" : "DIBImage\(slot+1)")!
                let mark = root.find(name)!
                guard let siblings = root.find("DIBImageContainer1")?.children,
                      let answerIndex = siblings.firstIndex(where:{ $0 === choice }),
                      let markIndex = siblings.firstIndex(where:{ $0 === mark }), markIndex > answerIndex else {
                    throw NSError(domain:"FeedbackLayer."+topic+mode+name,code:1)
                }
                if let path = ProcessInfo.processInfo.environment["EUROTALK_FEEDBACK_CAPTURES"] {
                    try exportSnapshot(to:URL(fileURLWithPath:path).appendingPathComponent(topic+mode+"-"+name+".png").path)
                }
                try require(mark.number("Left") == choice.number("Left") + (mode == "Easy" ? 120 : 58)
                            && mark.number("Top") == choice.number("Top") + (mode == "Easy" ? -22 : 34),
                            "Original marker coordinates \(topic) \(mode) \(name)")
            }
            enter()
            let questionState = lessonRandom.state
            let expectedNo = LessonRandom(seed:effectRandom.state).draw(in:1..<5)
            answer(false)
            try verifyWordMarker("DIBI_Cross")
            try require(gameScore == 3 && root.find("DIBI_Cross")?.visible == true,"Wrong phase: \(topic) \(mode)")
            try endRecording()
            try require(gameScore == 1 && root.find("DIBI_Cross")?.visible == false && audio?.url?.lastPathComponent.contains("no") == true,"No-entry boundary: \(topic) \(mode)")
            try require(lessonRandom.state == questionState &&
                        audio?.url?.lastPathComponent.contains("no\(expectedNo).") == true,
                        "Wrong response used unexpected stream for \(topic) \(mode)")
            let previousStream = lessonRandom
            enter()
            try require(lessonRandom !== previousStream, "Game must restart its question generator")
            let nextState = lessonRandom.state
            let expectedYes = LessonRandom(seed:effectRandom.state).draw(in:1..<5)
            answer(true)
            try require(lessonRandom.state == nextState &&
                        audio?.url?.lastPathComponent.contains("yes\(expectedYes).") == true,
                        "Correct response used unexpected stream for \(topic) \(mode)")
            try verifyWordMarker("DIBI_Tick"); try endRecording()
            try require(root.find("DIBI_Tick")?.visible == true && gameScore == 3,"Right ExtraTime begins with tick and no points")
            RunLoop.current.run(until:Date().addingTimeInterval(0.2))
            try require(root.find("DIBI_Tick")?.visible == true,"Right tick survives first 200ms")
            RunLoop.current.run(until:Date().addingTimeInterval(0.4))
            try require(root.find("DIBI_Tick")?.visible == false,"Right tick ends after 500ms")
        }
        for topic in ["Food", "Body", "Shopping"] {
            func enterHard() {
                gameTesting = true; section = topic; show("TForm_\(topic)Menu")
                activate(root.find("DIBBS_Hard")!)
                gameGeneration += 1; gameBusy = false; gameScore = 3; gameTesting = false
            }
            enterHard()
            answerHardGame(gameChoices.firstIndex(where: { $0 != gameAnswer })!)
            try require(gameScore == 3 && root.find("DIBI_Cross")?.visible != true,"\(topic) Hard Wrong does not show cross")
            try endRecording()
            try require(gameScore == 1 && audio?.url?.lastPathComponent.hasPrefix("fno") == true,"\(topic) Hard NoEntry penalty")
            enterHard()
            answerHardGame(gameChoices.firstIndex(of:gameAnswer)!)
            try require(root.find("DIBI_Tick")?.visible != true,"\(topic) Hard Right does not show tick")
            try endRecording()
            RunLoop.current.run(until:Date().addingTimeInterval(0.2))
            try require(gameScore == 3,"\(topic) Hard points wait for Right ExtraTime")
            RunLoop.current.run(until:Date().addingTimeInterval(0.4))
            try require(gameScore > 3,"\(topic) Hard points follow Right ExtraTime")
        }
        gameTesting = true; section = "Numbers"; show("TForm_NumbersMenu")
        activate(root.find("DIBBS_Easy")!)
        gameGeneration += 1; gameBusy = false; gameScore = 3; gameTesting = false
        answerNumbersEasy(gameChoices.firstIndex(where: { $0 != gameAnswer })!)
        try require(root.find("DIBI_Cross")?.visible == true && gameScore == 3,"Numbers Wrong shows cross without deduction")
        try endRecording()
        try require(root.find("DIBI_Cross")?.visible == false && gameScore == 3 && audio?.url?.lastPathComponent.contains("no") == true,"Numbers No retains score but hides cross")
        try endRecording()
        RunLoop.current.run(until:Date().addingTimeInterval(0.2))
        try require(gameScore == 3,"Numbers deduction waits for No ExtraTime")
        RunLoop.current.run(until:Date().addingTimeInterval(0.4))
        try require(gameScore < 3,"Numbers deduction begins after No ExtraTime")
        gameTesting = true; show("TForm_NumbersMenu"); activate(root.find("DIBBS_Easy")!)
        gameGeneration += 1; gameBusy = false; gameScore = 3; gameTesting = false
        answerNumbersEasy(gameChoices.firstIndex(of:gameAnswer)!)
        try require(numberChips[3..<8].allSatisfy { $0.visible } && gameScore == 3,"Numbers chips are staged during praise")
        try endRecording()
        RunLoop.current.run(until:Date().addingTimeInterval(0.2))
        try require(root.find("DIBI_Tick")?.visible == true && gameScore == 3,"Numbers Right ExtraTime preserves tick and score")
        RunLoop.current.run(until:Date().addingTimeInterval(0.4))
        try require(root.find("DIBI_Tick")?.visible == false,"Numbers tick hides at RightExit")
        stopCourseAudio(); gameGeneration += 1; gameScore = 3
        let awardChip = numberChips[3], heap = root.find("DIBI_Heap1")!
        awardChip.properties["Left"] = -1000; awardChip.properties["Top"] = -1000
        awardNumberChips(1) {}
        let centreX = heap.number("Left") + Double(Int(heap.number("Width"))/2-Int(awardChip.number("Width"))/2)
        let centreY = heap.number("Top") + Double(Int(heap.number("Height"))/2-Int(awardChip.number("Height"))/2-18)
        try require(gameScore == 4 && abs(awardChip.number("Left")-centreX) <= 5 && awardChip.number("Top") == centreY && audio?.url?.lastPathComponent == "click.wav","Numbers award places chip and increments score immediately with click")
        gameTesting = true; section = "Numbers"; show("TForm_NumbersMenu")
        activate(root.find("DIBBS_Hard")!)
        gameGeneration += 1; gameBusy = false; gameScore = 3; gameTesting = false
        answerNumbersHard(gameAnswer)
        try endRecording() // placement click -> praise
        try require(root.find("DIBI_Tick")?.visible != true && gameScore == 3,"Numbers Hard has no invented tick")
        try endRecording() // praise -> Right ExtraTime
        RunLoop.current.run(until:Date().addingTimeInterval(0.6))
        let prize = root.find("DIBI_Prize1")!
        let home = numberPrizeHomes[0]
        try require(gameScore > 3 && (abs(prize.number("Left")-home[0]) > 1 || abs(prize.number("Top")-home[1]) > 1),"Numbers Hard points begin before prize movement completes")
        // Colours Hard: animation -> shutter -> praise -> ExtraTime500 -> points.
        gameTesting = true; section = "Colours"; show("TForm_ColoursMenu")
        activate(root.find("DIBBS_Hard")!)
        gameGeneration += 1; gameBusy = false; gameScore = 3; gameTesting = false
        answerColoursHard(gameAnswer)
        try require(root.find("DIBI_Camera")?.visible == true && root.find("DIBI_Tick")?.visible == true && audio == nil,"Colours camera moves before praise")
        RunLoop.current.run(until:Date().addingTimeInterval(0.6))
        try require(root.find("DIBI_Tick")?.visible == false && audio?.url?.lastPathComponent == "camera.wav","Colours shutter follows movement")
        try endRecording()
        try require(audio?.url?.lastPathComponent.hasPrefix("fyes") == true && root.find("DIBI_Camera")?.visible == true && gameScore == 3,"Colours praise retains camera and old score")
        try endRecording()
        RunLoop.current.run(until:Date().addingTimeInterval(0.2))
        try require(root.find("DIBI_Camera")?.visible == true && gameScore == 3,"Colours Yes ExtraTime")
        RunLoop.current.run(until:Date().addingTimeInterval(0.4))
        try require(root.find("DIBI_Camera")?.visible == false && gameScore > 3,"Colours points follow Yes delay")
        gameTesting = true; section = "Numbers"; show("TForm_NumbersMenu")
        activate(root.find("DIBBS_Easy")!)
        stopCourseAudio(); gameGeneration += 1; gameScore = 7; gameTesting = false
        numberChips[0].properties["Visible"] = true
        finishNumbersEasy()
        try require(gameBlendImage != nil && root.find("EtCM_MaleSpeaker")?.visible == false,"Safe starts with scene blend and hidden actors")
        RunLoop.current.run(until:Date().addingTimeInterval(0.75))
        try require(gameBlendImage == nil && root.find("DIBIS_Safe")?.visible == true,"Safe frame sequence follows first blend")
        func waitForSafe(_ description: String, _ condition: () -> Bool) throws {
            let deadline = Date().addingTimeInterval(10)
            while !condition() && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            try require(condition(),description)
        }
        try waitForSafe("Safe2 blends chips away and selects frame6") {
            gameBlendImage != nil && root.find("DIBIS_Safe")?.number("ImageIndex") == 6 && numberChips[0].visible == false
        }
        let safe2Start = Date()
        try waitForSafe("Safe3 blends safe away") {
            gameBlendImage != nil && root.find("DIBIS_Safe")?.visible == false
        }
        try require(Date().timeIntervalSince(safe2Start) >= 1.8,"Safe2 retains its two-second blend")
        try waitForSafe("Safe transitions finish before result") { gameBlendImage == nil && gameShowingResult }
        gameTesting = true; section = "Numbers"; show("TForm_NumbersMenu")
        activate(root.find("DIBBS_Hard")!)
        stopCourseAudio(); gameGeneration += 1; gameTesting = false
        root.find("DIBI_Prize10")?.properties["Visible"] = true
        finishNumbersHard()
        let cork = root.find("DIBI_Cork")!
        try require(root.find("DIBI_Bottle")?.visible == true && root.find("DIBI_Prize10")?.visible == false && root.find("DIBIS_Spin")?.visible == true,"Numbers Pop replaces final prize and shows spinner")
        RunLoop.current.run(until:Date().addingTimeInterval(0.3))
        try require(cork.number("Top") == -cork.number("Height") && root.find("DIBI_Bottle")?.visible == true,"Numbers cork leaves screen in 250ms and bottle remains")
        gameTesting = true; section = "Time"; show("TForm_TimeMenu")
        activate(root.find("DIBBS_Easy")!)
        stopCourseAudio(); gameGeneration += 1; gameTesting = false
        finishTimeEasy()
        let thumb = root.find("DIBI_ThumbUp")!
        let thumbStart = Date()
        for (time,visible) in [(0.2,true),(0.6,false),(1.0,true),(1.4,false),(1.8,true)] {
            RunLoop.current.run(until:thumbStart.addingTimeInterval(time))
            try require(thumb.visible == visible && !gameShowingResult,"Time thumb phase at \(time)")
        }
        RunLoop.current.run(until:thumbStart.addingTimeInterval(2.2))
        try require(thumb.visible && gameShowingResult,"Time third thumbs-up remains visible at ShowScore")
        try checkNumberSpin()
        gameTesting = true; section = "Shopping"; show("TForm_ShoppingMenu")
        activate(root.find("DIBBS_Easy")!)
        stopCourseAudio(); gameGeneration += 1; gameTesting = false
        gameQuestion = 10; finishShoppingEasy()
        let drawer = root.find("DIBI_Drawer")!
        try require(drawer.visible && (1...4).allSatisfy { root.find("DIBI_Item\($0)")?.visible == false }, "Clear choices before Till")
        try require(audio?.url?.lastPathComponent.lowercased() == "cashtill.wav", "Till recording")
        try endRecording()
        let beltStart = Date()
        RunLoop.current.run(until:beltStart.addingTimeInterval(1.1))
        try require(drawer.visible && !gameShowingResult && root.find("DIBI_Shel10")?.number("Left") == 1024, "Wizz holds drawer at belt end")
        RunLoop.current.run(until:beltStart.addingTimeInterval(1.35))
        try require(!drawer.visible && gameShowingResult, "Wizz timer opens score")
        print("Game feedback checks passed: fourteen source-derived routes plus Numbers reward and safe-blend boundaries and Colours Hard camera sequence, wrong/no score and marker boundaries, and delayed right-marker dismissal. Audio end callbacks were invoked explicitly.")
    }

    func checkNumberSpin() throws {
        func require(_ ok: Bool,_ message: String) throws {
            if !ok { throw NSError(domain:message,code:1) }
        }
        for mode in ["Easy","Hard"] {
            gameTesting = true; section = "Numbers"; show("TForm_NumbersMenu")
            activate(root.find("DIBBS_\(mode)")!)
            stopCourseAudio(); gameGeneration += 1; gameTesting = false; gameBusy = true
            if mode == "Easy" { shuffleNumbersEasy() } else { nextNumbersHardQuestion() }
            let spin = root.find("DIBIS_Spin")!
            try require(spin.visible && audio?.url?.lastPathComponent.lowercased() == "spin.wav","Spin recording missing")
            // Initial player preparation can block the main thread for >100 ms.
            // Compare observed changes against their actual monotonic timestamps.
            let started = spin.cycleStart!
            var frame = 0, samples = 0
            let until = ProcessInfo.processInfo.systemUptime + 0.65
            while ProcessInfo.processInfo.systemUptime < until {
                RunLoop.current.run(until:Date().addingTimeInterval(0.005))
                let now = ProcessInfo.processInfo.systemUptime
                guard let current = spin.cycleFrame(at:now) else { throw NSError(domain:"Spin ended early",code:1) }
                if current != frame {
                    let elapsed = now - started
                    try require(current == (Int(elapsed * 1000) % 100)/50 && gameBusy, "Spin phase at \(elapsed)")
                    frame = current
                    samples += 1
                }
            }
            try require(samples >= 10, "Spin cadence \(mode) changes \(samples)")
            print("Spin",mode,samples,"changes in 650 ms")
            guard let player = audio else { throw NSError(domain:"Spin audio",code:1) }
            player.stop(); audioPlayerDidFinishPlaying(player,successfully:true)
            let deadline = Date().addingTimeInterval(2)
            while gameBusy && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.01))
            }
            try require(!spin.visible && spin.cycleStart == nil && !gameBusy,"Prompt starts on spin completion")
        }
    }
}
