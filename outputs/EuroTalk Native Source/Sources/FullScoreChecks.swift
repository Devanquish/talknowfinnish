import AppKit

extension CourseView {
    func checkFullScore(retries:Bool = false, practice:[String:Int] = [:]) throws {
        guard diagnosticLaunch, practice.isEmpty ? learnerProfiles.isEmpty : currentLearner?.bestScores == practice else { throw NSError(domain:"TestProfile",code:1) }
        courseVolume = 0
        gameTesting = true
        checkingFullScore = true
        defer { checkingFullScore = false; gameTesting = false; gameGeneration += 1 }
        var results = practice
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
            let count = quiz ? expected : (retries ? 17 : 10)
            var round = 0, attempt = 0, score = 0
            var pinAnswers = [Int]()
            var retryTarget: Int?
            var hiddenTags = Set<Int>()
            // Zero, then a 5 -> 3 -> 1 -> 0 penalty chain, then two later errors.
            let mistakes = [2,3,0,0,1,0,0,0,0,1]
            while !gameShowingResult && Date() < deadline {
                RunLoop.current.run(until: Date().addingTimeInterval(0.002))
                if gameShowingResult || gameBusy { continue }
                if quiz && !quizRemaining.contains(quizTargetSlot) { continue }
                let slot = quiz ? quizTargetSlot : (gameChoices.firstIndex(of:gameAnswer) ?? -1)
                let topic = quiz ? categories[quizCards[slot].category] : section
                let id = quiz ? quizCards[slot].id : gameAnswer
                if !retries && screen == "TForm_WordsHard" && section == "Words",
                   let dir = ProcessInfo.processInfo.environment["EUROTALK_ROUND_CAPTURES"] {
                    try exportSnapshot(to:URL(fileURLWithPath:dir).appendingPathComponent("complete-\(gameQuestion+1).png").path)
                }
                if !quiz && !retries, let dir = ProcessInfo.processInfo.environment["EUROTALK_LESSON_CAPTURES"] {
                    let mode = form.hasSuffix("Hard") ? "Hard" : "Easy"
                    let name = "\(section)-\(mode)-\(gameQuestion+1).png"
                    try exportSnapshot(to:URL(fileURLWithPath:dir).appendingPathComponent(name).path)
                }
                let prior = history[topic]?[id] ?? 100
                if retries {
                    guard round < 10, gameQuestion == round, gameScore == score,
                          retryTarget == nil || retryTarget == id else {
                        throw NSError(domain:"\(key) expected round \(round) score \(score) got \(gameQuestion) score \(gameScore) target \(id)",code:attempt)
                    }
                }
                // 004ff804 removes each mistaken picture until the next question.
                for tag in hiddenTags {
                    guard root.find("DIBImage\(tag)")?.visible == false else {
                        throw NSError(domain:key+" wrong picture still visible",code:tag)
                    }
                }
                let wrong = retries && attempt < mistakes[round]
                if attempt == 0 {
                    history[topic,default:[:]][id] = wrong ? min(800,prior*2) : max(1,prior*71/100)
                }
                let direct = ["TForm_ColoursHard","TForm_NumbersHard"].contains(form)
                guard slot >= 0 || direct else { throw NSError(domain:key+" missing answer",code:gameAnswer) }
                var tag = direct ? gameAnswer : slot + (form == "TForm_WordsEasy" ? 5 : 1)
                if wrong {
                    if direct {
                        tag = (gameAnswer+attempt) % (form == "TForm_ColoursHard" ? 12 : 20) + 1
                    } else {
                        let options = gameChoices.indices.filter { gameChoices[$0] != gameAnswer }
                        guard !options.isEmpty else {
                            throw NSError(domain:key+" missing distractor",code:round)
                        }
                        tag = options[attempt % options.count] + (form == "TForm_WordsEasy" ? 5 : 1)
                    }
                    if form == "TForm_WordsHard" { hiddenTags.insert(tag) }
                    retryTarget = id
                    score = max(0, score-2)
                    attempt += 1
                } else {
                    hiddenTags.removeAll()
                    retryTarget = nil
                    score += 5
                    round += 1
                    attempt = 0
                }
                if form == "TForm_CountriesHard" && !wrong { pinAnswers.append(id) }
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
                guard answers-before <= count else { throw NSError(domain:key+" extra click",code:answers) }
            }
            if form == "TForm_CountriesHard" {
                guard Set(pinAnswers).count == 10 else { throw NSError(domain:"Country pin count",code:pinAnswers.count) }
                for (offset,answer) in pinAnswers.enumerated() {
                    guard let pin = root.find("DIBI_Pin\(offset+1)"), pin.visible,
                          countryPins[String(answer)] == [Int(pin.number("Left")),Int(pin.number("Top"))]
                    else { throw NSError(domain:"Misplaced country pin",code:offset+1) }
                }
                print("All ten country pins match the successful answers")
            }
            results[key] = expected
            guard gameShowingResult, gameScore == expected, answers-before == count,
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
                try play(retries ? 41 : 50,key:key,quiz:false)
            }
        }
        if retries {
            learnerProfiles.removeAll()
            currentProfileID = nil
            loadLearnerProfiles()
            try verifyHistory("retry reload")
            guard answers == 306, results.count == 18 + practice.count, currentLearner?.total == 738,
                  currentLearner?.bestScores == results else { throw NSError(domain:"Retry totals",code:answers) }
            print("18 lesson games passed 126 wrong and 180 correct clicks, 738 points and learning history after reload")
            return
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

extension CourseView {
    func checkJourney(reopening:Bool) throws {
        func check(_ ok:Bool,_ step:String) throws {
            if !ok { throw NSError(domain:"Journey "+step+" "+screen,code:1) }
        }
        func click(_ key:String) throws {
            guard let button = root.find(key), canActivate(button) else { throw NSError(domain:screen+key,code:2) }
            activate(button)
        }
        func quitFromStart() throws {
            show("TForm_StartNew")
            let marker = diagnosticDirectory.appendingPathComponent(reopening ? "second.quit" : "first.quit")
            _ = NotificationCenter.default.addObserver(forName:NSApplication.willTerminateNotification,object:NSApp,queue:nil) { _ in
                try? Data("quit".utf8).write(to:marker)
            }
            fflush(stdout)
            try click("DIBBS_Quit")
        }
        try check(diagnosticLaunch && playbackVolume == 0 && screen == "TForm_StartNew","start")
        let name = "Алексей Ää"
        let snapshot = diagnosticDirectory.appendingPathComponent("journey.json")
        if reopening {
            let expected = try JSONDecoder().decode(LearnerProfile.self,from:Data(contentsOf:snapshot))
            try click("DIBBS_Start")
            try check(screen == "TForm_ChooseName" && nameSelectedIndex == 0,"choose")
            try click("DIBBS_Button")
            try check(screen == "TForm_Menu" && learnerProfiles.count == 1,"menu")
            try check(currentLearner?.id == expected.id && currentLearner?.name == name && currentLearner?.sessions == 2,"identity")
            try check(currentLearner?.bestScores == expected.bestScores && currentLearner?.total == 738,"scores")
            try check(currentLearner?.adaptiveWeights == expected.adaptiveWeights,"history")
            print("Journey restored 27 marks, 738 points and history in session 2")
            try quitFromStart()
            return
        }
        try check(learnerProfiles.isEmpty,"clean")
        try click("DIBBS_Start")
        guard let field = nameEntry else { throw NSError(domain:"Journey name",code:3) }
        field.stringValue = name
        controlTextDidChange(Notification(name:NSControl.textDidChangeNotification,object:field))
        submitNameEntry(nil)
        try check(screen == "TForm_NewUser" && currentLearner?.name == name,"created")
        try click("DIBBS_Help")
        closeOriginalHelp()
        try check(screen == "TForm_Menu","help")
        try checkPracticeCycles(save:true)
        let practice = Dictionary(uniqueKeysWithValues:sections.filter{$0 != "Quiz"}.map{("TForm_"+$0+"Practice",0)})
        try check(currentLearner?.bestScores == practice,"nine marks")
        try checkFullScore(retries:true,practice:practice)
        guard let learner = currentLearner, learner.sessions == 1, learner.adaptiveWeights?.isEmpty == false else { throw NSError(domain:"Journey save",code:4) }
        try JSONEncoder().encode(learner).write(to:snapshot)
        try quitFromStart()
    }

    func runJourneyProcesses() throws {
        guard diagnosticLaunch, let binary = Bundle.main.executableURL else { throw NSError(domain:"Journey binary",code:5) }
        let id = UUID().uuidString
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("EuroTalkDiagnostic-"+id)
        defer {
            UserDefaults(suiteName:"EuroTalkDiagnostic."+id)?.removePersistentDomain(forName:"EuroTalkDiagnostic."+id)
            try? FileManager.default.removeItem(at:folder)
        }
        for flag in ["--journey-first-test","--journey-reopen-test"] {
            let child = Process()
            child.executableURL = binary
            child.arguments = [flag]
            child.environment = ProcessInfo.processInfo.environment.merging(["EUROTALK_REOPEN_ID":id]) { _,new in new }
            try child.run()
            child.waitUntilExit()
            let marker = folder.appendingPathComponent(flag == "--journey-first-test" ? "first.quit" : "second.quit")
            guard (try? Data(contentsOf:marker)) == Data("quit".utf8) else { throw NSError(domain:flag+" missing quit",code:7) }
            guard child.terminationReason == .exit, child.terminationStatus == 0 else { throw NSError(domain:flag,code:6) }
        }
    }
}
