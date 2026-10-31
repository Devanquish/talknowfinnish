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
        return try JSONDecoder().decode([LearnerProfile].self,from:data)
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
