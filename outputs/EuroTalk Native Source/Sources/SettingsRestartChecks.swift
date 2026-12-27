import AppKit

extension CourseView {
    func checkSettingsRestart(reopening:Bool) throws {
        let steps: [(Int,Int,Int,Int)] = [(2,2,7,150),(1,2,1,0),(1,1,7,37),(2,1,1,75),(2,2,7,150)]
        func check(_ condition:Bool, _ message:String) throws {
            if !condition { throw NSError(domain:"SettingsRestart",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        try check(diagnosticLaunch && playbackVolume == 0, "Settings check requires muted diagnostics")
        if !reopening {
            guard let binary = Bundle.main.executableURL else { throw NSError(domain:"SettingsRestart",code:2) }
            let id = UUID().uuidString
            defer { coursePreferences.removePersistentDomain(forName:"EuroTalkDiagnostic."+id) }
            for index in steps.indices {
                let child = Process()
                child.executableURL = binary
                child.arguments = ["--settings-reopen-test"]
                var env = ProcessInfo.processInfo.environment
                env["EUROTALK_REOPEN_ID"] = id
                env["EUROTALK_SETTINGS_STEP"] = String(index)
                child.environment = env
                try child.run()
                child.waitUntilExit()
                try check(child.terminationStatus == 0, "Restart failed at step \(index)")
            }
            print("Settings persisted across four process restarts")
            return
        }
        guard let index = ProcessInfo.processInfo.environment["EUROTALK_SETTINGS_STEP"].flatMap(Int.init),
              steps.indices.contains(index) else { throw NSError(domain:"SettingsRestart",code:3) }
        let (male,female,language,volume) = steps[index]
        try check(selectedMaleActor == male && selectedFemaleActor == female && selectedSourceLanguage == language &&
                  abs(courseVolume-Float(volume)/150) < 0.0001,
                  "Step \(index) restored \(selectedMaleActor), \(selectedFemaleActor), \(selectedSourceLanguage), \(courseVolume)")
        func press(_ name:String) throws {
            guard let node = root.find(name), canActivate(node) else { throw NSError(domain:name,code:4) }
            activate(node)
        }
        show("TForm_Menu")
        try press("DIBBS_Actor")
        try check(root.find("DIBI_Slider")?.number("Left") == Double(427+volume), "Slider after restart")
        for (side,voice,number) in [("L","m",male),("R","f",female)] {
            try check(root.find("DIBI_\(side)Pic\(number)")?.visible == true &&
                      root.find("DIBI_\(side)Pic\(3-number)")?.visible == false &&
                      actors[voice]?.folder.lastPathComponent == voice+String(number), "Reopened portrait "+side)
        }
        print("Restored m\(male) f\(female) language \(language) volume \(volume)/150")
        guard index+1 < steps.count else { return }
        let (m,f,l,v) = steps[index+1]
        try press("DIBI_LThumb\(m)")
        try press("DIBI_RThumb\(f)")
        updateVolumeSlider(Float(v)/150)
        try press("DIBBS_Exit")
        try press("DIBBS_Language")
        try check(installedSourceIDs.contains(l), "Missing test language")
        selectSourceLanguage(l)
        try press("DIBBS_Exit")
    }
}
