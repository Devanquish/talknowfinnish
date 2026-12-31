import AppKit

extension CourseView {
    func checkSceneRounds(in folder:URL) throws {
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        gameTesting = true
        defer { stopCourseAudio(); gameTesting = false; gameGeneration += 1 }
        var buttons = 0, retries = 0
        for topic in ["Food","Body","Shopping"] {
            let path = "interface/\(topic.lowercased())/hard"
            let ini = resources.appendingPathComponent("Original Disc Data/data/\(path)/game.ini")
            var scenes = [String:[Int]](), group = ""
            for row in try String(contentsOf:ini,encoding:.ascii).lowercased().split(whereSeparator:{ $0.isNewline }) {
                let line = row.trimmingCharacters(in:.whitespaces)
                if line.hasPrefix("[") { group = String(line.dropFirst().dropLast()); continue }
                let parts = line.components(separatedBy:"=")
                if parts.count == 2 { scenes[group+"."+parts[0]] = parts[1].split(separator:",").compactMap { Int($0) } }
            }
            section = topic
            show("TForm_\(topic)Menu")
            activate(root.find("DIBBS_Hard")!)
            var score = 0, seen = Set<Int>()
            for round in 0..<10 {
                let page = gameOrder[round]+1
                let name = "\(topic)-\(page)"
                func check(_ ok:Bool,_ what:String) throws {
                    if !ok { throw NSError(domain:"SceneCheck",code:page,userInfo:[NSLocalizedDescriptionKey:name+" "+what]) }
                }
                try check(seen.insert(page).inserted && gameQuestion == round && !gameBusy,"question")
                let bg = lists["DIBVIL_General"]?.first as? [String:Any]
                try check(bg?["source"] as? String == path+"/screens/bg\(page).png","background")
                try exportSnapshot(to:folder.appendingPathComponent(name+".png").path)
                var nodes = [Element]()
                for index in 1...8 {
                    let node = root.find("DIBBS_\(index)")!
                    guard let info = scenes["screen\(page).button\(index)"] else {
                        try check(!node.visible,"unused button \(index)")
                        continue
                    }
                    try check(node.visible && Int(node.number("Tag")) == index && info.count == 3 &&
                              node.number("Left") == Double(info[0]) && node.number("Top") == Double(info[1]) &&
                              gameChoices[index-1] == info[2],"button \(index) mapping")
                    guard let rect = hitRegions.first(where:{ $0.0 === node })?.1 else { throw NSError(domain:name+".hit",code:index) }
                    for delta in [NSPoint.zero,NSPoint(x:8,y:0),NSPoint(x:-8,y:0),NSPoint(x:0,y:8),NSPoint(x:0,y:-8)] {
                        let point = NSPoint(x:rect.midX+delta.x,y:rect.midY+delta.y)
                        let hit = hitRegions.reversed().first { $0.1.contains(point) && canActivate($0.0) }?.0
                        try check(hit === node,"covered button \(index)")
                    }
                    nodes.append(node); buttons += 1
                }
                try check(nodes.count == gameChoices.count && gameChoices.contains(gameAnswer),"choices")
                let target = gameAnswer
                gameTesting = false
                sayGameQuestion()
                try check(audio?.url?.lastPathComponent == "f\(hardPrefix)\(target).aif","question recording")
                stopCourseAudio(); gameTesting = true
                for (slot,node) in nodes.enumerated() where gameChoices[slot] != target {
                    activate(node); score = max(0,score-2); retries += 1
                    try check(gameAnswer == target && gameQuestion == round && !gameBusy && gameScore == score,"retry")
                }
                activate(nodes[gameChoices.firstIndex(of:target)!]); score += 5
                try check(gameScore == score && gameQuestion == round+1 && gameShowingResult == (round == 9),"advance")
            }
        }
        try checkShuffledSceneItems(in:folder)
        print("30 scenes, \(buttons) button mappings, \(buttons*5) hit points and \(retries) retries checked")
    }
}

extension CourseView {
    func checkShuffledSceneItems(in folder:URL) throws {
        guard diagnosticLaunch, playbackVolume == 0 else { throw NSError(domain:"Muted test required",code:1) }
        gameTesting = true
        defer { stopCourseAudio(); gameTesting = false; gameGeneration += 1 }
        for (topic,prefix) in [("Food","fd"),("Body","fg"),("Shopping","sh")] {
            section = topic
            show("TForm_"+topic+"Menu")
            activate(root.find("DIBBS_Easy")!)
            if topic == "Body" {
                guard let spark = root.find("DIBIS_Spark"), spark.number("NumImagesY") == 2 else {
                    throw NSError(domain:"Body spark strip",code:1)
                }
                startBodySpark(spark)
                for frame in [0,1,0,1] {
                    let deadline = Date().addingTimeInterval(0.4)
                    while spark.number("ImageIndex") != Double(frame), Date() < deadline {
                        RunLoop.current.run(until: Date().addingTimeInterval(0.01))
                    }
                    guard spark.visible, spark.number("ImageIndex") == Double(frame) else {
                        throw NSError(domain:"Body spark frame",code:frame)
                    }
                }
                spark.properties["Visible"] = false
                RunLoop.current.run(until: Date().addingTimeInterval(0.15))
                guard spark.number("ImageIndex") == 1 else { throw NSError(domain:"Body spark exit",code:1) }
                print("Body spark 0/1/0/1 and stop passed")
                let frank = root.find("EtCM_Frank")!
                var completed = false
                gameTesting = false
                playBodyMovie(frank) { completed = true }
                guard let track = audio, track.volume == 0, track.isPlaying, frank.visible,
                      track.url?.lastPathComponent == "body-frank.wav",
                      frankFrameCount == 91, frankFPS == 15,
                      abs(track.duration - Double(frankFrameCount)/frankFPS) < 0.001 else {
                    throw NSError(domain:"Body movie soundtrack",code:1)
                }
                let end = Date().addingTimeInterval(track.duration+2)
                while !completed && Date() < end {
                    RunLoop.current.run(until: Date().addingTimeInterval(0.02))
                }
                gameTesting = true
                guard completed, !frank.visible, frankStarted == nil else {
                    throw NSError(domain:"Body movie completion",code:1)
                }
                print("Body movie muted playback and completion",track.duration)
            }
            var seen = Set<Int>()
            for round in 1...10 {
                let name = topic+"-Easy-"+String(round)
                guard gameQuestion == round-1, !gameBusy, seen.insert(gameAnswer).inserted,
                      Set(gameChoices).count == 4 else { throw NSError(domain:name,code:round) }
                try exportSnapshot(to:folder.appendingPathComponent(name+".png").path)
                var items = [[Int]]()
                var correct: Element?
                for (slot,id) in gameChoices.enumerated() {
                    let node = root.find("DIBI_Item"+String(slot+1))!
                    guard let rect = hitRegions.first(where:{ $0.0 === node })?.1,
                          Int(node.number("Tag")) == slot+1 else { throw NSError(domain:name+" item",code:id) }
                    let mid = NSPoint(x:rect.midX,y:rect.midY)
                    guard hitRegions.reversed().first(where:{ $0.1.contains(mid) && canActivate($0.0) })?.0 === node
                    else { throw NSError(domain:name+" covered",code:id) }
                    items.append([id,Int(rect.minX),Int(rect.minY),Int(rect.width),Int(rect.height)])
                    if id == gameAnswer { correct = node }
                    if topic == "Food" {
                        let button = root.find("DIBBS_Button"+String(1+Int((rect.minX-115)/223)))!
                        guard Int(button.number("Tag")) == slot+1 else { throw NSError(domain:name+" button",code:id) }
                    }
                }
                gameTesting = false
                switch topic {
                case "Food": sayEasyQuestion()
                case "Body": sayBodyEasyQuestion()
                default: sayShoppingEasyQuestion()
                }
                guard let correct, let player = audio, player.volume == 0, player.isPlaying,
                      player.url?.lastPathComponent == easyVoice+prefix+String(gameAnswer)+".aif"
                else { throw NSError(domain:name+" prompt",code:gameAnswer) }
                stopCourseAudio(); gameTesting = true
                try JSONEncoder().encode(items+[[gameAnswer]]).write(to:folder.appendingPathComponent(name+".json"))
                activate(correct)
                guard gameScore == round*5 else { throw NSError(domain:name+" points",code:gameScore) }
            }
            for i in 1...4 {
                guard let tile = root.find("DIBI_Item\(i)"), !tile.visible else {
                    throw NSError(domain:topic+" item remained in finale",code:i)
                }
                if topic == "Food" || topic == "Body" {
                    let x = topic == "Food" ? 115+(i-1)*223 : 312+(i-1)*100
                    guard tile.number("Left") == Double(x), tile.number("Top") == (topic == "Food" ? 174 : 119) else {
                        throw NSError(domain:topic+" finale item position",code:i)
                    }
                }
            }
            print(topic,"40 shuffled items and 10 prompts passed")
        }
    }
}
