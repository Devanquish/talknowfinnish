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
                activate(correct)
                guard gameScore == round*5 else { throw NSError(domain:"Number score "+name,code:gameScore) }
            }
        }
        print("Numbers: 20 prompts, 240 choices, 2160 hit probes")
    }
}
