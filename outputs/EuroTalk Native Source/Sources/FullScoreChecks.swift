import AppKit

extension CourseView {
    func checkFullScore() throws {
        guard diagnosticLaunch, learnerProfiles.isEmpty else { throw NSError(domain:"TestProfile",code:1) }
        courseVolume = 0
        gameTesting = true
        checkingFullScore = true
        defer { checkingFullScore = false; gameTesting = false; gameGeneration += 1 }
        var results = [String:Int]()
        let initialFrame = frame
        defer { frame = initialFrame }
        var answers = 0
        // Keep an independent ledger from the requested cards before each click.
        var history = [String:[Int:Int]]()
        let categories = ["", "Words", "Food", "Colours", "Body", "Numbers", "Time", "Shopping", "Countries"]
        func verifyHistory(_ step:String) throws {
            for topic in sections where topic != "Quiz" {
                let actual = restoredAdaptiveWeights(for:topic)
                let expected = history[topic] ?? [:]
                if let id = Set(actual.keys).union(expected.keys).sorted().first(where:{ actual[$0] != expected[$0] }) {
                    throw NSError(domain:"History at \(step) \(topic) #\(id) expected \(expected[id] ?? -1) got \(actual[id] ?? -1)",code:answers)
                }
            }
        }
        func play(_ expected: Int, key: String, quiz: Bool) throws {
            let form = screen
            let deadline = Date().addingTimeInterval(90)
            let before = answers
            while !gameShowingResult && Date() < deadline {
                RunLoop.current.run(until: Date().addingTimeInterval(0.002))
                if gameShowingResult || gameBusy { continue }
                if quiz && !quizRemaining.contains(quizTargetSlot) { continue }
                let slot = quiz ? quizTargetSlot : (gameChoices.firstIndex(of:gameAnswer) ?? -1)
                let topic = quiz ? categories[quizCards[slot].category] : section
                let id = quiz ? quizCards[slot].id : gameAnswer
                let prior = history[topic]?[id] ?? 100
                history[topic,default:[:]][id] = max(1,prior*71/100)
                let direct = ["TForm_ColoursHard","TForm_NumbersHard"].contains(form)
                guard slot >= 0 || direct else { throw NSError(domain:key+" missing answer",code:gameAnswer) }
                let tag = direct ? gameAnswer : slot + (form == "TForm_WordsEasy" ? 5 : 1)
                try autoreleasepool {
                    let sizes = [NSSize(width:640,height:500), NSSize(width:1024,height:768), NSSize(width:1536,height:1152)]
                    frame.size = sizes[answers % sizes.count]
                    let canvas = NSImage(size:bounds.size)
                    canvas.lockFocusFlipped(true)
                    displayIgnoringOpacity(bounds,in:NSGraphicsContext.current!)
                    canvas.unlockFocus()
                    let events = ["ItemClick","FlagClick","ImageClick","WordClick","NumberClick","ButtonClick","DIBButtonClick"]
                    let choices = hitRegions.filter { node,_ in
                        quiz ? node.name == "DIBIS_Card\(tag)" :
                            events.contains(node.string("OnClick")) && Int(node.number("Tag")) == tag
                    }
                    guard let (node,rect) = choices.first else {
                        throw NSError(domain:key+" missing answer tag",code:tag)
                    }
                    let location = convert(NSPoint(x:origin.x+rect.midX*canvasScale,y:origin.y+rect.midY*canvasScale),to:nil)
                    func event(_ type:NSEvent.EventType) throws -> NSEvent {
                        guard let e = NSEvent.mouseEvent(with:type,location:location,modifierFlags:[],timestamp:0,
                                windowNumber:window?.windowNumber ?? 0,context:nil,eventNumber:1,clickCount:1,pressure:1),
                              let target = hit(e) else { throw NSError(domain:key+" missed "+node.name,code:tag) }
                        // Face and backing share the Windows card handler and slot.
                        let matches = quiz ? target.string("OnClick") == "DIBI_CardClick" &&
                            target.number("Tag") == Double(tag) : target === node
                        guard matches else { throw NSError(domain:key+" blocked "+node.name+" by "+target.name,code:tag) }
                        return e
                    }
                    mouseDown(with:try event(.leftMouseDown))
                    mouseUp(with:try event(.leftMouseUp))
                }
                answers += 1
                guard answers-before <= (quiz ? expected : 10) else { throw NSError(domain:key+" extra click",code:answers) }
            }
            results[key] = expected
            guard gameShowingResult, gameScore == expected, answers-before == (quiz ? expected : 10),
                  currentLearner?.bestScores == results else {
                throw NSError(domain:"\(key) score \(gameScore) answers \(answers-before) busy \(gameBusy)",code:gameQuestion)
            }
            try verifyHistory(key)
            completeGameFinale()
            print(key, gameScore, currentLearner?.total ?? -1)
            fflush(stdout)
        }
        for topic in sections where topic != "Quiz" {
            for mode in ["Easy","Hard"] {
                section = topic
                show("TForm_\(topic)Menu")
                guard let button = root.find("DIBBS_"+mode) else { throw NSError(domain:topic,code:1) }
                activate(button)
                let key = ["Words","Phrases"].contains(topic) ? "TForm_Words"+mode+"-"+topic : "TForm_"+topic+mode
                try play(50,key:key,quiz:false)
            }
        }
        for mode in ["Easy","Hard"] {
            for index in 1...9 {
                show("TForm_QuizMenu")
                selectQuizMenuSide(mode == "Hard" ? 1 : 0)
                guard let button = root.find("DIBBS_\(mode)\(index)") else { throw NSError(domain:mode,code:index) }
                activate(button)
                try play(mode == "Hard" ? 55 : 45,key:"TForm_Quiz\(mode)-\(index%9)",quiz:true)
            }
        }
        learnerProfiles.removeAll()
        currentProfileID = nil
        loadLearnerProfiles()
        try verifyHistory("profile reload")
        print("Verified per-word learning history for all 36 results and profile reload")
        guard answers == 1080, results.count == 36, currentLearner?.total == 1800,
              currentLearner?.bestScores == results else { throw NSError(domain:"Saved total",code:answers) }
        checkingFullScore = false
        gameTesting = false
        frame = initialFrame
        show("TForm_Award")
        let deadline = Date().addingTimeInterval((awardScalePlayer?.duration ?? 0)+4)
        while audio == nil && Date() < deadline {
            RunLoop.current.run(until:Date().addingTimeInterval(0.02))
        }
        guard let button = root.find("DIBBS_Print"), canActivate(button),
              root.find("Label_Score")?.string("Caption") == "1800",
              audio?.url?.lastPathComponent.lowercased() == "7wrdk.mp3" else {
            throw NSError(domain:"PerfectAward",code:1800)
        }
        let args = CommandLine.arguments
        if let i = args.firstIndex(of:"--full-score-test"), args.count > i+1 {
            let folder = URL(fileURLWithPath:args[i+1])
            try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
            try exportSnapshot(to:folder.appendingPathComponent("award.png").path)
            try JSONEncoder().encode(results).write(to:folder.appendingPathComponent("results.json"))
        }
        print("1080 answers, 36 saved results, 1800 points after reload")
    }
}
