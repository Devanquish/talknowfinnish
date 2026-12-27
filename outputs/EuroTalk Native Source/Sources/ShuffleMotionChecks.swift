import AppKit

extension CourseView {
    func checkShuffleMotion() throws {
        defer { stopCourseAudio(); gameGeneration += 1; gameTesting = false }
        for topic in ["Food","Countries"] {
            func check(_ ok:Bool, _ message:String) throws {
                if !ok { throw NSError(domain:"Shuffle",code:1,userInfo:[NSLocalizedDescriptionKey:topic+" "+message]) }
            }
            let flags = topic == "Countries"
            let homes: [Double] = flags ? [138,342,546,750] : [115,338,561,784]
            let name = flags ? "DIBI_Flag" : "DIBI_Item"
            gameTesting = true
            section = topic
            show("TForm_"+topic+"Easy")
            gameGeneration += 1
            let pictures = (1...4).compactMap { root.find(name+String($0)) }
            let buttons = (1...4).compactMap { root.find("DIBBS_Button"+String($0)) }
            try check(pictures.count == 4 && buttons.count == 4 && playbackVolume == 0,"fixture")
            let layers = root.find("DIBImageContainer1")?.children.map { $0.name }.filter {
                $0.hasPrefix(name) || $0.hasPrefix("DIBBS_Button") || ["DIBI_Map","DIBI_Screen"].contains($0)
            }
            let items = pictures.map { $0.name }, controls = buttons.map { $0.name }
            try check(layers == (flags ? items+controls+["DIBI_Screen","DIBI_Map"] : controls+items),"Windows layer order")
            let map = root.find("DIBI_Map")
            let shade = root.find("DIBI_Screen")
            for i in 0..<4 { pictures[i].properties["Left"] = homes[i] }
            map?.properties["Visible"] = false
            shade?.properties["OffsetY"] = 235
            gameBusy = true
            // The real game displays all four choices before starting motion.
            needsDisplay = true
            RunLoop.current.run(until:Date().addingTimeInterval(0.5))
            gameTesting = false
            let order = [3,2,1,0]
            let start = ProcessInfo.processInfo.systemUptime
            var arrival = 0.0
            let arrived = { arrival = ProcessInfo.processInfo.systemUptime - start }
            if flags { lowerCountryScreen(destinations:order,onArrival:arrived) } else { shuffleEasyItems(destinations:order,onArrival:arrived) }
            var interior = false, landed = false
            while gameBusy && ProcessInfo.processInfo.systemUptime - start < 3 {
                RunLoop.current.run(until:Date().addingTimeInterval(0.005))
                let t = (pictures[0].number("Left")-homes[0])/(homes[3]-homes[0])
                if t > 0 && t < 1 { interior = true }
                for i in 0..<4 {
                    let x = homes[i]+(homes[order[i]]-homes[i])*t
                    try check(abs(pictures[i].number("Left")-x) < 1 && buttons[order[i]].number("Tag") == Double(i+1),"position or button")
                }
                if flags && gameBusy {
                    let offset = shade?.number("OffsetY") ?? -1
                    try check(map?.visible == false && abs(t-min(1,2*(1-offset/235))) < 0.01,"map or shade timing")
                    if t == 1 && offset > 0 { landed = true }
                }
            }
            let elapsed = ProcessInfo.processInfo.systemUptime-start
            try check(!gameBusy && interior && elapsed >= (flags ? 0.49 : 0.24) && elapsed < (flags ? 0.8 : 0.55),"duration or intermediate frame \(elapsed)")
            try check(!flags || (landed && map?.visible == true && shade?.number("OffsetY") == 0),"map reveal")
            try check(audio?.isPlaying == true && audio?.volume == 0,"muted prompt")
            let target = flags ? 0.5 : 0.25
            print(topic,"motion",arrival,"prompt and run loop",elapsed-arrival)
            try check(arrival >= target && arrival < target+0.08,"motion duration \(arrival)")
            stopCourseAudio()
        }
    }
}
