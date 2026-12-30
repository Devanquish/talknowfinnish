import AppKit
import AVFoundation

extension CourseView {
    func checkNumberRounds(in folder:URL) throws {
        guard diagnosticLaunch, playbackVolume == 0 else { throw NSError(domain:"Muted test required",code:1) }
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        defer { stopCourseAudio(); gameTesting = false; gameGeneration += 1 }
        for hard in [false,true] {
            gameTesting = true
            let mode = hard ? "Hard" : "Easy"
            section = "Numbers"; show("TForm_NumbersMenu")
            activate(root.find("DIBBS_"+mode)!)
            var seen = Set<Int>()
            for round in 1...10 {
                let name = mode+"-"+String(round)
                guard gameQuestion == round-1, !gameBusy, seen.insert(gameAnswer).inserted else {
                    throw NSError(domain:"Unexpected round "+name,code:gameAnswer)
                }
                try exportSnapshot(to:folder.appendingPathComponent(name+".png").path)
                var cells = [[Int]]()
                var correct: Element?
                for tag in 1...(hard ? 20 : 4) {
                    let id = hard ? tag : gameChoices[tag-1]
                    let node = root.find((hard ? "PaintBox" : "DIBI_Item")+String(tag))!
                    guard let rect = hitRegions.first(where:{ $0.0 === node })?.1,
                          Int(node.number("Tag")) == tag else { throw NSError(domain:name,code:tag) }
                    cells.append([id,Int(rect.minX),Int(rect.minY),Int(rect.width),Int(rect.height)])
                    for x in [rect.minX+2,rect.midX,rect.maxX-2] {
                        for y in [rect.minY+2,rect.midY,rect.maxY-2] {
                            let point = NSPoint(x:x,y:y)
                            guard hitRegions.reversed().first(where:{ $0.1.contains(point) && canActivate($0.0) })?.0 === node
                            else { throw NSError(domain:"Blocked "+name,code:tag) }
                        }
                    }
                    if id == gameAnswer { correct = node }
                }
                gameTesting = false
                if hard { sayNumbersHardQuestion() } else { sayNumbersEasyQuestion() }
                guard let player = audio, player.volume == 0, player.isPlaying,
                      player.url?.lastPathComponent == easyVoice+"sc"+String(gameAnswer)+".aif",
                      let correct else { throw NSError(domain:"Number prompt "+name,code:gameAnswer) }
                stopCourseAudio(); gameTesting = true
                try JSONEncoder().encode(cells+[[gameAnswer]]).write(to:folder.appendingPathComponent(name+".json"))
                if !hard && round == 10 {
                    gameTesting = false
                    activate(correct)
                    try checkSafeFinale(in:folder)
                    gameTesting = true
                } else {
                    activate(correct)
                }
                guard gameScore == round*5 else { throw NSError(domain:"Number score "+name,code:gameScore) }
            }
        }
        print("Numbers: 20 prompts, 240 choices, 2160 hit probes")
    }

    private func checkSafeFinale(in folder:URL) throws {
        guard let safe = root.find("DIBIS_Safe"), numberChips.count == 50,
              numberChips.allSatisfy({ $0.visible }), gameScore == 45 else {
            throw NSError(domain:"Final five chips not staged",code:gameScore)
        }
        let start = ProcessInfo.processInfo.systemUptime
        var snapshots = [Int:CGImage]()
        var seen = [Int]()
        var blends = [Int:(Double,CGImage)]()
        var milestones = [Double]()
        var scores = [Int]()
        while !gameShowingResult && ProcessInfo.processInfo.systemUptime - start < 20 {
            let time = ProcessInfo.processInfo.systemUptime - start
            if scores.last != gameScore { scores.append(gameScore) }
            if safe.visible {
                let frame = Int(safe.number("ImageIndex"))
                if milestones.isEmpty { milestones.append(time) }
                if frame == 6 {
                    guard numberChips.allSatisfy({ !$0.visible }) else {
                        throw NSError(domain:"Chips remained on frame six",code:6)
                    }
                    if milestones.count == 2 { milestones.append(time) }
                } else {
                    guard gameScore == 50 && numberChips.allSatisfy({ $0.visible }) else {
                        throw NSError(domain:"Incomplete final heap",code:gameScore)
                    }
                    if gameBlendImage == nil && milestones.count == 1 { milestones.append(time) }
                }
                if seen.last != frame { seen.append(frame) }
                // Cache composited endpoints in memory. Encoding during
                // the 100 ms frames could itself cause skipped frames.
                if snapshots[frame] == nil { snapshots[frame] = captureGameScene() }
            } else if milestones.count == 3 { milestones.append(time) }
            if let blend = gameBlendImage, [1,3,4].contains(milestones.count) {
                let phase = milestones.count
                let progress = gameBlendProgress
                if abs(progress-0.5) < abs((blends[phase]?.0 ?? 0)-0.5),
                   let image = blend.cgImage(forProposedRect:nil,context:nil,hints:nil) {
                    blends[phase] = (progress,image)
                }
            }
            RunLoop.current.run(until:Date().addingTimeInterval(0.005))
        }
        milestones.append(ProcessInfo.processInfo.systemUptime - start)
        let durations = zip(milestones.dropFirst(),milestones).map { $0 - $1 }
        print("Safe frames",seen,"scores",scores,"durations",durations)
        guard gameShowingResult, scores == Array(45...50), snapshots.count == 7,
              seen == [0,1,0,1,0,1,0,1,0,1,2,3,4,5,6], durations.count == 4,
              zip(durations,[0.5,1.4,2.0,0.5]).allSatisfy({ abs($0-$1) < 0.25 }) else {
            throw NSError(domain:"Safe finale",code:seen.count)
        }
        guard blends.count == 3 else { throw NSError(domain:"Missing safe blend",code:blends.count) }
        for (phase,(progress,image)) in blends {
            guard abs(progress-0.5) < 0.15,
                  let png = NSBitmapImageRep(cgImage:image).representation(using:.png,properties:[:]) else {
                throw NSError(domain:"Safe blend capture",code:phase)
            }
            try png.write(to:folder.appendingPathComponent("Blend-\(phase).png"))
            try String(progress).write(to:folder.appendingPathComponent("Blend-\(phase).txt"),atomically:true,encoding:.utf8)
        }
        for (frame,image) in snapshots {
            guard let png = NSBitmapImageRep(cgImage:image).representation(using:.png,properties:[:]) else {
                throw NSError(domain:"Safe frame capture",code:frame)
            }
            try png.write(to:folder.appendingPathComponent("Safe-\(frame).png"))
        }
    }
}
