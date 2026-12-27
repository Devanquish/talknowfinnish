import Foundation

enum LearnerStore {
    static func normalizedWeights(_ stored:[String:Int]) -> [Int:Int] {
        var result:[Int:Int] = [:]
        for (key,value) in stored {
            guard let id = Int(key), id >= 0, String(id) == key else { continue }
            result[id] = min(800,max(1,value))
        }
        return result
    }
    static func load(_ url:URL) throws -> [LearnerProfile] {
        let data:Data
        do { data = try Data(contentsOf:url) }
        catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileReadNoSuchFileError { return [] }
        var profiles = try JSONDecoder().decode([LearnerProfile].self,from:data)
        // fb5edf1 used the bare form names exclusively for Words. Later builds
        // share those forms with Phrases. A newer result (even zero) wins.
        for i in profiles.indices {
            for old in ["TForm_WordsEasy", "TForm_WordsHard"] {
                if let score = profiles[i].bestScores.removeValue(forKey:old),
                   profiles[i].bestScores[old+"-Words"] == nil {
                    profiles[i].bestScores[old+"-Words"] = score
                }
            }
        }
        return profiles
    }
    static func save(_ profiles:[LearnerProfile],to url:URL) throws {
        // A damaged or unreadable store must never be mistaken for no learners.
        _ = try load(url)
        let data = try JSONEncoder().encode(profiles)
        try FileManager.default.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true)
        try data.write(to:url,options:.atomic)
    }
    static func runChecks(in folder:URL) throws {
        let weights = normalizedWeights(["1":Int.min,"01":100,"2":Int.max,"-1":50,"bad":100])
        guard weights == [1:1,2:800] else { throw NSError(domain:"LearnerStoreCheck",code:6) }
        let url = folder.appendingPathComponent("learners.json")
        guard try load(url).isEmpty else { throw NSError(domain:"LearnerStoreCheck",code:1) }
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        let legacy = Data(#"[{"id":"old","name":"Äiti","createdAt":1,"lastUsed":2,"sessions":3,"bestScores":{"TForm_WordsEasy":45,"TForm_WordsHard":50}},{"id":"mixed","name":"Иван","createdAt":3,"lastUsed":4,"sessions":5,"bestScores":{"TForm_WordsEasy":40,"TForm_WordsEasy-Words":0,"TForm_WordsEasy-Phrases":25,"TForm_QuizHard-1":80}}]"#.utf8)
        try legacy.write(to:url)
        let migrated = try load(url)
        guard migrated.count == 2, migrated[0].total == 95, migrated[1].total == 105,
              migrated[0].bestScores == ["TForm_WordsEasy-Words":45,"TForm_WordsHard-Words":50],
              migrated[1].bestScores == ["TForm_WordsEasy-Words":0,"TForm_WordsEasy-Phrases":25,"TForm_QuizHard-1":80],
              try Data(contentsOf:url) == legacy else { throw NSError(domain:"LegacyWords",code:1) }
        try save(migrated,to:url)
        guard try load(url).map({$0.bestScores}) == migrated.map({$0.bestScores}) else {
            throw NSError(domain:"LegacyWords",code:2)
        }
        print("Legacy Words and mixed score migration passed")
        let now = Date()
        let profile = LearnerProfile(id:"store-test",name:"Тест äö",createdAt:now,lastUsed:now,sessions:2,bestScores:["TForm_FoodEasy":45])
        try save([profile],to:url)
        let loaded = try load(url)
        guard loaded.count == 1, loaded[0].name == profile.name, loaded[0].total == 45 else {
            throw NSError(domain:"LearnerStoreCheck",code:2)
        }
        let corrupt = Data("{truncated".utf8)
        try corrupt.write(to:url)
        do { _ = try load(url); throw NSError(domain:"LearnerStoreCheck",code:3) }
        catch where (error as NSError).domain != "LearnerStoreCheck" { }
        do { try save([],to:url); throw NSError(domain:"LearnerStoreCheck",code:4) }
        catch where (error as NSError).domain != "LearnerStoreCheck" { }
        guard try Data(contentsOf:url) == corrupt else { throw NSError(domain:"LearnerStoreCheck",code:5) }
        print("Learner-store checks passed: missing file, Unicode/score roundtrip, corrupt load rejected and original bytes preserved.")
    }
}

extension CourseView {
    func checkProfileRestart(reopening:Bool) throws {
        guard diagnosticLaunch, playbackVolume == 0 else { throw NSError(domain:"ProfileRestart",code:1) }
        if reopening {
            guard screen == "TForm_StartNew", learnerProfiles.count == 15,
                  currentLearner?.name == "Äiti 2", currentLearner?.sessions == 3,
                  currentLearner?.total == 20,
                  currentLearner?.adaptiveWeights?["Words"]?["7"] == 275 else {
                throw NSError(domain:"ReopenedProfile",code:2)
            }
            show("TForm_Records")
            guard recordOrder == Array((0..<15).reversed()), recordSelectedIndex == 2,
                  recordsOffset == 3, root.find("Label_Name")?.string("Caption") == "Äiti 2" else {
                throw NSError(domain:"ReopenedRecords",code:3)
            }
            lastClickPoint = CGPoint(x:240,y:254)
            guard let list = root.find("DIBI_List") else { throw NSError(domain:"RecordsList",code:4) }
            activate(list)
            guard recordSelectedIndex == 11, currentLearner?.name == "Äiti 2",
                  root.find("Label_Name")?.string("Caption") == "Äiti 11" else {
                throw NSError(domain:"RecordsSelection",code:5)
            }
            selectLearner(11)
            return
        }
        let now = Date()
        learnerProfiles = (0..<15).map { index in
            LearnerProfile(id:UUID().uuidString,name:"Äiti \(index)",createdAt:now,lastUsed:now,sessions:2,
                bestScores:["TForm_WordsEasy":index*5,"TForm_FoodHard":index*5,"TForm_BodyPractice":0],
                adaptiveWeights:["Words":["7":275]])
        }
        selectLearner(2)
        guard coursePreferences.synchronize(), let binary = Bundle.main.executableURL else {
            throw NSError(domain:"ProfilePersistence",code:6)
        }
        let upgrade = CommandLine.arguments.contains("--profile-upgrade-test")
        defer {
            coursePreferences.removePersistentDomain(forName:"EuroTalkDiagnostic."+diagnosticID.uuidString)
            try? FileManager.default.removeItem(at:diagnosticDirectory)
        }
        let child = Process()
        if upgrade {
            // The installed release reads the fixture and switches to learner 11.
            guard let path = ProcessInfo.processInfo.environment["EUROTALK_PREVIOUS_APP"] else {
                throw NSError(domain:"MissingPreviousApp",code:9)
            }
            child.executableURL = URL(fileURLWithPath:path).appendingPathComponent("Contents/MacOS/EuroTalk")
        } else { child.executableURL = binary }
        child.arguments = ["--profile-reopen-test"]
        child.environment = ProcessInfo.processInfo.environment.merging(["EUROTALK_REOPEN_ID":diagnosticID.uuidString]) { _,new in new }
        try child.run()
        child.waitUntilExit()
        guard child.terminationStatus == 0 else { throw NSError(domain:"ProfileReopenProcess",code:7) }
        if upgrade {
            let next = Process()
            next.executableURL = binary
            next.arguments = ["--profile-updated-test"]
            next.environment = child.environment
            try next.run()
            next.waitUntilExit()
            guard next.terminationStatus == 0 else { throw NSError(domain:"ProfileUpgrade",code:10) }
        }
        let stored = try LearnerStore.load(learnerStoreURL)
        guard stored.count == 15, stored[2].sessions == 3, stored[11].sessions == 3,
              stored.enumerated().allSatisfy({ $0.element.total == $0.offset*10 }) else {
            throw NSError(domain:"ProfileAfterReopen",code:8)
        }
        print("Profile restart passed across two processes with 15 ranked learners and a session change.")
    }
}
