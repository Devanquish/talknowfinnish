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
        print("30 scenes, \(buttons) button mappings, \(buttons*5) hit points and \(retries) retries checked")
    }
}
