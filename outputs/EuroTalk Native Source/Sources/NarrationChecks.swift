import AppKit
import AVFoundation

extension CourseView {
    func runNarrationChecks() throws {
        func require(_ value:Bool,_ message:String) throws {
            if !value { throw NSError(domain:"NarrationCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        func completeRecording() throws {
            guard let player = audio else { throw NSError(domain:"NarrationCheck",code:2) }
            player.stop()
            audioPlayerDidFinishPlaying(player,successfully:true)
            let deadline = Date().addingTimeInterval(2)
            while audioCompletion != nil && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.02))
            }
            try require(audioCompletion == nil,"Completion handler did not run")
        }
        coursePreferences.removeObject(forKey:"IntroNarrationPlayed")
        coursePreferences.removeObject(forKey:"MenuIntroNarrationPlayedV2")
        show("TForm_StartNew"); playIntroNarrationIfNeeded()
        try require(audio?.url?.lastPathComponent == "7help1.mp3","Start uses welcome recording only")
        let first = audio
        playIntroNarrationIfNeeded()
        try require(audio === first,"Pending intro is not restarted by duplicate display callbacks")
        try require(!coursePreferences.bool(forKey:"IntroNarrationPlayed"),"Starting playback does not mark it completed")
        show("TForm_TypeName")
        RunLoop.current.run(until:Date().addingTimeInterval(0.03))
        try require(audio == nil && !coursePreferences.bool(forKey:"IntroNarrationPlayed"),"Interrupted welcome remains incomplete")
        show("TForm_Menu"); playIntroNarrationIfNeeded()
        try require(audio?.url?.lastPathComponent == "7help3.mp3","Menu uses original help3")
        try completeRecording()
        try require(coursePreferences.bool(forKey:"MenuIntroNarrationPlayedV2") && !coursePreferences.bool(forKey:"IntroNarrationPlayed"),"Menu completion is independent from interrupted welcome")
        show("TForm_StartNew"); playIntroNarrationIfNeeded()
        try completeRecording()
        try require(coursePreferences.bool(forKey:"IntroNarrationPlayed"),"Completed welcome is remembered")
        show("TForm_Menu"); playIntroNarrationIfNeeded()
        try require(audio == nil,"Completed menu introduction does not repeat")
        coursePreferences.removeObject(forKey:"MenuIntroNarrationPlayedV2")
        show("TForm_Menu"); playIntroNarrationIfNeeded()
        try require(audio?.url?.lastPathComponent == "7help3.mp3","Legacy welcome flag does not suppress menu explanation")
        stopCourseAudio()
        coursePreferences.set(true,forKey:"MenuIntroNarrationPlayedV2")
        show("TForm_NewUser")
        guard let help = root.find("DIBBS_Help") else { throw NSError(domain:"MissingHelp",code:3) }
        activate(help)
        let opened = helpPanel != nil && audio?.url?.lastPathComponent == "7help2.mp3"
        closeOriginalHelp()
        try require(opened && screen == "TForm_Menu","Help 35 opens Menu directly")
        RunLoop.current.run(until:Date().addingTimeInterval(0.1))
        try require(audio?.url?.lastPathComponent == "7help3.mp3","Requested menu explanation plays once")
        try completeRecording()
        show("TForm_Menu")
        RunLoop.current.run(until:Date().addingTimeInterval(0.1))
        try require(audio == nil,"Help request consumed")
        // Leave Menu before its scheduled explanation can start. The next
        // unrelated visit must not inherit the one-shot NewUser help request.
        show("TForm_NewUser")
        activate(root.find("DIBBS_Help")!)
        closeOriginalHelp()
        try require(screen == "TForm_Menu","NewUser help returned to menu")
        activate(root.find("DIBIS_Sect1")!)
        try require(screen == "TForm_WordsMenu","Immediate jump to Words")
        navigateBack()
        RunLoop.current.run(until:Date().addingTimeInterval(0.2))
        try require(screen == "TForm_Menu" && audio == nil,"Stale help replay after fast menu exit")
        // Interrupt welcome in Russian and menu help in English, then
        // change languages through each form's own selector.
        for (form,button,key,track,from,to) in [
            ("TForm_StartNew","DIBBS_ChangeLang","IntroNarrationPlayed",1,7,2),
            ("TForm_Menu","DIBBS_Language","MenuIntroNarrationPlayedV2",3,2,7)
        ] {
            coursePreferences.removeObject(forKey:key)
            show(form)
            playIntroNarrationIfNeeded()
            guard let previous = audio, previous.isPlaying, previous.volume == 0,
                  previous.url?.lastPathComponent == "\(from)help\(track).mp3",
                  let change = root.find(button) else { throw NSError(domain:"IntroLanguage."+form,code:5) }
            activate(change)
            try require(screen == "TForm_Language" && !previous.isPlaying &&
                        !coursePreferences.bool(forKey:key),"Language interrupts unfinished introduction")
            guard let row = installedSourceIDs.firstIndex(of:to), let list = root.find("DIBI_List") else {
                throw NSError(domain:"IntroLanguageList",code:6)
            }
            scrollLanguages(by:row-languageScrollRow)
            lastClickPoint = NSPoint(x:450,y:407)
            activate(list)
            try require(selectedSourceLanguage == to && coursePreferences.integer(forKey:"SourceLanguageID") == to &&
                        audio?.url == sourceGreetingURL(for:to),"Selected greeting and stored language")
            navigateBack()
            RunLoop.current.run(until:Date().addingTimeInterval(0.15))
            try require(screen == form && audio?.isPlaying == true && audio?.volume == 0 &&
                        audio?.url?.lastPathComponent == "\(to)help\(track).mp3","Localized intro on return to "+form)
            audioPlayerDidFinishPlaying(previous,successfully:true)
            try require(!coursePreferences.bool(forKey:key),"Old language completion cannot mark the new track")
            try completeRecording()
            try require(coursePreferences.bool(forKey:key),"Localized completion saved")
        }
        print("Language change during welcome and menu narration passed")
        for (form,key,file) in [("TForm_StartNew","IntroNarrationPlayed","7help1.mp3"),
                                ("TForm_Menu","MenuIntroNarrationPlayedV2","7help3.mp3")] {
            coursePreferences.removeObject(forKey:key)
            show(form)
            let startDeadline = Date().addingTimeInterval(2)
            while audio?.isPlaying != true && Date() < startDeadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.02))
            }
            guard let player = audio, player.url?.lastPathComponent == file, player.isPlaying else {
                throw NSError(domain:file,code:4)
            }
            let deadline = Date().addingTimeInterval(player.duration + 3)
            while !coursePreferences.bool(forKey:key) && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.05))
            }
            try require(!player.isPlaying && coursePreferences.bool(forKey:key),"Natural completion of "+file)
        }
        print("Narration checks passed: natural welcome and menu completion, help 35 replay, correct screen recordings, interruption, completion, duplicate callbacks, legacy preference and one-time menu explanation.")
    }
}

extension CourseView {
    func checkNarrationRestart(reopening:Bool) throws {
        func check(_ ok:Bool,_ message:String) throws {
            if !ok { throw NSError(domain:"NarrationRestart",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        try check(diagnosticLaunch && playbackVolume == 0,"Muted diagnostic required")
        if !reopening {
            let id = UUID().uuidString
            defer { coursePreferences.removePersistentDomain(forName:"EuroTalkDiagnostic."+id) }
            for step in 0...3 {
                let child = Process()
                child.executableURL = Bundle.main.executableURL
                child.arguments = ["--narration-reopen-test","--narration-test"]
                var env = ProcessInfo.processInfo.environment
                env["EUROTALK_REOPEN_ID"] = id
                env["EUROTALK_NARRATION_STEP"] = String(step)
                child.environment = env
                try child.run()
                child.waitUntilExit()
                try check(child.terminationStatus == 0,"Narration step \(step) failed")
            }
            print("Narration restart passed across four isolated launches")
            return
        }
        let env = ProcessInfo.processInfo.environment
        guard let step = Int(env["EUROTALK_NARRATION_STEP"] ?? ""), (0...3).contains(step),
              env["EUROTALK_REOPEN_ID"] == diagnosticID.uuidString else {
            throw NSError(domain:"NarrationRestart",code:2)
        }
        func checkTrack(_ file:String,_ key:String,completed:Bool,interrupt:Bool) throws {
            try check(coursePreferences.bool(forKey:key) == completed,"Wrong persisted flag for "+file)
            RunLoop.current.run(until:Date().addingTimeInterval(0.25))
            if completed {
                try check(audio == nil && audioCompletion == nil,"Unexpected replay "+file)
                return
            }
            guard let player = audio, player.isPlaying, player.volume == 0,
                  player.url?.lastPathComponent == file else { throw NSError(domain:file,code:step) }
            if interrupt {
                print("Exiting during "+file)
                return
            }
            let deadline = Date().addingTimeInterval(player.duration+3)
            while !coursePreferences.bool(forKey:key) && Date() < deadline {
                RunLoop.current.run(until:Date().addingTimeInterval(0.05))
            }
            try check(coursePreferences.bool(forKey:key) && !player.isPlaying,"Incomplete "+file)
            print("Finished "+file)
        }
        try check(screen == "TForm_StartNew","Unexpected startup screen")
        try checkTrack("7help1.mp3","IntroNarrationPlayed",completed:step>=2,interrupt:step==0)
        if step == 0 { return }
        show("TForm_Menu")
        try checkTrack("7help3.mp3","MenuIntroNarrationPlayedV2",completed:step==3,interrupt:step==1)
    }
}
