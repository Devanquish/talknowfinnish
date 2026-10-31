import AppKit
import AVFoundation

extension Delegate {
    func runPracticeChecks(folder: URL) throws {
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        func require(_ ok: Bool, _ text: String) throws { if !ok { throw NSError(domain:"PracticeCheck",code:1,userInfo:[NSLocalizedDescriptionKey:text]) } }
        var counts: [String:Int] = [:]; var audioCount = 0
        for name in ["Words","Phrases","Colours","Body","Numbers","Time","Shopping","Countries"] {
            course.show("TForm_Menu")
            let menuButton = course.root.find("DIBIS_Sect\(course.sections.firstIndex(of:name)!+1)")!
            course.activate(menuButton)
            try require(course.screen == "TForm_\(name)Menu", "Menu navigation: \(name)")
            course.activate(course.root.find("DIBBS_Practice")!)
            try require(course.screen == "TForm_\(name)Practice" && course.otherPractice, "Practice navigation: \(name)")
            let order = course.practiceOrder; counts[name] = order.count
            try require(!order.isEmpty && Set(order).count == order.count,"Unique practice IDs")
            for (index,id) in order.enumerated() {
                course.selectPractice(index,play:false)
                try require(course.practiceIndex == index,"Selection")
                for (key,value) in course.practiceItem(id) {
                    guard let asset = value as? [String:Any], let file = asset["file"] as? String else { throw NSError(domain:"Asset",code:1) }
                    try require(NSImage(contentsOf:course.resources.appendingPathComponent("assets/"+file)) != nil,"Image \(name)/\(id)/\(key)")
                }
                for voice in ["m","f"] {
                    let audio = try AVAudioPlayer(contentsOf:course.resources.appendingPathComponent("audio/\(voice)\(course.practicePrefix)\(id).aif"))
                    try require(audio.duration > 0,"Audio \(name)/\(id)"); audioCount += 1
                }
                if name == "Time", let times = course.practiceTables["time"] {
                    let m = times[index*2]
                    try require(course.root.find("DIBBS_Min\(m)")?.visible == true,"Time minute choice")
                    try require(course.practiceHour == index/3+1,"Time hour")
                }
            }
            try course.exportSnapshot(to:folder.appendingPathComponent("\(name)-last.png").path)
            course.selectPractice(0,play:false)
            try course.exportSnapshot(to:folder.appendingPathComponent("\(name)-first.png").path)
            // DIBButton_Play is the learner-recording replay control.  The
            // original course-audio repeat is driven by the picture/speaker
            // route, so invoke that native route directly in this resource
            // check and verify that an original file is queued.
            course.playPractice(["m"])
            try require(course.audio?.url?.lastPathComponent == "m\(course.practicePrefix)\(course.practiceOrder[0]).aif",
                        "Repeat route queues original audio")
            course.stopPracticeAudio()
        }
        try require(counts.values.reduce(0,+)==234 && audioCount==468,"All additional course items covered")
        let report: [String:Any] = ["status":"passed","sections":counts,"items":234,"recordingsDecoded":audioCount,"gamesDeferred":true]
        try JSONSerialization.data(withJSONObject:report,options:[.prettyPrinted,.sortedKeys]).write(to:folder.appendingPathComponent("practice-checks.json"))
        print("All eight additional practice sections passed: 234 items, 468 original recordings.")
    }
}

extension Delegate {
    func startPracticeAudioCheck(target: URL) {
        let names = ["Words","Phrases","Colours","Body","Numbers","Time","Shopping","Countries"]
        var completed: [String] = []; var voices = Set<String>()
        let started = ProcessInfo.processInfo.systemUptime
        func begin(_ name: String) {
            course.show("TForm_\(name)Practice"); course.sequential = true; course.selectPractice(0)
        }
        begin(names[0])
        Timer.scheduledTimer(withTimeInterval:0.025,repeats:true) { timer in
            if let voice = self.course.speakingVoice { voices.insert(voice) }
            let elapsed = ProcessInfo.processInfo.systemUptime-started
            if self.course.practiceIndex == 1 && voices == Set(["m","f"]) {
                self.course.stopPracticeAudio(); completed.append(names[completed.count]); voices = []
                if completed.count < names.count { begin(names[completed.count]) }
            }
            if completed.count == names.count || elapsed > 150 {
                timer.invalidate(); self.course.stopPracticeAudio()
                let report: [String:Any] = ["status":completed.count == names.count ? "passed":"failed","sectionsWithBothVoicesAndAutomaticAdvance":completed,"elapsedSeconds":elapsed]
                if let data = try? JSONSerialization.data(withJSONObject:report,options:.prettyPrinted) { try? data.write(to:target) }
                NSApp.terminate(nil)
            }
        }
    }
}
