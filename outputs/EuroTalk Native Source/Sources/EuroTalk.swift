import AppKit
import AVFoundation

// Original four-frame strips: normal, disabled, pressed, mouse-over.
enum OriginalButtonStrip {
    // flip1...9 and Food Easy button.png have a transparent column between
    // cells, with no trailing separator. Packed strips use the cell width.
    static func horizontalStride(width: Int, columns: Int) -> Int {
        let cell = width / columns
        return columns > 1 && width % columns == columns - 1 ? cell + 1 : cell
    }

    static func frame(enabled:Bool, pressed:Bool, hovered:Bool) -> Int {
        !enabled ? 1 : (pressed ? 2 : (hovered ? 3 : 0))
    }
}

// Diagnostic launches must never overwrite the learner's actor/profile choices.
let diagnosticLaunch = CommandLine.arguments.contains { $0 == "--snapshot" || $0.hasSuffix("-test") }
// Only the restart check shares an isolated store with a second process.
let diagnosticID = (CommandLine.arguments.contains("--journey-first-test") || CommandLine.arguments.contains("--journey-reopen-test") || CommandLine.arguments.contains("--narration-reopen-test") || CommandLine.arguments.contains("--profile-updated-test") || CommandLine.arguments.contains("--profile-reopen-test") || CommandLine.arguments.contains("--settings-reopen-test")
    ? ProcessInfo.processInfo.environment["EUROTALK_REOPEN_ID"].flatMap(UUID.init(uuidString:))
    : nil) ?? UUID()
let diagnosticDirectory = FileManager.default.temporaryDirectory.appendingPathComponent("EuroTalkDiagnostic-" + diagnosticID.uuidString, isDirectory:true)
let coursePreferences: UserDefaults = diagnosticLaunch
    ? UserDefaults(suiteName:"EuroTalkDiagnostic." + diagnosticID.uuidString)!
    : UserDefaults.standard

// Native view model for the original Delphi forms. Coordinates are preserved in
// the original 1024 × 768 top-left coordinate system. No Windows runtime is used.
final class Element {
    let name: String
    let kind: String
    var properties: [String: Any]
    var children: [Element]
    init(_ raw: [String: Any]) {
        name = raw["name"] as? String ?? ""
        kind = raw["className"] as? String ?? ""
        properties = raw["properties"] as? [String: Any] ?? [:]
        children = (raw["children"] as? [[String: Any]] ?? []).map(Element.init)
    }
    // 004a70a4 and 004a714b interpolate two frames over a 100 ms loop.
    var cycleStart: TimeInterval?
    func cycleFrame(at now: TimeInterval) -> Int? {
        guard let start = cycleStart, visible else { return nil }
        return Int(max(0, now - start) * 20) % 2
    }
    func beginCycle() {
        properties["Visible"] = true
        cycleStart = ProcessInfo.processInfo.systemUptime
    }
    func endCycle() {
        cycleStart = nil
        properties["Visible"] = false
    }
    func number(_ key: String, _ fallback: Double = 0) -> Double { (properties[key] as? NSNumber)?.doubleValue ?? fallback }
    func string(_ key: String) -> String { properties[key] as? String ?? "" }
    var visible: Bool { properties["Visible"] as? Bool ?? true }
    var enabled: Bool { properties["Enabled"] as? Bool ?? true }
    func find(_ target: String) -> Element? {
        if name == target { return self }
        for child in children { if let found = child.find(target) { return found } }
        return nil
    }
}

// Plays original movie frames with the recovered SuperTalk cue semantics.
// Decoding at build time avoids depending on obsolete Sorenson QuickTime codecs.
final class ActorFrames {
    let folder: URL
    let count: Int
    let fps: Double
    let cues: [String: [Double]]
    let cache = NSCache<NSNumber, NSImage>()
    private weak var speechPlayer: AVAudioPlayer?
    var mode = "Idle"
    var start = 0.0
    var end = 0.0
    var began = ProcessInfo.processInfo.systemUptime
    init(folder: URL, metadata: [String: Any]) {
        self.folder = folder; count = metadata["count"] as? Int ?? 0
        fps = max(1, metadata["fps"] as? Double ?? 25)
        cues = metadata["cues"] as? [String: [Double]] ?? [:]
        cache.countLimit = 24; set("Idle")
    }
    func set(_ mode: String, duration: Double = 0, player: AVAudioPlayer? = nil) {
        speechPlayer = mode == "Speak" ? player : nil
        guard let cue = cues[mode], cue.count == 2 else { return }
        self.mode = mode; start = cue[0]; end = cue[1]
        // 004e7c89 selects end alignment. 004e4a97–004e4ab6 retains
        // the cue start in EDX when the sound spans the entire cue.
        if mode == "Speak" { start = max(cue[0], end - duration) }
        began = ProcessInfo.processInfo.systemUptime
    }
    func frameIndex(elapsed: Double) -> Int {
        let length = max(0.04, end - start)
        var offset = max(0, elapsed)
        if mode == "Idle" {
            offset = offset.truncatingRemainder(dividingBy: length * 2)
            if offset > length { offset = length * 2 - offset }
        } else { offset = min(offset, length) }
        return min(count - 1, max(0, Int((start + offset) * fps)))
    }
    var currentFrameIndex: Int {
        // Only speech follows the audio clock. Yes/No may outlast the recording.
        if let player = speechPlayer {
            // Pauses and interruptions retain the audio position. The finish
            // delegate ends the speech animation, not a change in isPlaying.
            return frameIndex(elapsed: player.currentTime)
        }
        return frameIndex(elapsed: ProcessInfo.processInfo.systemUptime - began)
    }
    var frameProbe: ((Int) -> Void)?
    func image() -> NSImage? {
        let index = currentFrameIndex
        frameProbe?(index)
        if let image = cache.object(forKey: NSNumber(value: index)) { return image }
        guard let image = NSImage(contentsOf: folder.appendingPathComponent(String(format: "%04d.png", index))) else { return nil }
        cache.setObject(image, forKey: NSNumber(value: index)); return image
    }
}

final class CourseButtonAccessibility: NSAccessibilityElement {
    weak var course: CourseView?
    var node: Element!
    override func accessibilityPerformPress() -> Bool {
        guard let course = course, let node = node, course.canActivate(node) else { return false }
        course.activate(node); return true
    }
}

final class CourseView: NSView, AVAudioPlayerDelegate, AVAudioRecorderDelegate, NSTextFieldDelegate {
    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    let resources: URL
    let introEffect: MenuEffect
    var forms: [String: [String: Any]]
    var root: Element!
    var screen = "TForm_Menu"
    var lists: [String: [Any]] = [:]
    var images: [String: NSImage] = [:]
    var languagePixelOffset = 0
    var languageMotionSerial = 0
    var languageScrollRow = 0
    var languageScrollDirection = 0
    var languageScrollSerial = 0
    var selectedSourceLanguage = coursePreferences.integer(forKey:"SourceLanguageID") == 0 ? 7 : coursePreferences.integer(forKey:"SourceLanguageID")
    var sourceLanguageFiles: [String:URL] = [:]
    var hovered: String? {
        didSet {
            guard screen == "TForm_BodyPractice", oldValue != hovered else { return }
            // 00514390 / 005143b0 preview the pointed tag and restore the
            // selected part on leave, without changing audio or selection.
            let button = hovered.flatMap { root.find($0) }
            let preview = button?.string("OnMouseEnter") == "DIBButtonStripMouseEnter"
            let selected = oldValue?.hasPrefix("DIBButtonStrip") == true
            if preview || selected {
                displayBodyPart(preview ? Int(button?.number("Tag") ?? 0) : practiceSelectedID)
            }
        }
    }
    var pressed: String?
    var hitRegions: [(Element, NSRect)] = []
    var accessibilityButtons: [String: CourseButtonAccessibility] = [:]
    var tracking: NSTrackingArea?
    var section = "Words"
    var pendingNotice: String?
    // Diagnostics exercise real playback and callbacks without changing system or learner volume.
    var playbackVolume: Float { diagnosticLaunch ? 0 : courseVolume }
    var courseVolume: Float = coursePreferences.object(forKey:"EuroTalkVolume") as? Float ?? 1
    var volumeGrabOffset: CGFloat?
    var food: [String: [String: Any]] = [:]
    var pageStart = 1
    var selectedFood = 0
    var audio: AVAudioPlayer?
    var audioQueue: [String] = []
    var sequential = false { didSet { root?.find("DIBButton_Seq")?.properties["IndexMain.DIBIndex"] = sequential ? 5 : 3; needsDisplay = true } }
    var actors: [String: ActorFrames] = [:]
    // Version 0.4 used the human performer (male2).
    var selectedMaleActor = 2
    var selectedFemaleActor = 2
    var animationTimer: Timer?
    var speakingVoice: String?
    var audioGeneration = 0
    var audioCompletion: (() -> Void)?
    var easyAssets: [String: [String: Any]] = [:]
    var coloursEasyAssets: [String: [String: Any]] = [:]
    var coloursHardAssets: [String: [String: Any]] = [:]
    var coloursWeights: [Int:Int] = [:]
    var wordsWeights: [Int:Int] = [:]
    var phraseWeights: [Int:Int] = [:]
    var countriesEasyAssets: [String:[String:Any]] = [:]
    var countryPins: [String:[Int]] = [:]
    var countriesWeights: [Int:Int] = [:]
    var numberWeights: [Int:Int] = [:]
    var timeWeights: [Int:Int] = [:]
    var numberPrizeHomes: [[Double]] = []
    var numbersEasyAssets: [String:[String:Any]] = [:]
    var numberChips: [Element] = []
    var menuWipe: (image:NSImage, start:TimeInterval, effect:MenuEffect)?
    var gameBlendImage: NSImage?
    var gameBlendProgress = 1.0
    var bodyEasyAssets: [String:[String:Any]] = [:]
    var bodyWeights: [Int:Int] = [:]
    var shoppingWeights: [Int:Int] = [:]
    var shoppingEasyAssets: [String:[String:Any]] = [:]
    var frankStarted: TimeInterval?
    var frankFrameCount = 0
    var frankFPS = 25.0
    var globeFPS = 25.0
    var globeTimer: Timer?
    var globeCues: [String:[Double]] = [:]
    var globeFrameCount = 0
    var globeStarted: TimeInterval?
    var globeCue: [Double]?
    var globePosition = 0.0
    var globeSerial = 0
    var practice: [String:[String:Any]] = [:]
    var practiceTables: [String:[Int]] = [:]
    var practiceIndex = -1
    var practiceStart = 0
    var practiceScrollDirection = 0
    var practiceScrollSerial = 0
    var practiceMotionSerial = 0
    var practiceShift: CGFloat = 0
    var practiceHour = 1
    var practiceClockMinutes = 0
    var practiceClockSerial = 0
    var timePracticeFlashPhase = 0
    var timePracticeFlashVisible = true
    var timePracticeFlashNext = 0.0
    var practiceRecorder: AVAudioRecorder?
    var practiceRecordingTransaction: RecordingTransaction?
    var practicePlayer: AVAudioPlayer?
    var practiceCaptureGeneration = 0
    var helpPanel: NSPanel?
    var afterHelpClosed: (() -> Void)?
    var gameFinaleFinished = false
    var easyVoice = "m"
    var easyCollected: [Int] = []
    var hardScreens: [[String: Any]] = []
    var foodHardScreens: [[String: Any]] = []
    var bodyHardScreens: [[String: Any]] = []
    var shoppingHardScreens: [[String: Any]] = []
    var gameOrder: [Int] = []
    var gameQuestion = 0
    var gameScore = 0
    var gameChoices: [Int] = []
    var gameAnswer = 0
    var lessonRandom = LessonRandom.questions()
    let effectRandom = LessonRandom.effects()
    var gameAsked = Set<Int>()
    var gameQuitRequested = false
    var gameShowingResult = false
    var gameBusy = false
    var gameGeneration = 0
    var gameTesting = false
    var checkingFullScore = false
    var scoreAnimationStart: TimeInterval?
    var firstAttempt = true
    var weights: [Int: Int] = [:]
    var quizCategory = 0
    // TForm_QuizMenu starts focused on Hard (0050f473) and swaps the two
    // illuminated panels when the pointer crosses the centre line.
    var quizMenuSide = 1
    var quizMenuNext = 0.0
    var quizMenuMotion: (start: Double, choice: Int, reverse: Bool)?
    var quizCatalog: [String: [String: [String: Any]]] = [:]
    var quizPool: [QuizCard] = []
    var quizCards: [QuizCard] = []
    var quizRemaining = Set<Int>()
    var quizTargetSlot = 0
    var quizSpreadSize = 2
    var quizQuitRequested = false
    var quizShowingResult = false
    var quizHard = false
    // Quiz Hard starts as a memory game.  The EXE enables its timed phase
    // only after the six-card spread has been completed.
    var quizTimedMode = false
    var quizTimerSerial = 0
    var quizAnswerClock = QuizAnswerClock()
    var quizClockTesting = false
    var quizAdaptiveWeights: [Int: [Int: Int]] = [:]
    var quizAttemptRecorded = false
    var gameHasAnswered = false
    var quizDealProbe: ((Int,Bool) -> Void)?
    var quizCoverAngle: Double = 0
    var quizPreviewClock = QuizAnswerClock()
    var quizPreviewCounting = false
    var quizClockHasStarted = false
    var learnerProfiles: [LearnerProfile] = []
    var learnerStoreWritable = true
    var currentProfileID: String?
    var recordsOffset = 0
    var recordOrder: [Int] = []
    var recordSelectedIndex = 0
    var recordsScrollDirection = 0
    var recordsMotion: (origin: Int, start: Double, milliseconds: Int)?
    var lastClickPoint = NSPoint.zero
    var speakCatalog: [String: [String: Any]] = [:]
    var speakItems: [Int] = []
    var speakIndex = 0
    var speakVoice = "m"
    var speakComparing = false
    var speakBusy = false
    var speakGeneration = 0
    var speakRecorder: AVAudioRecorder?
    var speakRecordingTransaction: RecordingTransaction?
    var speakPlayer: AVAudioPlayer?
    var speakRemaining: [Int] = []
    var speakStripPosition: Double?
    var speakCompletion: ((Bool) -> Void)?
    var speakCaptureDuration: TimeInterval = 0
    var finishSpeakCapture: (() -> Void)?
    var languageReturnScreen = "TForm_Menu"
    var audioExporting = false
    var audioExportProgress = 0.0
    var speakEnteredRecord = false
    var speakRecordingPass = false
    var speakHasRecordingPass = false
    var audioExportCancellation: AudioExportCancellation?
    var audioExportBackdrop: Element?
    var audioExportBackdropLists: [String: [Any]] = [:]
    var nameEntry: NSTextField?
    var nameListOffset = 0
    var nameSelectedIndex: Int?
    var typeNameFromRecords = false
    var startDocument: NSScrollView?
    // Award has its own original state list and runs outside a game form.
    // Keep its sound/animation lifetime separate from spoken course audio.
    var awardAnimationSerial = 0
    var awardScalePlayer: AVAudioPlayer?
    var awardEffectPlayer: AVAudioPlayer?
    // TForm_Menu has an unobtrusive idle loop in the original: after five
    // seconds, all ten section tiles flip through their strip frames, pause,
    // then return.  It is cancelled as soon as the pointer moves.
    var menuIdleNext = 0.0
    var menuIdleAnimationStarted: Double?
    var menuIdleReturning = false
    var newUserArrowFrame = 0
    var newUserArrowNext = 0.0

    let sections = ["Words", "Food", "Colours", "Phrases", "Body", "Numbers", "Time", "Shopping", "Countries", "Quiz"]
    var onScreenChanged: ((String) -> Void)?
    var canvasScale: CGFloat { min(bounds.width / 1024, bounds.height / 768) }
    var origin: NSPoint { NSPoint(x: (bounds.width - 1024 * canvasScale) / 2, y: (bounds.height - 768 * canvasScale) / 2) }

    init(resources: URL) throws {
        self.resources = resources
        let config = resources.appendingPathComponent("Original Disc Data/Config.txt")
        let bytesConfig = (try? Data(contentsOf:config)) ?? Data()
        self.introEffect = MenuEffect.introEffect(config:String(decoding:bytesConfig,as:UTF8.self))
        let bytes = try Data(contentsOf: resources.appendingPathComponent("forms.json"))
        guard let decoded = try JSONSerialization.jsonObject(with: bytes) as? [String: [String: Any]] else {
            throw NSError(domain: "EuroTalk", code: 1, userInfo: [NSLocalizedDescriptionKey: "Не удалось прочитать экраны курса."])
        }
        forms = decoded
        super.init(frame: NSRect(x: 0, y: 0, width: 1024, height: 768))
        setAccessibilityElement(true)
        setAccessibilityRole(.group)
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("food.json")), let values = try? JSONSerialization.jsonObject(with: bytes) as? [String: [String: Any]] { food = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("food-hard.json")), let values = try? JSONSerialization.jsonObject(with: bytes) as? [[String: Any]] { hardScreens = values; foodHardScreens = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("body-hard.json")), let values = try? JSONSerialization.jsonObject(with: bytes) as? [[String: Any]] { bodyHardScreens = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("shopping-hard.json")), let values = try? JSONSerialization.jsonObject(with: bytes) as? [[String: Any]] { shoppingHardScreens = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("video/manifest.json")), let manifest = try? JSONSerialization.jsonObject(with: bytes) as? [String: [String: Any]] {
            for (voice, metadata) in manifest { actors[voice] = ActorFrames(folder: resources.appendingPathComponent("video/" + voice), metadata: metadata) }
        }
        selectedMaleActor = max(1,min(2,coursePreferences.integer(forKey:"SelectedMaleActor") == 0 ? 2 : coursePreferences.integer(forKey:"SelectedMaleActor")))
        selectedFemaleActor = max(1,min(2,coursePreferences.integer(forKey:"SelectedFemaleActor") == 0 ? 2 : coursePreferences.integer(forKey:"SelectedFemaleActor")))
        // Restore the v0.4 human performer once for older preview installs.
        if !coursePreferences.bool(forKey: "ActorV04HumanRestored") {
            selectedMaleActor = 2
            coursePreferences.set(2, forKey: "SelectedMaleActor")
            coursePreferences.set(true, forKey: "ActorV04HumanRestored")
        }
        // Version 0.4 uses the human female performer (female2).
        // Repair the previous cartoon default once, then retain manual choices.
        if !coursePreferences.bool(forKey:"FemaleActorV04HumanRestored") {
            selectedFemaleActor = 2
            coursePreferences.set(2,forKey:"SelectedFemaleActor")
            coursePreferences.set(true,forKey:"FemaleActorV04HumanRestored")
        }
        // Earlier non-isolated diagnostics could overwrite a migrated choice.
        // Restore the requested v0.4 human pair once after that diagnostic fix.
        if !coursePreferences.bool(forKey:"HumanPerformerPairAfterDiagnosticIsolation") {
            selectedMaleActor = 2; selectedFemaleActor = 2
            coursePreferences.set(2,forKey:"SelectedMaleActor")
            coursePreferences.set(2,forKey:"SelectedFemaleActor")
            coursePreferences.set(true,forKey:"HumanPerformerPairAfterDiagnosticIsolation")
        }
        chooseActor(voice:"m",number:selectedMaleActor)
        chooseActor(voice:"f",number:selectedFemaleActor)
        animationTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 25, repeats: true) { [weak self] _ in
            guard let self = self, self.window?.isVisible == true else { return }
            self.advanceRecordsScroll()
            self.advanceMenuIdleAnimation()
            self.advanceQuizMenu()
            self.advanceNewUserAnimation()
            self.advanceTimePracticeFlash()
            if self.screen.hasSuffix("Practice") || self.isNativeGame || self.screen == "TForm_Speak" || self.screen == "TForm_Menu" || self.screen == "TForm_NewUser" { self.needsDisplay = true }
        }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("food-easy.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] { easyAssets = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("colours-easy.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] { coloursEasyAssets = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("colours-hard.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] { coloursHardAssets = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("countries-easy.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] { countriesEasyAssets = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("numbers-easy.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] { numbersEasyAssets = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("body-easy.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] { bodyEasyAssets = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("shopping-easy.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] { shoppingEasyAssets = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("quiz.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:[String:Any]]] { quizCatalog = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("speak.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] { speakCatalog = values }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("video/frank/manifest.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:Any] { frankFrameCount = values["count"] as? Int ?? 0; frankFPS = max(1, values["fps"] as? Double ?? 25) }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("video/globe/manifest.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:Any] {
            globeFrameCount = values["count"] as? Int ?? 0
            globeFPS = max(1, values["fps"] as? Double ?? 25)
            globeCues = values["cues"] as? [String:[Double]] ?? [:]
        }
        if let bytes = try? Data(contentsOf: resources.appendingPathComponent("country-pins.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[Int]] { countryPins = values }
        if let bytes = try? Data(contentsOf:resources.appendingPathComponent("practice.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[String:Any]] { practice = values }
        if let bytes = try? Data(contentsOf:resources.appendingPathComponent("practice-tables.json")), let values = try? JSONSerialization.jsonObject(with:bytes) as? [String:[Int]] { practiceTables = values }
        if let words = forms["TForm_WordsPractice"] { forms["TForm_PhrasesPractice"] = words }
        if let base = forms["TForm_FoodHard"] { forms["TForm_BodyHard"] = base; forms["TForm_ShoppingHard"] = base }
        loadLearnerProfiles()
        // TForm_Main opens the start screen first; the selected learner enters
        // the course menu only after the original Start/ChooseName flow.
        show("TForm_StartNew")
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }
    func show(_ name: String, explainMenu: Bool = false) {
        recordsMotion = nil; endRecordsScroll()
        volumeGrabOffset = nil
        guard let raw = forms[name] else { notice("Этот экран ещё не восстановлен: \(name)"); return }
        menuWipe = nil
        let topicMenu = "TForm_" + section + "Menu"
        let gameReturn = isNativeGame && name == topicMenu
        let lesson = { (form:String) in
            form == "TForm_Speak" || form.hasSuffix("Practice") || form.hasSuffix("Easy") || form.hasSuffix("Hard")
        }
        let forward = (screen == "TForm_Menu" && name == topicMenu) || (screen == topicMenu && lesson(name))
        let backward = (screen == topicMenu && name == "TForm_Menu") || (lesson(screen) && name == topicMenu)
        let animateRoute = !diagnosticLaunch || CommandLine.arguments.contains("--lesson-wipe-test") ||
            CommandLine.arguments.contains("--panel-transition-test") || CommandLine.arguments.contains("--login-transition-test")
        let effect: MenuEffect? = forward ? .right : backward ? .left : MenuEffect.panel(from:screen,to:name,intro:introEffect)
        let outgoing = root != nil && !gameTesting && effect != nil && (gameReturn || animateRoute) ? captureGameScene() : nil
        if name == "TForm_iPod" { captureAudioExportBackdrop() }
        else { audioExportBackdrop = nil; audioExportBackdropLists = [:] }
        // Every original game form writes its current score from
        // EtStateList1Stop.  Leaving mid-round therefore updates Records and
        // Award too; finalization may write the same value again harmlessly.
        if isNativeGame && name != screen { recordGameResult() }
        practiceClockSerial += 1; practiceClockMinutes = 0
        endPracticeScroll(); practiceMotionSerial += 1; practiceShift = 0
        endLanguageScroll()
        languageMotionSerial += 1
        if name != "TForm_ChooseName" && name != "TForm_TypeName" { removeNameEntry() }
        // Every show rebuilds the form, including BoxExit returning to Start.
        // Its previous native document overlay must not survive that rebuild.
        removeStartDocument()
        if name != "TForm_Award" {
            awardAnimationSerial += 1
            awardScalePlayer?.stop(); awardEffectPlayer?.stop()
        }
        if screen == "TForm_Speak" { stopSpeakSession() }
        if screen.hasSuffix("Practice") { stopPracticeSession() }
        stopCourseAudio(); gameGeneration += 1
        gameBlendImage = nil; gameBlendProgress = 1
        for actor in actors.values { actor.set("Idle") }; speakingVoice = nil
        gameFinaleFinished = false; scoreAnimationStart = nil; frankStarted = nil
        globeTimer?.invalidate(); globeTimer = nil
        globeStarted = nil; globeCue = nil; globePosition = 0; globeSerial += 1
        let previousScreen = screen
        screen = name
        gameHasAnswered = false
        gameQuitRequested = false; gameShowingResult = false
        if name.hasSuffix("Practice") { section = name.replacingOccurrences(of:"TForm_",with:"").replacingOccurrences(of:"Practice",with:"") }
        root = Element(raw)
        // The flattened form appends answer artwork after inherited controls.
        // Keep feedback above it (WordsEasy child positions 19/20, Quiz 36/37).
        if isNativeGame {
            lessonRandom = .questions()
            for id in ["DIBI_Cross","DIBI_Tick"] {
                if let marker = root.find(id) { bringToFront(marker) }
            }
        }
        lists = raw["imageLists"] as? [String: [Any]] ?? [:]
        if name == "TForm_StartNew" { configureStartExportControls(root) }
        if name == "TForm_iPod" {
            // StartNew DIBBS_iPodClick places the original 403x119 popup at
            // parent-client coordinates (0x11a, 0x202).
            root.find("DIBImageContainer1")?.properties["Left"] = 282
            root.find("DIBImageContainer1")?.properties["Top"] = 514
        }
        hovered = nil; pressed = nil
        if name == "TForm_Menu" {
            root.find("Label_Name")?.properties["Caption"] = currentLearner?.name ?? "Ученик"
            // TForm_Menu.FormCreate obtains the student's aggregate through
            // FUN_005499d8 and writes it into Label_Score before the menu is
            // drawn.  Keep this independent of the Records screen so a
            // returning learner always sees the current total immediately.
            root.find("Label_Score")?.properties["Caption"] = String(currentLearner?.total ?? 0)
            configureMenuProgressLights()
            resetMenuIdleTimer()
        }
        if ["TForm_Menu","TForm_Language","TForm_Actor"].contains(name) { updateVolumeSlider(courseVolume) }
        if name == "TForm_Records" {
            // Records.FormCreate 00527390 starts at the selected learner,
            // clamped so the last twelve names fill the list.
            if previousScreen != "TForm_Language" {
                recordSelectedIndex = learnerProfiles.firstIndex { $0.id == currentProfileID } ?? -1
            }
            refreshRecordOrder()
            recordsOffset = recordOrder.firstIndex(of:recordSelectedIndex) ?? 0
            configureRecordsScreen()
        }
        if name == "TForm_ChooseName" || name == "TForm_TypeName" { configureNameEntry() }
        if name == "TForm_NewUser" { configureNewUserScreen() }
        if name == "TForm_QuizMenu" { configureQuizMenu() }
        if name.hasSuffix("Menu") && name != "TForm_Menu" && name != "TForm_QuizMenu" { configureSectionMenuScores() }
        if name == "TForm_FoodPractice" {
            section = "Food"; pageStart = 1; selectedFood = 0; easyVoice = "m"; updateFoodPage()
            root.find("EtCM_MaleSpeaker")?.properties["Visible"] = true
            root.find("EtCM_FemaleSpeaker")?.properties["Visible"] = true
        }
        if otherPractice { configurePractice() }
        if ["TForm_FoodEasy","TForm_FoodHard","TForm_WordsEasy","TForm_WordsHard","TForm_ColoursEasy","TForm_ColoursHard","TForm_CountriesEasy","TForm_CountriesHard","TForm_NumbersEasy","TForm_NumbersHard","TForm_TimeEasy","TForm_TimeHard","TForm_BodyEasy","TForm_BodyHard","TForm_ShoppingEasy","TForm_ShoppingHard"].contains(name) {
            restoreAdaptiveWeights(for:section)
        }
        if let outgoing, let effect { beginMenuWipe(outgoing,effect:effect) }
        if name == "TForm_FoodHard" { startHardGame(sectionName:"Food") }
        if name == "TForm_BodyHard" { startHardGame(sectionName:"Body") }
        if name == "TForm_ShoppingHard" { startHardGame(sectionName:"Shopping") }
        if name == "TForm_WordsHard" { startWordsHard() }
        if name == "TForm_WordsEasy" { startWordsEasy() }
        if name == "TForm_ColoursEasy" { startColoursEasy() }
        if name == "TForm_ColoursHard" { startColoursHard() }
        if name == "TForm_CountriesEasy" { startCountriesEasy() }
        if name == "TForm_CountriesHard" { startCountriesHard() }
        if name == "TForm_NumbersHard" { startNumbersHard() }
        if name == "TForm_NumbersEasy" { startNumbersEasy() }
        if name == "TForm_TimeEasy" { startTimeEasy() }
        if name == "TForm_TimeHard" { startTimeHard() }
        if name == "TForm_BodyEasy" { startBodyEasy() }
        if name == "TForm_ShoppingEasy" { startShoppingEasy() }
        if name == "TForm_QuizEasy" { startQuiz(hard: false) }
        if name == "TForm_QuizHard" { startQuiz(hard: true) }
        if name == "TForm_Actor" { configureActorScreen() }
        if name == "TForm_Speak" { startSpeak() }
        if name == "TForm_Award" { configureAwardScreen() }
        if name == "TForm_Language" { revealSelectedLanguage() }
        if name == "TForm_FoodEasy" { startEasyGame() }
        setAccessibilityLabel("EuroTalk: " + name.replacingOccurrences(of: "TForm_", with: ""))
        needsDisplay = true
        onScreenChanged?(name)
        if ["TForm_Start","TForm_StartNew","TForm_Menu"].contains(name) {
            let generation = audioGeneration
            DispatchQueue.main.async { [weak self] in
                guard let self, self.screen == name, self.audioGeneration == generation else { return }
                self.playIntroNarrationIfNeeded(explainMenu:explainMenu)
            }
        }
    }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let area = tracking { removeTrackingArea(area) }
        let area = NSTrackingArea(rect: bounds, options: [.mouseMoved, .mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect], owner: self, userInfo: nil)
        addTrackingArea(area); tracking = area
    }
    override func layout() {
        super.layout()
        layoutNameEntry()
        layoutStartDocument()
    }
    override func draw(_ dirtyRect: NSRect) {
        NSColor.black.setFill(); bounds.fill()
        NSGraphicsContext.saveGraphicsState()
        let transform = NSAffineTransform()
        transform.translateX(by: origin.x, yBy: origin.y)
        transform.scale(by: canvasScale); transform.concat()
        NSRect(x: 0, y: 0, width: 1024, height: 768).clip()
        hitRegions.removeAll()
        if screen == "TForm_iPod" { renderAudioExportBackdrop() }
        if screen == "TForm_Speak" { updateSpeakAnimation() }
        if screen.hasSuffix("Practice") { updatePracticeRecordingAnimation() }
        render(root, offset: .zero, isRoot: true)
        if let previous = gameBlendImage {
            previous.draw(in:NSRect(x:0,y:0,width:1024,height:768),from:.zero,
                          operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
        }
        if screen == "TForm_Records" { renderRecordsNames() }
        if screen == "TForm_ChooseName" { renderChooseNameList() }
        if screen == "TForm_Speak" { renderSpeakStrip() }
        if screen == "TForm_Award" { renderAwardScores() }
        if let wipe = menuWipe {
            drawTransition(wipe.image,elapsed:ProcessInfo.processInfo.systemUptime-wipe.start,effect:wipe.effect)
            hitRegions.removeAll()
        }
        NSGraphicsContext.restoreGraphicsState()
        if let window = window {
            var children: [CourseButtonAccessibility] = []
            for (node, rect) in hitRegions {
                let child = accessibilityButtons[node.name] ?? CourseButtonAccessibility()
                child.course = self; child.node = node; child.setAccessibilityRole(.button); child.setAccessibilityEnabled(canActivate(node))
                let titles = ["DIBBS_Practice":"Учить слова", "DIBBS_Hard":"Сложная игра", "DIBBS_Easy":"Простая игра", "DIBButton_Quit":"Назад", "DIBButton_Record":"Записать голос", "DIBButton_Play":"Повторить", "DIBI_Picture":"Произнести слово"]
                let label = node.name == "DIBButton_Play" && screen.hasSuffix("Practice") ? "Прослушать свою запись" : (titles[node.name] ?? node.name)
                child.setAccessibilityLabel(label)
                child.setAccessibilityParent(self)
                let local = NSRect(x: origin.x + rect.minX * canvasScale, y: origin.y + rect.minY * canvasScale, width: rect.width * canvasScale, height: rect.height * canvasScale)
                child.setAccessibilityFrame(window.convertToScreen(convert(local, to: nil)))
                accessibilityButtons[node.name] = child; children.append(child)
            }
            // QuizMenu's original return strip references a shared image-list
            // frame that is absent on this single-disc edition.  It remains a
            // live hit target, so expose it to macOS Accessibility even when
            // the missing artwork prevented it from entering hitRegions.
            if let back = root.find("DIBButton_Quit"), canActivate(back),
               !children.contains(where: { $0.node?.name == back.name }) {
                let child = accessibilityButtons[back.name] ?? CourseButtonAccessibility()
                child.course = self; child.node = back; child.setAccessibilityRole(.button)
                child.setAccessibilityEnabled(true); child.setAccessibilityLabel("Назад")
                child.setAccessibilityParent(self)
                let local = NSRect(x: origin.x + back.number("Left") * canvasScale,
                                   y: origin.y + back.number("Top") * canvasScale,
                                   width: back.number("Width") * canvasScale,
                                   height: back.number("Height") * canvasScale)
                child.setAccessibilityFrame(window.convertToScreen(convert(local, to: nil)))
                accessibilityButtons[back.name] = child; children.append(child)
            }
            var accessibleChildren:[Any] = children
            accessibleChildren.append(contentsOf:subviews.filter { !$0.isHidden })
            setAccessibilityChildren(accessibleChildren)
        }
    }
    func asset(_ node: Element) -> [String: Any]? {
        if let a = node.properties["NativeAsset"] as? [String:Any] { return a }
        let container = node.kind == "TDIBImageContainer"
        let prefix = container ? "IndexImage" : "IndexMain"
        let list = node.string(prefix + ".DIBImageList").isEmpty ? node.string("DIBImageList") : node.string(prefix + ".DIBImageList")
        let index = Int(node.number(prefix + ".DIBIndex", -1))
        guard let array = lists[list], array.indices.contains(index) else { return nil }
        return array[index] as? [String: Any]
    }
    func bringToFront(_ target:Element) {
        func move(in parent:Element) -> Bool {
            if let index = parent.children.firstIndex(where:{ $0 === target }) {
                parent.children.append(parent.children.remove(at:index))
                return true
            }
            for child in parent.children where move(in:child) { return true }
            return false
        }
        _ = move(in:root)
    }
    // Windows 004fb180: width uses integer division, height uses FCOS
    // and FISTP. A negative signed height selects ScoreBack (index 4).
    static func scorePose(milliseconds:Int) -> (rect:NSRect, back:Bool) {
        let t = min(1000,max(0,milliseconds))
        let width = 305*t/1000
        let signed = Int((305*Double(t)/1000 * cos(2 * Double.pi * Double(t)/1000)).rounded(.toNearestOrEven))
        let height = abs(signed)
        return (NSRect(x:(1024-width)/2,y:(768-height)/2,width:width,height:height),signed < 0)
    }
    func render(_ node: Element, offset: NSPoint, isRoot: Bool = false, scoreTick:Int? = nil) {
        guard node.visible else { return }
        var frame = NSRect(x: offset.x + (isRoot ? 0 : node.number("Left")), y: offset.y + (isRoot ? 0 : node.number("Top")), width: node.number("Width", isRoot ? 1024 : 0), height: node.number("Height", isRoot ? 768 : 0))
        let cell = node.name.hasPrefix("NativePractice")
        let strip = (cell || node.name == "DIBI_Cursor") && otherPractice && ["Words","Phrases","Countries"].contains(section)
        let flags = section == "Countries"
        let viewport = flags ? NSRect(x:152,y:63,width:675,height:92) : NSRect(x:342,y:376,width:300,height:224)
        if strip {
            if flags { frame.origin.x += practiceShift } else { frame.origin.y += practiceShift }
            guard frame.insetBy(dx:0,dy:cell && !flags ? -4 : 0).intersects(viewport) else { return }
            NSGraphicsContext.saveGraphicsState()
            viewport.clip()
        }
        defer { if strip { NSGraphicsContext.restoreGraphicsState() } }
        let score = node.name == "DIBI_Score" && isNativeGame
        let pose = score ? Self.scorePose(milliseconds:scoreTick ?? scoreAnimationStart.map {
            Int((ProcessInfo.processInfo.systemUptime - $0)*1000)
        } ?? 1000) : nil
        if let pose, pose.rect.isEmpty { return }
        let artwork: [String:Any]?
        if pose?.back == true, let game = lists["DIBVIL_Game"], game.indices.contains(4) {
            artwork = game[4] as? [String:Any]
        } else { artwork = asset(node) }
        if let a = artwork, let file = a["file"] as? String {
            if node.properties["AutoSize"] as? Bool == true {
                let columns = node.kind == "TDIBButtonStrip" ? 4 : max(1, Int(node.number("NumImagesX", 1)))
                let rows = max(1, Int(node.number("NumImagesY", 1)))
                frame.size = NSSize(width: (a["width"] as? Int ?? Int(frame.width)) / columns, height: (a["height"] as? Int ?? Int(frame.height)) / rows)
            }
            let image: NSImage?
            if let cached = images[file] { image = cached }
            else {
                image = NSImage(contentsOf: resources.appendingPathComponent("assets/" + file))
                    ?? (a["source"] as? String).flatMap { source in
                        NSImage(contentsOf: resources.appendingPathComponent("Original Disc Data").appendingPathComponent(source))
                    }
                images[file] = image
            }
            if let image = localizedSourceImage(a, fallback:image) {
                var nx = max(1, Int(node.number("NumImagesX", 1)))
                let ny = max(1, Int(node.number("NumImagesY", 1)))
                if node.kind == "TDIBButtonStrip" { nx = 4 }
                // Runtime animation frames override the original two-axis strip position.
                var index = node.cycleFrame(at: ProcessInfo.processInfo.systemUptime) ?? Int(node.number("ImageIndex", node.number("ImageIndexY") * Double(nx) + node.number("ImageIndexX")))
                if node.kind == "TDIBButtonStrip" { index = OriginalButtonStrip.frame(enabled:controlEnabled(node),pressed:pressed == node.name,hovered:hovered == node.name) }
                // The original SectMouseEnter/SectClick handlers set frame 9.
                if node.string("OnMouseEnter") == "SectMouseEnter" && hovered == node.name { index = 9 }
                if let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
                    let w = cg.width / nx, h = cg.height / ny
                    let offsetX = min(max(0, Int(node.number("OffsetX"))), max(0,w-1))
                    let offsetY = min(max(0, Int(node.number("OffsetY"))), max(0,h-1))
                    let stride = OriginalButtonStrip.horizontalStride(width:cg.width, columns:nx)
                    var source = CGRect(x: (index % nx) * stride + offsetX,
                                        y: min(ny - 1, index / nx) * h + offsetY,
                                        width: w - offsetX, height: h - offsetY)
                    if node.name == "DIBI_List", screen == "TForm_Language" {
                        source = CGRect(x:0,y:languagePixelOffset,width:166,height:min(213,cg.height-languagePixelOffset))
                    }
                    if let crop = cg.cropping(to: source) {
                        let sprite = NSImage(cgImage: crop, size: NSSize(width: w-offsetX, height: h-offsetY))
                        NSGraphicsContext.saveGraphicsState()
                        if node.name == "DIBI_Questions" && isNativeGame {
                            NSRect(x: frame.minX, y: frame.minY, width: frame.width * CGFloat(min(gameQuestion + 1, 10)) / 10, height: frame.height).clip()
                        }
                        if let pose {
                            let motion = NSAffineTransform()
                            motion.translateX(by:pose.rect.minX,yBy:pose.rect.minY)
                            motion.scaleX(by:pose.rect.width/frame.width,yBy:pose.rect.height/frame.height)
                            motion.translateX(by:-frame.minX,yBy:-frame.minY)
                            motion.concat()
                        }
                        if let rotation = node.properties["PracticeRotation"] as? Double {
                            let motion = NSAffineTransform(); motion.translateX(by:frame.midX,yBy:frame.midY)
                            motion.rotate(byDegrees:rotation); motion.translateX(by:-frame.midX,yBy:-frame.midY); motion.concat()
                        }
                        var spriteFrame = frame
                        // Windows Words Hard samples the artwork one design pixel
                        // farther in on both axes. Preserve the frame and hit box.
                        if screen == "TForm_WordsHard" && node.string("OnClick") == "ImageClick" {
                            frame.clip()
                            NSColor.white.setFill(); frame.fill()
                            spriteFrame = frame.offsetBy(dx:-1, dy:-1)
                        }
                        // These Windows strips draw unscaled from the top left.
                        // Preserve the larger design-time hit areas.
                        if let path = a["source"] as? String,
                           ["interface/common/submenus/help.png", "interface/common/submenus/exit.png",
                            "interface/common/botstrip/record.png", "interface/common/botstrip/play.png",
                            "interface/common/botstrip/seq.png"].contains(path) {
                            spriteFrame.size = sprite.size
                        }
                        if screen == "TForm_Language" && node.name == "DIBI_Cursor" {
                            NSRect(x:408,y:392,width:167,height:213).clip()
                        }
                        if screen == "TForm_Language" && node.name == "DIBI_List" {
                            // The strip ends eight pixels before the viewport bottom.
                            spriteFrame.size.height = CGFloat(crop.height)
                        }
                        if node.name == "DIBI_BigArm", let reveal = node.properties["NativeClipWidth"] as? Double {
                            NSRect(x:frame.minX,y:frame.minY,width:min(frame.width,max(0,reveal)),height:frame.height).clip()
                        }
                        if offsetX > 0 { spriteFrame.size.width *= CGFloat(w-offsetX) / CGFloat(w) }
                        if offsetY > 0 { spriteFrame.size.height *= CGFloat(h-offsetY) / CGFloat(h) }
                        if let rotation = node.properties["NativeRotation"] as? Double {
                            let motion = NSAffineTransform(); motion.translateX(by:frame.midX,yBy:frame.midY)
                            motion.rotate(byDegrees:rotation); motion.translateX(by:-frame.midX,yBy:-frame.midY); motion.concat()
                            spriteFrame = NSRect(x:frame.midX-sprite.size.width/2, y:frame.midY-sprite.size.height/2,
                                                 width:sprite.size.width, height:sprite.size.height)
                        }
                        // The language chooser stores all flags and labels in
                        // one tall strip.  The Windows control clips that
                        // strip to its 166x213 viewport; drawing the entire
                        // bitmap into the frame compresses every row into
                        // horizontal noise on macOS.
                        let sourceRect: NSRect
                        if node.name == "DIBI_List", screen != "TForm_Language", let rep = sprite.representations.first {
                            sprite.size = NSSize(width:rep.pixelsWide,height:rep.pixelsHigh)
                            let h = min(CGFloat(rep.pixelsHigh), frame.height)
                            sourceRect = NSRect(x: 0, y: max(0,CGFloat(rep.pixelsHigh)-h),
                                                width: CGFloat(rep.pixelsWide), height: h)
                        } else { sourceRect = .zero }
                        if node.name == "DIBI_Cover", ["TForm_QuizHard", "TForm_QuizEasy"].contains(screen) {
                            drawQuizClock(frame: spriteFrame)
                        } else {
                            // Submenu captions are already antialiased by the disc artwork.
                            // Preserve its pixel grid at integral backing scales.
                            var interpolation = NSImageInterpolation.high
                            if node.name == "DIBImage_Captions", screen.hasSuffix("Menu"),
                               let device = NSGraphicsContext.current?.cgContext.convertToDeviceSpace(spriteFrame) {
                                let sx = device.width / CGFloat(crop.width)
                                let sy = device.height / CGFloat(crop.height)
                                if sx >= 1 && sy >= 1 && sx == sx.rounded() && sy == sy.rounded() {
                                    interpolation = .none
                                }
                            }
                            sprite.draw(in: spriteFrame, from: sourceRect, operation: .sourceOver, fraction: node.number("Opacity", 255) / 255, respectFlipped: true, hints: [.interpolation: interpolation])
                        }
                        if let pose, !pose.back {
                            let text = String(gameScore)
                            // AppKit Arial at 134 matches the 97-pixel Windows score glyphs.
                            let font = NSFont(name: "Arial", size: 134)!
                            let size = text.size(withAttributes: [.font: font])
                            let point = NSPoint(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2 - 2)
                            text.draw(at: NSPoint(x: point.x + 5, y: point.y + 5), withAttributes: [.font: font, .foregroundColor: NSColor.black])
                            text.draw(at: point, withAttributes: [.font: font, .foregroundColor: NSColor.yellow])
                        }
                        NSGraphicsContext.restoreGraphicsState()
                    }
                }
            }
        } else if ["TLabel", "TStaticText"].contains(node.kind) {
            let title = node.string("Caption")
            let layout = labelLayout(node,in:frame)
            let font = layout.font
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = (node.string("Alignment") == "taCenter" || node.name == "Label_EndScore") ? .center : (node.string("Alignment") == "taRightJustify" ? .right : .left)
            paragraph.lineBreakMode = .byTruncatingTail
            let color: NSColor = ["clRed": NSColor.red, "clWhite": .white, "clYellow": .yellow][node.string("Font.Color")] ?? .black
            let attributes: [NSAttributedString.Key:Any] = [.font:font, .foregroundColor:color, .paragraphStyle:paragraph]
            if isNativeGame && node.name == "Label_Score" && frame.width == 66 && frame.height == 55 && title.count <= 2 && title.contains("5") {
                // In the 48 pt Arial score, AppKit places the flat top of 5 below
                // the Windows raster. Adjust its optical alignment independently.
                let ctx = NSGraphicsContext.current!.cgContext
                let split = layout.frame.midX
                let baseline = layout.frame.minY + 43
                for (index,digit) in title.enumerated() {
                    ctx.saveGState()
                    if title.count == 2 {
                        ctx.clip(to:NSRect(x:index == 0 ? split-33 : split,y:layout.frame.minY,width:33,height:55))
                    }
                    if digit == "5" {
                        ctx.translateBy(x:0,y:baseline)
                        ctx.scaleBy(x:1,y:35.0/34.0)
                        ctx.translateBy(x:0,y:-baseline)
                    }
                    title.draw(in:layout.frame,withAttributes:attributes)
                    ctx.restoreGState()
                }
            } else {
                title.draw(in:layout.frame,withAttributes:attributes)
            }
        } else if node.kind == "TPanel" && screen == "TForm_iPod" {
            NSColor(calibratedWhite:0.95,alpha:1).setFill(); frame.fill()
            NSColor.darkGray.setStroke(); NSBezierPath(rect:frame).stroke()
        } else if node.kind == "TProgressBar" && screen == "TForm_iPod" {
            NSColor(calibratedWhite:0.82,alpha:1).setFill(); frame.fill()
            let completed = NSRect(x:frame.minX+2,y:frame.minY+2,width:max(0,(frame.width-4)*audioExportProgress),height:max(0,frame.height-4))
            NSColor(calibratedRed:0.18,green:0.48,blue:0.9,alpha:1).setFill(); completed.fill()
            NSColor.darkGray.setStroke(); NSBezierPath(rect:frame).stroke()
        } else if node.kind == "TEtCuedMedia" {
            if node.name == "EtCM_Frank" {
                if let started = frankStarted, frankFrameCount > 0 {
                    let elapsed = audio?.url?.lastPathComponent == "body-frank.wav" && !gameTesting
                        ? (audio?.currentTime ?? 0) : ProcessInfo.processInfo.systemUptime-started
                    let index = min(frankFrameCount-1,max(0,Int(elapsed*frankFPS)))
                    let path = String(format:"video/frank/%04d.png",index)
                    let image = images[path] ?? NSImage(contentsOf:resources.appendingPathComponent(path))
                    images[path] = image
                    image?.draw(in:frame,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
                }
            } else if node.name == "EtCM_Globe", let started = globeStarted, let cue = globeCue, globeFrameCount > 0 {
                let elapsed = min(max(0,ProcessInfo.processInfo.systemUptime-started),max(0,cue[1]-cue[0]))
                let index = min(globeFrameCount-1,Int((cue[0]+elapsed)*globeFPS))
                let path = String(format:"video/globe/%04d.png",index)
                let image = images[path] ?? NSImage(contentsOf:resources.appendingPathComponent(path))
                images[path] = image
                image?.draw(in:frame,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
            } else {
                let voice = node.name.contains("Female") ? "f" : "m"
                if let image = actors[voice]?.image() ?? NSImage(contentsOf: resources.appendingPathComponent(voice + "-actor.png")) {
                    image.draw(in: frame, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
                }
            }
        } else if node.kind == "TShape" && (frame.width <= 1 || frame.height <= 1) {
            NSColor.gray.setFill(); frame.fill()
        }
        if (!node.string("OnClick").isEmpty || !node.string("OnMouseDown").isEmpty) && frame.width > 0 && frame.height > 0 && !node.kind.contains("Container") {
            if strip && cell {
                let row = flags ? frame : frame.insetBy(dx:0,dy:-4)
                hitRegions.append((node,row.intersection(viewport)))
            } else { hitRegions.append((node, frame)) }
        }
        // Nonvisual components can have designer Left/Top properties: do not draw them.
        for child in node.children { render(child, offset: isRoot ? .zero : frame.origin) }
    }
    func point(_ event: NSEvent) -> NSPoint {
        let p = convert(event.locationInWindow, from: nil)
        return NSPoint(x: (p.x - origin.x) / canvasScale, y: (p.y - origin.y) / canvasScale)
    }
    func hit(_ event: NSEvent) -> Element? {
        let p = point(event)
        return hitRegions.reversed().first(where: { $0.1.contains(p) && canActivate($0.0) })?.0
    }
    func canActivate(_ node:Element) -> Bool {
        menuWipe == nil && controlEnabled(node)
    }
    private func controlEnabled(_ node:Element) -> Bool {
        func search(_ item:Element,_ ancestorsEnabled:Bool) -> Bool? {
            let available = ancestorsEnabled && item.visible && item.enabled
            if item === node { return available }
            for child in item.children {
                if let found = search(child,available) { return found }
            }
            return nil
        }
        guard let root else { return false }
        return search(root,true) ?? false
    }
    func labelLayout(_ node:Element,in frame:NSRect) -> (font:NSFont,frame:NSRect) {
        let size = max(1,abs(node.number("Font.Height",-13)))
        let family = node.string("Font.Name").isEmpty ? "Arial" : node.string("Font.Name")
        var font = NSFont(name:family,size:size) ?? NSFont.systemFont(ofSize:size)
        let styles = (node.properties["Font.Style"] as? [String:[String]])?["set"] ?? []
        if styles.contains("fsBold") { font = NSFontManager.shared.convert(font,toHaveTrait:.boldFontMask) }
        if styles.contains("fsItalic") { font = NSFontManager.shared.convert(font,toHaveTrait:.italicFontMask) }
        let title = node.string("Caption")
        var target = frame
        // Match the Windows Arial baseline and centering in the round score bubble.
        if isNativeGame && node.name == "Label_Score" && frame.width == 66 && frame.height == 55 {
            target = frame.offsetBy(dx:title.count == 1 ? -1 : 0,dy:2)
        }
        let awardTotal = screen == "TForm_Award" && node.name == "Label_Score"
        if screen == "TForm_Records" && node.name == "Label_Name" {
            while ceil(title.size(withAttributes:[.font:font]).width) > target.width && font.pointSize > 1 {
                font = NSFontManager.shared.convert(font,toSize:font.pointSize-1)
            }
        } else if node.name == "Label_EndScore" || awardTotal {
            // Reserve all four digits while the counter rolls up from zero.
            let sample = awardTotal && title.count <= 4 ? "8888" : title
            while (ceil(sample.size(withAttributes:[.font:font]).width) > target.width || font.ascender-font.descender > target.height) && font.pointSize > 12 {
                font = NSFontManager.shared.convert(font,toSize:font.pointSize-1)
            }
        } else if node.properties["AutoSize"] as? Bool != false {
            target.size.width = max(target.width,ceil(title.size(withAttributes:[.font:font]).width))
            target.size.height = max(target.height,ceil(font.ascender-font.descender+font.leading))
        }
        return (font,target)
    }
    func resetMenuIdleTimer() {
        guard screen == "TForm_Menu" else { return }
        menuIdleAnimationStarted = nil
        menuIdleReturning = false
        menuIdleNext = ProcessInfo.processInfo.systemUptime + 5
        for number in 1...10 { root.find("DIBIS_Sect\(number)")?.properties["ImageIndex"] = 0 }
    }
    func advanceMenuIdleAnimation(now: Double = ProcessInfo.processInfo.systemUptime) {
        guard screen == "TForm_Menu", hovered?.hasPrefix("DIBIS_Sect") != true else { return }
        // 0050e704 arms the next timer when the 500 ms animation starts.
        if menuIdleAnimationStarted == nil, now >= menuIdleNext {
            menuIdleAnimationStarted = now
            menuIdleNext = now + 1 + (menuIdleReturning ? Double(effectRandom.draw(in: 0..<5000))/1000 : 0)
        }
        guard let started = menuIdleAnimationStarted else { return }
        // 004a714b divides the signed displacement before adding the start frame.
        let steps = Int(min(1, max(0, (now - started) / 0.5)) * 8)
        let frame = menuIdleReturning ? 8 - steps : steps
        for number in 1...10 {
            if let icon = root.find("DIBIS_Sect\(number)"), icon.visible {
                icon.properties["ImageIndex"] = frame
            }
        }
        if steps == 8 {
            menuIdleAnimationStarted = nil
            menuIdleReturning.toggle()
        }
    }
    func configureNewUserScreen() {
        root.find("Label_Name")?.properties["Visible"] = true
        root.find("Label_Name")?.properties["Caption"] = currentLearner?.name ?? ""
        // TForm_NewUser.Timer1 alternates the two-frame arrow every 500 ms.
        newUserArrowFrame = 0
        newUserArrowNext = ProcessInfo.processInfo.systemUptime + 0.5
        root.find("DIBIS_Arrow")?.properties["ImageIndex"] = newUserArrowFrame
    }
    func advanceNewUserAnimation() {
        guard screen == "TForm_NewUser" else { return }
        let now = ProcessInfo.processInfo.systemUptime
        guard now >= newUserArrowNext else { return }
        newUserArrowFrame = 1 - newUserArrowFrame
        root.find("DIBIS_Arrow")?.properties["ImageIndex"] = newUserArrowFrame
        newUserArrowNext = now + 0.5
    }
    func playStandaloneAudio(_ name: String) {
        audio?.stop(); audioGeneration += 1; audioQueue = [name]; audioCompletion = nil
        playNextAudio()
    }
    func playIntroNarrationIfNeeded(explainMenu: Bool = false) {
        guard !diagnosticLaunch || CommandLine.arguments.contains("--narration-test") else { return }
        let recording:String, preference:String
        switch screen {
        case "TForm_Start","TForm_StartNew":
            recording = "7help1.mp3"; preference = "IntroNarrationPlayed"
        case "TForm_Menu":
            // Menu FormCreate 0050de54 plays help3 after the welcome route.
            recording = "7help3.mp3"; preference = "MenuIntroNarrationPlayedV2"
        default: return
        }
        // 00507f7c sets +CB8 after sheet 35. Menu FormCreate consumes it
        // independently of the automatic first-launch welcome.
        let requested = screen == "TForm_Menu" && explainMenu
        guard requested || !coursePreferences.bool(forKey:preference), audioCompletion == nil, audio?.isPlaying != true,
              let recordingURL = sourceInstructionAudio(recording),
              FileManager.default.fileExists(atPath:recordingURL.path) else { return }
        stopCourseAudio()
        let generation = audioGeneration
        audioQueue = [recording]
        audioCompletion = { [weak self] in
            guard let self, self.audioGeneration == generation else { return }
            coursePreferences.set(true,forKey:preference)
        }
        playNextAudio()
    }
    override func mouseMoved(with event: NSEvent) {
        if screen == "TForm_Menu" { resetMenuIdleTimer() }
        if screen == "TForm_QuizMenu" { selectQuizMenuSide(point(event).x < 512 ? 0 : 1) }
        let new = hit(event)?.name
        if hovered != new { hovered = new; needsDisplay = true }
        if new != nil { NSCursor.pointingHand.set() } else { NSCursor.arrow.set() }
    }
    override func mouseExited(with event: NSEvent) {
        if hovered?.hasPrefix("DIBIS_Sect") == true { resetMenuIdleTimer() }
        hovered = nil; needsDisplay = true
    }
    override func mouseDown(with event: NSEvent) {
        // Speak Record callback 004fa7a6 consumes WM_LBUTTONDOWN.
        if screen == "TForm_Speak", let finish = finishSpeakCapture {
            pressed = nil
            finishSpeakCapture = nil
            finish()
            return
        }
        // Play2Entry installs 004faa1c only during the learner's reply.
        if screen == "TForm_Speak", speakComparing, let player = speakPlayer,
           let reply = speakRecordingURL(), player.url == reply {
            pressed = nil
            player.stop()
            audioPlayerDidFinishPlaying(player,successfully:true)
            return
        }
        pressed = hit(event)?.name
        if screen == "TForm_Language", let direction = pressed == "DIBBS_Up" ? -1 : (pressed == "DIBBS_Down" ? 1 : 0), direction != 0 {
            beginLanguageScroll(direction)
            needsDisplay = true; return
        }
        if screen == "TForm_Records", let direction = pressed == "DIBBS_Up" ? -1 : (pressed == "DIBBS_Down" ? 1 : 0), direction != 0 {
            beginRecordsScroll(direction)
            needsDisplay = true
            return
        }
        if screen == "TForm_ChooseName", let direction = pressed == "DIBBS_Up" ? -1 : (pressed == "DIBBS_Down" ? 1 : 0), direction != 0 {
            beginRecordsScroll(direction)
            needsDisplay = true
            return
        }
        if otherPractice {
            let direction: Int
            if ["Words", "Phrases"].contains(section) {
                direction = pressed == "DIBBS_Up" ? -1 : (pressed == "DIBBS_Down" ? 1 : 0)
            } else if section == "Countries" {
                direction = pressed == "DIBBS_Back" ? -1 : (pressed == "DIBBS_Forward" ? 1 : 0)
            } else { direction = 0 }
            if direction != 0 {
                beginPracticeScroll(direction)
                needsDisplay = true
                return
            }
        }
        if ["TForm_Menu","TForm_Language","TForm_Actor"].contains(screen), pressed == "DIBI_Slider" {
            beginVolumeDrag(at: point(event).x)
        }
        needsDisplay = true
    }
    override func mouseDragged(with event: NSEvent) {
        dragVolume(to: point(event).x)
    }
    override func mouseUp(with event: NSEvent) {
        lastClickPoint = point(event)
        // AppKit sends drag events instead of mouseMoved while held.
        // Refresh hover even on cancelled clicks and scroll/slider releases.
        hovered = hit(event)?.name
        if languageScrollDirection != 0 {
            endLanguageScroll(); pressed = nil; needsDisplay = true; return
        }
        if recordsScrollDirection != 0 {
            endRecordsScroll()
            pressed = nil; needsDisplay = true
            return
        }
        if practiceScrollDirection != 0 {
            endPracticeScroll()
            pressed = nil; needsDisplay = true
            return
        }
        let node = hit(event); let chosen = pressed; pressed = nil; needsDisplay = true
        if volumeGrabOffset != nil { volumeGrabOffset = nil; return }
        if screen == "TForm_ChooseName", let node, chosen == node.name,
           node.name == "DIBI_List", event.clickCount == 2 {
            // 0050c92c delegates an enabled list double-click to the same
            // confirmation handler as the name button.
            _ = handleChooseNameEvent("DIBI_ListDblClick")
            return
        }
        if let node = node, chosen == node.name { activate(node) }
    }
    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { navigateBack() } else { super.keyDown(with: event) }
    }
    override func cancelOperation(_ sender:Any?) { navigateBack() }
    func navigateBack() {
        if helpPanel != nil { closeOriginalHelp(); return }
        guard window?.attachedSheet == nil, screen != "TForm_Menu" else { return }
        for name in ["DIBBS_BoxExit","DIBButton_Quit","DIBBS_Exit","DIBBS_Cancel"] {
            if let button = root.find(name), canActivate(button) {
                activate(button); return
            }
        }
    }
    func activate(_ node: Element) {
        guard canActivate(node) else { return }
        let event = node.string("OnClick").isEmpty ? node.string("OnMouseDown") : node.string("OnClick")
        if screen == "TForm_Speak", handleSpeakEvent(event,tag:Int(node.number("Tag"))) { return }
        if screen == "TForm_Award", event == "DIBBS_PrintClick" { printAward(); return }
        if screen == "TForm_Language" {
            if event == "DIBBS_ExitClick" { show(languageReturnScreen); return }
            if event == "DIBI_ListClick" || event == "ListBox_LangClick" { selectLanguageRow(); return }
            if event == "DIBBS_UpMouseDown" || event == "DIBBS_DownMouseDown" {
                scrollLanguages(by:event == "DIBBS_UpMouseDown" ? -1 : 1); return
            }
        }
        if screen == "TForm_Records", handleRecordsEvent(event) { return }
        if screen == "TForm_ChooseName", handleChooseNameEvent(event) { return }
        if screen == "TForm_QuizMenu", event == "DIBBS_EasyClick" || event == "DIBBS_HardClick" {
            quizCategory = Int(node.number("Tag")); show(event == "DIBBS_EasyClick" ? "TForm_QuizEasy" : "TForm_QuizHard"); return
        }
        if screen == "TForm_QuizEasy" || screen == "TForm_QuizHard" {
            if event == "DIBI_CardClick" { answerQuiz(Int(node.number("Tag"))-1); return }
            // Both original Quiz forms route PaintBox1Click through the same
            // mouse-action state trigger as their repeat control.
            if event == "DIBButton_PlayClick" || event == "PaintBox1Click" || event.contains("SpeakerClick") { if !gameBusy { sayQuizTarget() }; return }
        }
        if screen == "TForm_Actor" {
            if event == "DIBI_LThumbClick" { switchPortrait(side:"L", number:Int(node.number("Tag"))); return }
            if event == "DIBI_RThumbClick" { switchPortrait(side:"R", number:Int(node.number("Tag"))); return }
        }
        if ["TForm_Actor","TForm_Award"].contains(screen), event.contains("ExitClick") { show("TForm_Menu"); return }
        let startScreen = ["TForm_Start", "TForm_StartNew", "TForm_MultiStart"].contains(screen)
        // The recovered executable includes two optional branded landing forms
        // (CustomStart/CustomEnd).  They are not used by the Finnish disc's
        // normal launch path, but they can still be reached by an imported
        // start document.  Preserve their two original actions on macOS:
        // the artwork's click opens the EuroTalk site, while the close region
        // returns to the normal native start/menu flow.
        if ["TForm_CustomStart", "TForm_CustomEnd"].contains(screen), event == "DIBImageContainer1Click" {
            if let url = URL(string: "http://www.eurotalk.com") { NSWorkspace.shared.open(url) }
            return
        }
        if screen == "TForm_InsertCD" {
            switch event {
            case "BitBtn_BrowseClick":
                let panel = NSOpenPanel()
                panel.canChooseFiles = true; panel.canChooseDirectories = true
                panel.allowsMultipleSelection = false
                panel.allowedFileTypes = ["iso", "dmg"]
                if panel.runModal() == .OK, let url = panel.url {
                    root.find("Edit_Path")?.properties["Text"] = url.path
                    root.find("Edit_Path")?.properties["Caption"] = url.path
                }
                return
            case "BitBtn_OKClick":
                // Native resources are already packaged with the application;
                // accepting a selected image returns to the normal start flow.
                show("TForm_StartNew"); return
            case "BitBtn_CancelClick":
                show("TForm_StartNew"); return
            default: break
            }
        }
        if screen == "TForm_Link" {
            if event == "DIBBS_ButtonClick" {
                if let url = URL(string: "http://www.eurotalk.com") { NSWorkspace.shared.open(url) }
                return
            }
            if event == "DIBBS_ExitClick" { show("TForm_StartNew"); return }
        }
        if screen == "TForm_TypeName" {
            if event == "DIBBS_HelpClick" { showHelp(); return }
            if event == "DIBBS_ButtonClick" { completeNameSelection(); return }
            if event == "DIBBS_ExitClick" { show(typeNameFromRecords ? "TForm_Records" : "TForm_StartNew"); return }
        }
        if screen == "TForm_Screen" || screen == "TForm_Practice" {
            if event == "Recordmixer1Click" || event == "DIBButton_RecordClick" { togglePracticeRecording(); return }
            if event == "PlayMixer1Click" || event == "DIBButton_PlayClick" { playPracticeRecording(); return }
            if event.contains("ExitClick") { show("TForm_StartNew"); return }
        }
        if screen == "TForm_Debug", event == "Button_ClearClick" {
            root.find("ListBox1")?.properties["Items"] = []
            needsDisplay = true
            return
        }
        if screen == "TForm_Debug", event == "Button_SaveClick" {
            let panel = NSSavePanel()
            panel.nameFieldStringValue = "EuroTalk Debug.txt"
            panel.allowedFileTypes = ["txt"]
            if panel.runModal() == .OK, let url = panel.url {
                let values = (root.find("ListBox1")?.properties["Items"] as? [Any] ?? []).map { String(describing: $0) }
                try? values.joined(separator: "\n").data(using: .utf8)?.write(to: url)
            }
            return
        }
        if startScreen, event == "DIBBS_QuitClick" { NSApp.terminate(nil); return }
        if startScreen, event == "DIBBS_StartClick" {
            requestNewLearnerName()
            return
        }
        if startScreen, event == "DIBBS_InformationClick" { showStartInformation(); return }
        if startScreen, event == "DIBBS_BoxExitClick" { show("TForm_StartNew"); return }
        if startScreen, event == "DIBBS_LicenceClick" { showOriginalDocument("Licence.rtf",title:"Лицензия EuroTalk"); return }
        if startScreen, event == "DIBBS_ReadMeClick" { showOriginalDocument("PCReadMe.rtf",title:"О программе EuroTalk"); return }
        if startScreen, event == "DIBBS_iPodClick" { show("TForm_iPod"); return }
        if screen == "TForm_NewUser", event == "DIBBS_HelpClick" {
            // NewUser help (handler 00507f7c) plays 7help2, opens sheet 35,
            // and opens Menu directly with the profile created by TypeName.
            playStandaloneAudio("7help2.mp3")
            showHelp(page:35)
            if helpPanel != nil {
                afterHelpClosed = { [weak self] in
                    self?.show("TForm_Menu",explainMenu:true)
                }
            }
            return
        }
        if screen == "TForm_iPod", event == "DIBBS_CancelClick" { requestAudioExportCancellation(); return }
        if screen == "TForm_iPod", event == "DIBBS_MP3Click" || event == "DIBBS_iTunesClick" {
            // The original MP3 route opens its destination in Explorer after
            // conversion.  Keep iTunes' Music-friendly M4A route separate.
            exportCourseAudio(asMP3:event == "DIBBS_MP3Click",revealInFinder:true); return
        }
        if screen == "TForm_Menu", event == "DIBBS_WWWClick" {
            // The Windows handler builds the configured host with an explicit
            // "http://" prefix before ShellExecuteA; preserve that original
            // destination semantics on macOS.
            if let url = URL(string:"http://www.eurotalk.com") { NSWorkspace.shared.open(url) }
            return
        }
        if otherPractice && activatePractice(node) { return }
        if screen == "TForm_CountriesEasy" {
            if event == "FlagClick" { answerCountriesEasy(Int(node.number("Tag")) - 1); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayCountryQuestion(event.contains("MaleSpeaker") ? "m" : (event.contains("FemaleSpeaker") ? "f" : nil)) }; return
            }
        }
        if screen == "TForm_CountriesHard" {
            if event == "FlagClick" { answerCountriesHard(Int(node.number("Tag")) - 1); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayCountryHardQuestion(event.contains("MaleSpeaker") ? "m" : (event.contains("FemaleSpeaker") ? "f" : nil)) }; return
            }
        }
        if screen == "TForm_NumbersHard" {
            if event == "NumberClick" { answerNumbersHard(Int(node.number("Tag"))); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayNumbersHardQuestion(event.contains("MaleSpeaker") ? "m" : (event.contains("FemaleSpeaker") ? "f" : nil)) }; return
            }
        }
        if screen == "TForm_NumbersEasy" {
            if event == "ItemClick" { answerNumbersEasy(Int(node.number("Tag"))-1); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayNumbersEasyQuestion(event.contains("MaleSpeaker") ? "m" : (event.contains("FemaleSpeaker") ? "f" : nil)) }; return
            }
        }
        if screen == "TForm_TimeEasy" {
            if event == "ItemClick" { answerTimeEasy(Int(node.number("Tag"))-1); return }
            if event == "DIBButton_PlayClick" { if !gameBusy { sayTimeEasyQuestion() }; return }
        }
        if screen == "TForm_TimeHard" {
            if event == "ItemClick" { answerTimeHard(Int(node.number("Tag"))-1); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayTimeHardQuestion(event.contains("MaleSpeaker") ? "m" : (event.contains("FemaleSpeaker") ? "f" : nil)) }; return
            }
        }
        if screen == "TForm_BodyEasy" {
            if event == "ItemClick" { answerBodyEasy(Int(node.number("Tag"))-1); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayBodyEasyQuestion(event.contains("MaleSpeaker") ? "m" : (event.contains("FemaleSpeaker") ? "f" : nil)) }; return
            }
        }
        if screen == "TForm_ShoppingEasy" {
            if event == "ItemClick" { answerShoppingEasy(Int(node.number("Tag"))-1); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayShoppingEasyQuestion(event.contains("MaleSpeaker") ? "m" : (event.contains("FemaleSpeaker") ? "f" : nil)) }; return
            }
        }
        if screen == "TForm_WordsHard" {
            if event == "ImageClick" { answerWordsHard(Int(node.number("Tag")) - 1); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayWordsQuestion(event.contains("MaleSpeaker") ? "m" : (event.contains("FemaleSpeaker") ? "f" : nil)) }; return
            }
        }
        if screen == "TForm_WordsEasy" {
            if event == "WordClick" { answerWordsEasy(Int(node.number("Tag")) - 5); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayWordsQuestion() }; return
            }
        }
        if screen == "TForm_ColoursEasy" {
            if event == "ItemClick" { answerColoursEasy(Int(node.number("Tag"))-1); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayColoursQuestion(event.contains("MaleSpeaker") ? "m" : (event.contains("FemaleSpeaker") ? "f" : nil)) }; return
            }
        }
        if screen == "TForm_ColoursHard" {
            if event == "DIBButtonClick" { answerColoursHard(Int(node.number("Tag"))); return }
            if event == "DIBButton_PlayClick" { if !gameBusy { sayColoursHardQuestion() }; return }
        }
        if screen == "TForm_FoodEasy" {
            if event == "ItemClick" { answerEasyGame(Int(node.number("Tag"))-1); return }
            if event == "DIBButton_PlayClick" || event.contains("SpeakerClick") {
                if !gameBusy { sayEasyQuestion(event.contains("MaleSpeaker") ? "m" : (event.contains("FemaleSpeaker") ? "f" : nil)) }; return
            }
        }
        if ["TForm_FoodHard","TForm_BodyHard","TForm_ShoppingHard"].contains(screen) {
            if event == "ButtonClick" { answerHardGame(Int(node.number("Tag")) - 1); return }
            if event == "DIBButton_PlayClick" { if !gameBusy && gameQuestion < 10 { sayGameQuestion() }; return }
        }
        if screen == "TForm_FoodPractice" {
            if event == "DIBButton_RecordClick" { togglePracticeRecording(); return }
            if event == "DIBButton_PlayClick" { playPracticeRecording(); return }
            if event == "DIBButtonClick" {
                sequential = false; stopPracticeCapture(); selectFood(pageStart + Int(node.number("Tag")) - 1); return
            }
            if event == "DIBButton_LeftClick" || event == "DIBButton_RightClick" {
                stopPracticeAudio()
                pageStart = max(1, min(37, pageStart + (event.contains("Left") ? -18 : 18)))
                updateFoodPage(); return
            }
            if event == "DIBI_PictureClick" { sequential = false; playAlternatingFood(); return }
            if event == "EtCM_MaleSpeakerClick" || event == "EtCM_FemaleSpeakerClick" {
                sequential = false; playFood([event.contains("Female") ? "f" : "m"]); return
            }
            if event == "DIBButton_SeqClick" {
                if sequential { stopPracticeAudio() }
                else { sequential = true; advancePracticeSequence() }
                return
            }
        }
        if event == "SectClick" {
            let index = Int(node.number("Tag")) - 1
            if sections.indices.contains(index) { section = sections[index]; show("TForm_" + section + "Menu") }
        } else if event.contains("PracticeClick") { show("TForm_" + section + "Practice")
        } else if event.contains("SpeakClick") { show("TForm_Speak")
        } else if event.contains("EasyClick") && section == "Food" { show("TForm_FoodEasy")
        } else if event.contains("EasyClick") && ["Words","Phrases"].contains(section) { show("TForm_WordsEasy")
        } else if event.contains("EasyClick") && section == "Colours" { show("TForm_ColoursEasy")
        } else if event.contains("EasyClick") && section == "Countries" { show("TForm_CountriesEasy")
        } else if event.contains("HardClick") && section == "Food" { show("TForm_FoodHard")
        } else if event.contains("HardClick") && ["Words","Phrases"].contains(section) { show("TForm_WordsHard")
        } else if event.contains("HardClick") && section == "Countries" { show("TForm_CountriesHard")
        } else if event.contains("HardClick") && section == "Colours" { show("TForm_ColoursHard")
        } else if event.contains("HardClick") && section == "Numbers" { show("TForm_NumbersHard")
        } else if event.contains("EasyClick") && section == "Numbers" { show("TForm_NumbersEasy")
        } else if event.contains("EasyClick") && section == "Time" { show("TForm_TimeEasy")
        } else if event.contains("HardClick") && section == "Time" { show("TForm_TimeHard")
        } else if event.contains("EasyClick") && section == "Body" { show("TForm_BodyEasy")
        } else if event.contains("HardClick") && section == "Body" { show("TForm_BodyHard")
        } else if event.contains("EasyClick") && section == "Shopping" { show("TForm_ShoppingEasy")
        } else if event.contains("HardClick") && section == "Shopping" { show("TForm_ShoppingHard")
        } else if event.contains("EasyClick") || event.contains("HardClick") {
            // Keep the dispatcher data-driven for course variants added by a
            // future Talk Now disc.  The Finnish resources currently resolve
            // through the explicit routes above; this fallback still opens a
            // native form whenever its original DFM is present instead of
            // leaving the learner at a migration placeholder.
            let difficulty = event.contains("EasyClick") ? "Easy" : "Hard"
            let candidate = "TForm_" + section + difficulty
            if forms[candidate] != nil { show(candidate) }
        } else if event.contains("HelpClick") { showHelp()
        } else if event == "DIBBS_PrintClick" && screen.hasSuffix("Menu") { printStudySection()
        } else if event.contains("ActorClick") { show("TForm_Actor")
        } else if event.contains("AwardClick") { show("TForm_Award")
        } else if event.contains("LanguageClick") || event.contains("ChangeLangClick") { languageReturnScreen = screen; show("TForm_Language")
        } else if event.contains("RecordsClick") { show("TForm_Records")
        } else if event.contains("StartClick") { show("TForm_NewUser"); requestNewLearnerName()
        } else if event.contains("QuitClick") || event.contains("ExitClick") {
            if screen.hasSuffix("Practice") { recordPracticeProgress() }
            if screen == "TForm_QuizEasy" || screen == "TForm_QuizHard" { requestQuizExit(); return }
            if isNativeGame { requestNativeGameExit(); return }
            if screen == "TForm_Menu" { show("TForm_StartNew") }
            else if screen.hasSuffix("Menu") || ["TForm_Start", "TForm_StartNew", "TForm_MultiStart"].contains(screen) { show("TForm_Menu") }
            else { show("TForm_" + section + "Menu") }
        } else { notice("Эта функция оригинала ещё не подключена в проверочной сборке.") }
    }
    // Ported from 004e96bc, 004e98f4, 004e9c04/20/3c and 004e9d2c.
    // Food ordering in the original data table at 0054d838 is 1...41.
    func updateFoodPage() {
        for slot in 1...18 {
            guard let node = root.find("DIBButton\(slot)") else { continue }
            let id = pageStart + slot - 1
            node.properties["Visible"] = id <= 41
            if id <= 41, let a = food[String(id)]?["button"] { replaceAsset(slot + 5, a) }
        }
        root.find("DIBButton_Left")?.properties["Visible"] = pageStart > 1
        root.find("DIBButton_Right")?.properties["Visible"] = pageStart + 18 <= 41
        needsDisplay = true
    }
    func replaceAsset(_ index: Int, _ value: Any) {
        guard var array = lists["DIBVIL_General"], array.indices.contains(index) else { return }
        array[index] = value; lists["DIBVIL_General"] = array
    }
    func selectFood(_ id: Int, play: Bool = true) {
        guard (1...41).contains(id), let item = food[String(id)] else { return }
        if selectedFood != id { stopPracticeCapture() }
        selectedFood = id
        let newPage = ((id - 1) / 18) * 18 + 1
        if pageStart != newPage { pageStart = newPage; updateFoodPage() }
        for (index, key) in [(1,"source"),(2,"target"),(3,"picture")] {
            if let a = item[key] { replaceAsset(index, a) }
        }
        for name in ["DIBI_Source", "DIBI_Target", "DIBI_Picture"] { root.find(name)?.properties["Visible"] = true }
        root.find("DIBButton_Record")?.properties["Enabled"] = true
        root.find("DIBButton_Play")?.properties["Enabled"] = practiceRecordingURL().map { FileManager.default.fileExists(atPath:$0.path) } ?? false
        needsDisplay = true
        if play { playAlternatingFood() }
    }
    func playAlternatingFood() {
        guard selectedFood > 0 else { return }
        easyVoice = easyVoice == "m" ? "f" : "m"
        playFood([easyVoice])
    }
    func playFood(_ voices: [String]) {
        guard selectedFood > 0 else { return }
        guard practiceRecorder == nil else { return }
        // Invalidate pending microphone permission callbacks even before a player exists.
        stopPracticeCapture()
        // 004e7bea remembers explicit speaker choices for the next alternation.
        if let voice = voices.last { easyVoice = voice }
        audio?.stop(); audioGeneration += 1
        audioQueue = voices.map { "\($0)fd\(selectedFood).aif" }
        playNextAudio()
    }
    func stopCourseAudio() {
        audio?.delegate = nil; audio?.stop(); audio = nil
        audioQueue = []; audioCompletion = nil; sequential = false; audioGeneration += 1
        speakingVoice = nil
        for actor in actors.values { actor.set("Idle") }
    }
    func failCourseAudio(_ message:String) {
        stopCourseAudio(); gameBusy = false
        notice(message)
    }
    func playNextAudio() {
        guard !audioQueue.isEmpty else {
            if let done = audioCompletion { audioCompletion = nil; done(); return }
            if sequential && screen.hasSuffix("Practice") {
                // 004e8310 / 004e887c -> 004e8e34 advance on media completion.
                // The delegate already checked the player and generation.
                advancePracticeSequence()
            }
            return
        }
        do {
            let name = audioQueue.removeFirst()
            guard let url = sourceInstructionAudio(name) else {
                // A missing source-language instruction is silent in the
                // original. Continue the queue without substituting Russian.
                playNextAudio(); return
            }
            audio = try AVAudioPlayer(contentsOf: url)
            audio?.volume = playbackVolume
            if let previous = speakingVoice { actors[previous]?.set("Idle") }
            let voice = String(name.prefix(1)); speakingVoice = actors[voice] == nil ? nil : voice
            audio?.delegate = self
            guard audio?.play() == true else { failCourseAudio("Не удалось воспроизвести запись."); return }
            actors[voice]?.set(name.contains("yes") ? "Yes" : (name.contains("no") ? "No" : "Speak"), duration: audio?.duration ?? 0, player: audio)
        } catch { failCourseAudio("Не удалось прочитать запись: \(error.localizedDescription)") }
    }
    func beginVolumeDrag(at x: CGFloat) {
        guard let left = root.find("DIBI_Slider")?.properties["Left"] as? Double else { return }
        volumeGrabOffset = x - CGFloat(left)
    }

    func dragVolume(to x: CGFloat) {
        guard let offset = volumeGrabOffset else { return }
        let position = (x - offset - sliderMinimumX).rounded()
        guard (0...150).contains(position) else { return }
        updateVolumeSlider(Float(position) / 150)
    }

    func updateVolumeSlider(_ requested: Float) {
        courseVolume = min(1,max(0,requested))
        coursePreferences.set(courseVolume,forKey:"EuroTalkVolume")
        audio?.volume = playbackVolume; speakPlayer?.volume = playbackVolume; practicePlayer?.volume = playbackVolume
        root?.find("DIBI_Slider")?.properties["Left"] = Double(sliderMinimumX + CGFloat(Int((courseVolume * 150).rounded())))
        needsDisplay = true
    }
    // Recovered from the three DIBI_SliderMouseMove handlers: Menu runs
    // from x=432…582, while Language and Actor use x=427…577.
    var sliderMinimumX: CGFloat { screen == "TForm_Menu" ? 432 : 427 }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if player === practicePlayer {
            player.delegate = nil
            practicePlayer = nil
            root.find("DIBI_Playback")?.properties["Visible"] = false
            needsDisplay = true
            if !flag { notice("Воспроизведение записи прервано ошибкой.") }
            return
        }
        if player === speakPlayer {
            let completion = speakCompletion
            speakCompletion = nil
            speakPlayer = nil
            completion?(flag)
            return
        }
        guard player === audio else { return }
        guard flag else { failCourseAudio("Воспроизведение записи прервано ошибкой."); return }
        let generation = audioGeneration
        let actor = speakingVoice.flatMap { actors[$0] }
        let remaining = actor.map { $0.mode == "Speak" ? 0 : max(0, $0.end - $0.start - (ProcessInfo.processInfo.systemUptime - $0.began)) } ?? 0
        // Original waits for both the recorded sound and the reaction movie.
        DispatchQueue.main.asyncAfter(deadline: .now() + remaining) { [weak self] in
            guard let self = self, self.audioGeneration == generation else { return }
            if let voice = self.speakingVoice { self.actors[voice]?.set("Idle") }; self.speakingVoice = nil
            self.playNextAudio()
        }
    }
    // Port of FoodHard's ten-question state machine (0050332c–00503ab4).
    // Adaptive weights are restored and saved per learner and course section.
    var hardPrefix: String { section == "Body" ? "fg" : (section == "Shopping" ? "sh" : "fd") }
    func hardWeight(_ id: Int) -> Int {
        section == "Body" ? (bodyWeights[id] ?? 100) : (section == "Shopping" ? (shoppingWeights[id] ?? 100) : (weights[id] ?? 100))
    }
    func setHardWeight(_ id: Int, _ weight: Int) {
        if section == "Body" { bodyWeights[id] = weight }
        else if section == "Shopping" { shoppingWeights[id] = weight }
        else { weights[id] = weight }
    }
    func startHardGame(sectionName: String = "Food") {
        section = sectionName
        hardScreens = sectionName == "Body" ? bodyHardScreens : (sectionName == "Shopping" ? shoppingHardScreens : foodHardScreens)
        gameOrder = Array(hardScreens.indices)
        gameQuestion = 0; gameScore = 0; gameAsked = []; gameBusy = true
        easyPause { self.nextHardQuestion() }
    }
    func nextHardQuestion() {
        guard gameQuestion < gameOrder.count else { finishHardGame(); return }
        // 005033e8 removes one digit from "0123456789" before each
        // weighted target. Retain the played prefix for the displayed page.
        let index = lessonRandom.draw(in:gameQuestion..<gameOrder.count)
        let chosen = gameOrder.remove(at:index)
        gameOrder.insert(chosen, at:gameQuestion)
        let page = hardScreens[chosen]
        guard let buttons = page["buttons"] as? [[Int]], let background = page["background"] else { return }
        replaceAsset(0, background)
        if let button = page["button"] { replaceAsset(1,button) }
        gameChoices = buttons.map { $0[2] }
        for i in 0..<8 {
            let node = root.find("DIBBS_\(i+1)")
            node?.properties["Visible"] = i < buttons.count
            if i < buttons.count {
                node?.properties["Left"] = buttons[i][0]; node?.properties["Top"] = buttons[i][1]
                if let button = page["button"] as? [String: Any],
                   let width = button["width"] as? Int, let height = button["height"] as? Int {
                    node?.properties["Width"] = width / 4; node?.properties["Height"] = height
                }
            }
        }
        var candidates = gameChoices.filter { !gameAsked.contains($0) }
        if candidates.isEmpty { candidates = gameChoices }
        var draw = lessonRandom.draw(in: 0..<candidates.reduce(0) { $0 + hardWeight($1) })
        gameAnswer = candidates.last!
        for id in candidates {
            draw -= hardWeight(id)
            if draw < 0 { gameAnswer = id; break }
        }
        gameAsked.insert(gameAnswer); firstAttempt = true; gameBusy = true
        for n in ["DIBI_Tick", "DIBI_Cross", "DIBI_Score", "Label_EndScore"] { root.find(n)?.properties["Visible"] = false }
        root.find("EtCM_FemaleSpeaker")?.properties["Visible"] = true
        updateGameScore(); needsDisplay = true
        sayGameQuestion()
    }
    func later(_ delay: Double, _ action: @escaping () -> Void) {
        let delay = checkingFullScore ? 0.0 : delay
        let generation = gameGeneration
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self = self, self.isNativeGame, self.gameGeneration == generation else { return }
            if let wipe = self.menuWipe, wipe.effect == .right {
                let left = 0.5 - (ProcessInfo.processInfo.systemUptime - wipe.start)
                if left > 0 { self.later(left, action); return }
                self.menuWipe = nil
                self.needsDisplay = true
            }
            action()
        }
    }
    func gameAudio(_ names: [String], then: @escaping () -> Void) {
        if gameTesting { then(); return }
        audio?.stop(); audioGeneration += 1; audioQueue = names; audioCompletion = then; playNextAudio()
    }
    func sayGameQuestion() {
        guard gameQuestion < 10 else { return }
        gameBusy = true
        playNativeGameQuestion(["f\(hardPrefix)\(gameAnswer).aif"])
    }
    func updateGameScore() {
        root.find("Label_Score")?.properties["Caption"] = String(gameScore); needsDisplay = true
    }
    func answerHardGame(_ slot: Int) {
        guard !gameBusy, gameQuestion < 10, gameChoices.indices.contains(slot) else { return }
        gameHasAnswered = true
        stopCourseAudio()
        gameBusy = true
        let correct = gameChoices[slot] == gameAnswer
        if firstAttempt {
            let weight = hardWeight(gameAnswer)
            setHardWeight(gameAnswer,correct ? max(1, weight * 71 / 100) : min(800, weight * 2))
            firstAttempt = false
        }
        // The original FoodHard state handlers do not show Tick/Cross.
        if correct {
            playRightFeedback(voice: "f", mark: nil) {
                self.incrementGamePoints(5) {
                    self.gameQuestion += 1; self.nextHardQuestion()
                }
            }
        } else {
            playWrongFeedback(word: "f\(hardPrefix)\(gameChoices[slot]).aif", voice: "f", mark: nil) {
                self.sayGameQuestion()
            }
        }
    }
    private func clearCompletedRound() {
        for i in 1...8 { root.find("DIBBS_\(i)")?.properties["Visible"] = false }
        if screen == "TForm_ColoursEasy" {
            for i in 1...4 { root.find("DIBI_Colour\(i)")?.properties["Visible"] = false }
            for n in ["DIBI_Brush", "DIBI_Picture", "EtCM_MaleSpeaker", "EtCM_FemaleSpeaker"] { root.find(n)?.properties["Visible"] = false }
        }
        if screen == "TForm_ColoursHard" {
            root.find("DIBI_Big")?.properties["Visible"] = false
            root.find("DIBI_Camera")?.properties["Visible"] = false
        }
        if screen == "TForm_NumbersEasy" {
            for i in 1...4 { root.find("DIBI_Item\(i)")?.properties["Visible"] = false }
            for chip in numberChips { chip.properties["Visible"] = false }
        }
        if screen == "TForm_BodyEasy" {
            for i in 1...4 { root.find("DIBI_Item\(i)")?.properties["Visible"] = false }
            root.find("EtCM_Frank")?.properties["Visible"] = false
        }
        if screen == "TForm_ShoppingEasy" {
            for i in 1...4 { root.find("DIBI_Item\(i)")?.properties["Visible"] = false }
            root.find("DIBI_Drawer")?.properties["Visible"] = false
        }
        if screen == "TForm_WordsHard" {
            for i in 1...10 { root.find("DIBImage\(i)")?.properties["Visible"] = false }
            for n in ["DIBI_Target", "DIBI_TLIT", "DIBI_Lozenge"] { root.find(n)?.properties["Visible"] = false }
        }
        if screen == "TForm_WordsEasy" {
            for i in 1...8 { root.find("DIBI_Word\(i)")?.properties["Visible"] = false }
            for n in ["DIBI_Cover", "DIBI_Image"] { root.find(n)?.properties["Visible"] = false }
        }
        if screen == "TForm_CountriesEasy" {
            for i in 1...4 { root.find("DIBI_Flag\(i)")?.properties["Visible"] = false }
            for n in ["DIBI_Map", "DIBI_Screen"] { root.find(n)?.properties["Visible"] = false }
        }
        if screen == "TForm_CountriesHard" {
            for i in 1...4 { root.find("DIBI_Flag\(i)")?.properties["Visible"] = false }
            root.find("DIBI_Arm")?.properties["Visible"] = false
        }
    }

    func finishHardGame() {
        guard !gameShowingResult else { return }
        gameShowingResult = true
        stopCourseAudio()
        gameBusy = true
        recordGameResult()
        // SayWordExit/SpeakExit(-1) jumps straight to ShowScore without Next.
        // Picture Hard alone clears the answer strips in ShowScore (005039d8).
        let pictureHard = ["TForm_FoodHard","TForm_BodyHard","TForm_ShoppingHard"].contains(screen)
        if !gameQuitRequested || pictureHard { clearCompletedRound() }
        if screen == "TForm_FoodHard", let base = forms["TForm_FoodHard"]?["imageLists"] as? [String: [Any]], let background = base["DIBVIL_General"]?.first { replaceAsset(0, background) }
        if ["TForm_BodyHard","TForm_ShoppingHard"].contains(screen), let background = hardScreens.first?["base"] { replaceAsset(0,background) }
        for n in ["DIBI_Tick", "DIBI_Cross"] { root.find(n)?.properties["Visible"] = false }
        if screen == "TForm_WordsHard" {
            // Both actors remain on screen throughout the Windows score animation.
            root.find("DIBButton_Play")?.properties["Enabled"] = false
        } else if !gameQuitRequested {
            root.find("EtCM_FemaleSpeaker")?.properties["Visible"] = false
        }
        // Original FUN_004faf3c draws centered yellow text with a 5px black shadow
        // directly on ScoreFront, then FUN_004fb050 grows/spins it for 1000ms.
        for (name, x, y) in [("DIBI_Score", 359, 231), ("Label_EndScore", 436, 308)] {
            root.find(name)?.properties["Visible"] = true
            root.find(name)?.properties["Left"] = x; root.find(name)?.properties["Top"] = y
        }
        root.find("Label_EndScore")?.properties["Caption"] = String(gameScore)
        root.find("Label_EndScore")?.properties["Visible"] = false
        // Original ShowScore 004fb050 calls BringToFront at 004fb0f4.
        if let score = root.find("DIBI_Score") { bringToFront(score) }
        scoreAnimationStart = gameTesting ? nil : ProcessInfo.processInfo.systemUptime
        if !gameTesting {
            animateScore()
            later(1) {
                let isQuizEasy = self.screen == "TForm_QuizEasy"
                let isQuizHard = self.screen == "TForm_QuizHard"
                // SayScoreEntry SC selector 0 = male, 1 = female, 3 = alternate.
                let voice: String
                switch self.screen {
                case "TForm_QuizEasy", "TForm_QuizHard", "TForm_WordsEasy":
                    voice = "m"
                case "TForm_TimeEasy", "TForm_ColoursHard", "TForm_FoodHard", "TForm_BodyHard", "TForm_ShoppingHard":
                    voice = "f"
                default:
                    voice = self.easyVoice == "m" ? "f" : "m"
                }
                self.easyVoice = voice
                self.root.find(voice == "m" ? "EtCM_MaleSpeaker" : "EtCM_FemaleSpeaker")?.properties["Visible"] = true
                // The recovered state lists have separate thresholds: Quiz
                // Easy applauds only after the score recording, while Quiz
                // Hard switches to applause from 51 points onward.
                let scoreRecording = isQuizHard && self.gameScore >= 51
                    ? "applause.wav" : "\(voice)sc\(self.gameScore).aif"
                let shouldWellDone = isQuizEasy ? self.gameScore >= 45
                    : (isQuizHard ? self.gameScore >= 55 : self.gameScore >= 50)
                self.gameAudio([scoreRecording]) {
                    let complete = {
                        self.completeGameFinale()
                    }
                    let congratulate = {
                        if shouldWellDone { self.gameAudio(["7wdone.mp3"], then: complete) }
                        else { complete() }
                    }
                    // Quiz SayScoreExit enters Finished without an extra timer.
                    if isQuizEasy || isQuizHard { congratulate() }
                    else { self.later(1, congratulate) }
                }
            }
        }
        needsDisplay = true
    }
    func completeGameFinale() {
        guard isNativeGame else { return }
        let destination = "TForm_" + section + "Menu"
        show(destination)
        // Retain a completion signal for the asynchronous audio diagnostic.
        gameFinaleFinished = true
    }

    func animateScore() {
        needsDisplay = true
        if let start = scoreAnimationStart, ProcessInfo.processInfo.systemUptime - start < 1 {
            later(1.0 / 60) { self.animateScore() }
        }
    }
    func notice(_ message: String) {
        guard let window = window else { pendingNotice = message; return }
        let alert = NSAlert(); alert.messageText = "EuroTalk Finnish — Talk Now"; alert.informativeText = message
        alert.addButton(withTitle: "Понятно"); alert.beginSheetModal(for: window)
    }
    func exportSnapshot(to path: String) throws {
        let image = NSImage(size: NSSize(width: 1024, height: 768))
        let old = frame
        frame = NSRect(x: 0, y: 0, width: 1024, height: 768)
        layoutStartDocument()
        layoutSubtreeIfNeeded()
        image.lockFocusFlipped(true)
        displayIgnoringOpacity(bounds, in: NSGraphicsContext.current!)
        image.unlockFocus()
        frame = old
        layoutStartDocument()
        guard let tiff = image.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff), let data = rep.representation(using: .png, properties: [:]) else { return }
        try data.write(to: URL(fileURLWithPath: path))
    }
}

final class Delegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var course: CourseView!
    func applicationDidFinishLaunching(_ notification: Notification) {
        do {
            guard let resources = Bundle.main.resourceURL else { throw NSError(domain: "EuroTalk", code: 2) }
            course = try CourseView(resources: resources)
            window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1024, height: 768), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
            window.title = "EuroTalk Finnish — Talk Now"
            window.contentAspectRatio = NSSize(width: 1024, height: 768)
            window.minSize = NSSize(width: 640, height: 500)
            window.contentView = course; window.center()
            let menu = NSMenu(); let appItem = NSMenuItem(); menu.addItem(appItem)
            let appMenu = NSMenu(); appItem.submenu = appMenu
            appMenu.addItem(withTitle: "Завершить EuroTalk", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
            NSApp.mainMenu = menu
            let editItem = NSMenuItem()
            let editMenu = NSMenu(title:"Правка")
            editMenu.addItem(withTitle:"Вырезать",action:#selector(NSText.cut(_:)),keyEquivalent:"x")
            editMenu.addItem(withTitle:"Копировать",action:#selector(NSText.copy(_:)),keyEquivalent:"c")
            editMenu.addItem(withTitle:"Вставить",action:#selector(NSText.paste(_:)),keyEquivalent:"v")
            editMenu.addItem(.separator())
            editMenu.addItem(withTitle:"Выделить всё",action:#selector(NSText.selectAll(_:)),keyEquivalent:"a")
            editItem.submenu = editMenu; menu.addItem(editItem)
            let args = CommandLine.arguments
            if args.contains("--number-spin-test") {
                try course.checkNumberSpin()
                fflush(stdout); exit(0)
            }
            if args.contains("--game-feedback-test") {
                try course.runGameFeedbackChecks()
                fflush(stdout); exit(0)
            }
            if args.contains("--shuffle-motion-test") {
                try course.checkShuffleMotion()
                fflush(stdout); exit(0)
            }
            if args.contains("--food-pot-test") {
                try course.checkFoodPot()
                fflush(stdout); exit(0)
            }
            if args.contains("--food-feedback-test") {
                try course.runFoodFeedbackChecks()
                fflush(stdout); exit(0)
            }
            if args.contains("--translation-test") {
                try course.runTranslationChecks()
                fflush(stdout); exit(0)
            }
            if args.contains("--number-import-test") {
                try course.runNumberImportChecks()
                fflush(stdout); exit(0)
            }
            if args.contains("--learn-label-test") {
                try course.runLearnLabelChecks()
                fflush(stdout); exit(0)
            }
            if args.contains("--reaction-test") {
                try course.checkSpeechCues()
                try course.runReactionChecks()
                fflush(stdout); exit(0)
            }
            if args.contains("--settings-restart-test") || args.contains("--settings-reopen-test") {
                try course.checkSettingsRestart(reopening:args.contains("--settings-reopen-test"))
                fflush(stdout); NSApp.terminate(nil); return
            }
            if args.contains("--presenter-render-test") {
                try course.checkPresenterRender()
                fflush(stdout); exit(0)
            }
            if args.contains("--speech-clock-test") {
                try course.checkSpeechClock()
                fflush(stdout); exit(0)
            }
            if args.contains("--actor-route-test") {
                try course.checkActorRoutes()
                fflush(stdout); exit(0)
            }
            if args.contains("--game-voice-test") {
                try course.runGameVoiceChecks()
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of:"--certificate-pdf-test"), args.count > i+1 {
                try course.checkCertificatePDF(in:URL(fileURLWithPath:args[i+1]))
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of:"--study-pdf-test"), args.count > i+1 {
                try course.checkStudyPDF(in:URL(fileURLWithPath:args[i+1]))
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of:"--records-pdf-test"), args.count > i+1 {
                try course.checkRecordsPDF(in:URL(fileURLWithPath:args[i+1]))
                fflush(stdout); exit(0)
            }
            if args.contains("--journey-test") {
                try course.runJourneyProcesses()
                fflush(stdout); exit(0)
            }
            if args.contains("--journey-first-test") || args.contains("--journey-reopen-test") {
                try course.checkJourney(reopening:args.contains("--journey-reopen-test"))
                fflush(stdout); exit(0)
            }
            if args.contains("--profile-delete-test") {
                try course.checkProfileDeletion()
                fflush(stdout); exit(0)
            }
            if args.contains("--profile-updated-test") {
                guard course.playbackVolume == 0, course.learnerProfiles.count == 15,
                      course.currentLearner?.name == "Äiti 11", course.currentLearner?.sessions == 3,
                      course.currentLearner?.total == 110,
                      course.currentLearner?.adaptiveWeights?["Words"]?["7"] == 275 else {
                    throw NSError(domain:"UpdatedProfile",code:11)
                }
                print("Updated app restored selected learner, scores, sessions and weights")
                fflush(stdout); exit(0)
            }
            if args.contains("--profile-upgrade-test") || args.contains("--profile-restart-test") || args.contains("--profile-reopen-test") {
                try course.checkProfileRestart(reopening:args.contains("--profile-reopen-test"))
                fflush(stdout); exit(0)
            }
            if args.contains("--name-keyboard-test") {
                try course.checkNameKeyboard()
                fflush(stdout); exit(0)
            }
            if args.contains("--help-routes-test") {
                try course.checkHelpRoutes()
                fflush(stdout); exit(0)
            }
            if args.contains("--help-pages-test") {
                try course.checkHelpPages()
                fflush(stdout); exit(0)
            }
            if args.contains("--help-modal-test") {
                try course.runHelpModalChecks()
                fflush(stdout); exit(0)
            }
            if args.contains("--full-score-test") || args.contains("--lesson-retry-test") {
                try course.checkFullScore(retries:args.contains("--lesson-retry-test"))
                fflush(stdout); exit(0)
            }
            if args.contains("--panel-transition-test") || args.contains("--login-transition-test") {
                try course.checkPanelTransitions()
                fflush(stdout); exit(0)
            }
            if args.contains("--lesson-wipe-test") {
                try course.checkLessonWipes()
                fflush(stdout); exit(0)
            }
            if args.contains("--menu-wipe-test") {
                try course.checkMenuWipe()
                fflush(stdout); exit(0)
            }
            if args.contains("--score-flip-test") {
                try course.checkScoreFlip()
                fflush(stdout); exit(0)
            }
            if args.contains("--game-result-test") {
                try course.runGameResultChecks()
                NSApp.terminate(nil); return
            }
            if args.contains("--quiz-retry-test") {
                try course.checkQuizRetries()
                fflush(stdout); exit(0)
            }
            if args.contains("--quiz-save-test") {
                try course.runQuizResultChecks()
                NSApp.terminate(nil); return
            }
            if args.contains("--microphone-capture-test") {
                try course.runMicrophoneChecks()
                // Capture callbacks ran a nested run loop during launch.
                // Once cleanup completes, end this diagnostic deterministically.
                fflush(stdout); exit(0)
            }
            if args.contains("--microphone-status-test") {
                let status = AVCaptureDevice.authorizationStatus(for:.audio)
                let labels: [AVAuthorizationStatus:String] = [.notDetermined:"notDetermined",.restricted:"restricted",.denied:"denied",.authorized:"authorized"]
                print("Microphone authorization: \(labels[status] ?? "unknown"). No permission requested and no audio captured.")
                NSApp.terminate(nil); return
            }
            if args.contains("--game-exit-test") {
                try course.runGameExitChecks()
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of: "--document-layout-test"), args.count > i+1 {
                try course.runDocumentLayoutChecks(to: URL(fileURLWithPath: args[i+1]))
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of:"--award-voice-test"), args.count > i+1 {
                try course.runAwardVoiceChecks(to:URL(fileURLWithPath:args[i+1]))
                fflush(stdout); exit(0)
            }
            if args.contains("--language-greeting-test") {
                try course.runLanguageGreetingChecks()
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of: "--export-layout-test"), args.count > i+1 {
                try course.runExportLayoutChecks(to: URL(fileURLWithPath: args[i+1]))
                NSApp.terminate(nil); return
            }
            if args.contains("--modal-button-test") {
                try course.runModalButtonChecks()
                NSApp.terminate(nil); return
            }
            if args.contains("--topic-menu-test") {
                try course.checkTopicMenus()
                fflush(stdout); exit(0)
            }
            if args.contains("--quiz-menu-test") {
                try course.runQuizMenuChecks()
                NSApp.terminate(nil); return
            }
            if args.contains("--quiz-reentry-test") {
                try course.checkQuizReentry()
                fflush(stdout); exit(0)
            }
            if args.contains("--quiz-learning-test") {
                try course.runQuizLearningChecks()
                NSApp.terminate(nil); return
            }
            if args.contains("--quiz-timeout-test") || args.contains("--quiz-change-test") {
                try course.checkTimedSpreads(checkTransition: args.contains("--quiz-change-test"))
                fflush(stdout); exit(0)
            }
            if args.contains("--quiz-memory-turn-test") {
                try course.checkMemoryTurns()
                fflush(stdout); exit(0)
            }
            if args.contains("--quiz-deal-test") {
                try course.checkQuizDealTiming()
                fflush(stdout); exit(0)
            }
            if args.contains("--quiz-clock-test") {
                try course.runQuizClockChecks()
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of:"--quiz-finale-test"), args.count > i+1 {
                try course.runQuizFinaleChecks(to:URL(fileURLWithPath:args[i+1]))
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of:"--quiz-round-test"), args.count > i+1 {
                try course.runQuizRoundChecks(to:URL(fileURLWithPath:args[i+1]))
                NSApp.terminate(nil); return
            }
            if args.contains("--narration-restart-test") || args.contains("--narration-reopen-test") {
                try course.checkNarrationRestart(reopening:args.contains("--narration-reopen-test"))
                fflush(stdout); exit(0)
            }
            if args.contains("--narration-test") {
                try course.runNarrationChecks()
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of:"--game-layout-test"), args.count > i+1 {
                let folder = URL(fileURLWithPath:args[i+1])
                try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
                for topic in ["Words","Phrases","Food","Body","Shopping","Countries","Colours","Numbers","Time"] {
                    for mode in ["Easy","Hard"] {
                        course.gameTesting = true
                        course.section = topic
                        course.show("TForm_\(topic)Menu")
                        course.activate(course.root.find("DIBBS_\(mode)")!)
                        let deadline = Date().addingTimeInterval(5)
                        while course.gameBusy && Date() < deadline {
                            RunLoop.current.run(until:Date().addingTimeInterval(0.02))
                        }
                        guard !course.gameBusy && course.isNativeGame else { throw NSError(domain:"GameLayout."+topic+mode,code:1) }
                        try course.exportSnapshot(to:folder.appendingPathComponent(topic+"-"+mode+".png").path)
                        let events = ["ItemClick","FlagClick","ImageClick","WordClick","NumberClick","ButtonClick","DIBButtonClick"]
                        if topic == "Countries" && mode == "Hard" {
                            let center = NSPoint(x:513,y:718)
                            let hit = course.hitRegions.reversed().first { $0.1.contains(center) && course.canActivate($0.0) }
                            guard hit?.0.name == "DIBButton_Play" else {
                                throw NSError(domain:"GameLayout.CountriesHard.Replay",code:4)
                            }
                        }
                        let answers = course.hitRegions.filter { events.contains($0.0.string("OnClick")) }
                        let expected: Int
                        switch (topic,mode) {
                        case ("Numbers","Hard"): expected = 20
                        case ("Colours","Hard"): expected = 12
                        case ("Countries",_), ("Food","Easy"): expected = 8
                        default: expected = course.gameChoices.count
                        }
                        guard answers.count == expected && expected > 0 else {
                            throw NSError(domain:"GameLayout.\(topic).\(mode).count.\(answers.count).expected.\(expected)",code:2)
                        }
                        for (node,rect) in answers {
                            let centre = NSPoint(x:rect.midX,y:rect.midY)
                            let hit = course.hitRegions.reversed().first { $0.1.contains(centre) && course.canActivate($0.0) }?.0
                            guard hit === node else {
                                throw NSError(domain:"GameLayout.\(topic).\(mode).\(node.name).blockedBy.\(hit?.name ?? "none")",code:3)
                            }
                        }
                        if ProcessInfo.processInfo.environment["EUROTALK_COMPARE_SPEAKERS"] == "1" {
                            let speakers = ["EtCM_MaleSpeaker","EtCM_FemaleSpeaker"].compactMap { course.root.find($0) }.filter { $0.visible }
                            let base = folder.appendingPathComponent(topic+"-"+mode)
                            let areas = answers.map { node,r in
                                [node.name,String(Double(r.minX)),String(Double(r.minY)),String(Double(r.maxX)),String(Double(r.maxY))]
                            }
                            try JSONEncoder().encode(areas).write(to:base.appendingPathExtension("json"))
                            for speaker in speakers { speaker.properties["Visible"] = false }
                            defer { for speaker in speakers { speaker.properties["Visible"] = true } }
                            try course.exportSnapshot(to:base.path+"-hidden.png")
                            print(topic,mode,speakers.map { $0.name })
                        }
                        if mode == "Easy" && ["Food","Countries"].contains(topic) {
                            let pictures = answers.map { $0.0 }.filter { $0.name.hasPrefix("DIBI_") }
                            let buttons = answers.map { $0.0 }.filter { $0.name.hasPrefix("DIBBS_") }.sorted { $0.number("Left") < $1.number("Left") }
                            guard pictures.count == 4 && buttons.count == 4 else { throw NSError(domain:"ShuffleControls",code:1) }
                            let homes = pictures.map { $0.number("Left") }.sorted()
                            var checked = 0
                            func checkPermutation(_ order: [Int]) throws {
                                if order.count < 4 {
                                    for n in 0..<4 where !order.contains(n) { try checkPermutation(order+[n]) }
                                    return
                                }
                                if topic == "Food" { course.shuffleEasyItems(destinations:order) }
                                else { course.lowerCountryScreen(destinations:order) }
                                for picture in pictures {
                                    let source = Int(picture.number("Tag"))-1
                                    let destination = order[source]
                                    guard picture.number("Left") == homes[destination],
                                          buttons[destination].number("Tag") == picture.number("Tag"),
                                          buttons[destination].string("OnClick") == picture.string("OnClick") else {
                                        throw NSError(domain:"ShuffleMismatch."+topic,code:2)
                                    }
                                    checked += 1
                                }
                            }
                            try checkPermutation([])
                            print(topic,checked,"picture/button pairings checked")
                        }
                        print(topic,mode,answers.count,"answer centres reachable")
                        fflush(stdout)
                    }
                }
                print("Captured all 18 playable question layouts with introductory audio skipped")
                fflush(stdout); exit(0)
            }
            if args.contains("--colour-finale-test") {
                try course.checkColourFinale()
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of:"--number-rounds-test"), args.count > i+1 {
                try course.checkNumberRounds(in:URL(fileURLWithPath:args[i+1]))
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of:"--time-rounds-test"), args.count > i+1 {
                try course.checkTimeRounds(in:URL(fileURLWithPath:args[i+1]))
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of:"--scene-rounds-test"), args.count > i+1 {
                try course.checkSceneRounds(in:URL(fileURLWithPath:args[i+1]))
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of:"--word-rounds-test"), args.count > i+1 {
                try course.checkWordRounds(in:URL(fileURLWithPath:args[i+1]))
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(where: { ["--words-layout-test","--actor-overlay-test"].contains($0) }), args.count > i+1 {
                let folder = URL(fileURLWithPath:args[i+1])
                try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
                for topic in ["Words","Phrases"] {
                    course.section = topic
                    course.show("TForm_\(topic)Menu")
                    course.activate(course.root.find("DIBBS_Easy")!)
                    let deadline = Date().addingTimeInterval(45)
                    var captured = 0
                    while captured < 5 && Date() < deadline {
                        RunLoop.current.run(until:Date().addingTimeInterval(0.02))
                        let question = captured == 4
                        let voice = question ? "m" : "f"
                        guard course.root.find("DIBI_Cover")?.visible == question,
                              course.root.find("DIBI_Word\(captured+1)")?.visible == true,
                              let player = course.audio, player.isPlaying, player.currentTime > 0.05 else { continue }
                        let id = question ? course.gameAnswer : course.gameChoices[captured]
                        guard course.speakingVoice == voice,
                              course.root.find("EtCM_MaleSpeaker")?.visible == question,
                              course.root.find("EtCM_FemaleSpeaker")?.visible == !question,
                              player.url?.lastPathComponent == "\(voice)\(course.wordsPrefix)\(id).aif",
                              let actor = course.actors[voice], actor.mode == "Speak",
                              actor.image() != nil, abs(actor.currentFrameIndex - actor.frameIndex(elapsed:player.currentTime)) <= 1
                        else { throw NSError(domain:"WordsLayout."+topic,code:captured+1) }
                        let phase = question ? "question" : (captured == 3 ? "preview" : "preview-\(captured+1)")
                        try course.exportSnapshot(to:folder.appendingPathComponent(topic+"-"+phase+".png").path)
                        if args[i] == "--actor-overlay-test" {
                            let speaker = course.root.find(question ? "EtCM_MaleSpeaker" : "EtCM_FemaleSpeaker")!
                            speaker.properties["Visible"] = false
                            defer { speaker.properties["Visible"] = true }
                            try course.exportSnapshot(to:folder.appendingPathComponent(topic+"-"+phase+"-hidden.png").path)
                        }
                        if topic == "Words" && captured >= 3 && args[i] == "--actor-overlay-test" {
                            try course.exportSnapshot(to:folder.appendingPathComponent(voice+"-words-easy.png").path)
                        }
                        captured += 1
                    }
                    guard captured == 5 else { throw NSError(domain:"WordsLayout.timeout."+topic,code:captured) }
                }
                print("Verified 8 live previews and 2 prompts with matching speakers, files and audio clocks")
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of:"--name-entry-test"), args.count > i+1 {
                try course.runNameEntryChecks(to:URL(fileURLWithPath:args[i+1]))
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of:"--button-state-test"), args.count > i+1 {
                try course.captureButtonStates(to:URL(fileURLWithPath:args[i+1]))
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of:"--label-test"), args.count > i+1 {
                try course.runLabelChecks(to:URL(fileURLWithPath:args[i+1]))
                NSApp.terminate(nil); return
            }
            if args.contains("--practice-pointer-test") {
                try course.checkPracticePointers()
                NSApp.terminate(nil); return
            }
            if args.contains("--practice-cycle-test") {
                try course.checkPracticeCycles()
                NSApp.terminate(nil); return
            }
            if args.contains("--interaction-test") {
                try course.runInteractionChecks()
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of:"--learner-store-test"), args.count > i+1 {
                try LearnerStore.runChecks(in:URL(fileURLWithPath:args[i+1]))
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of:"--recording-test"), args.count > i+1 {
                try RecordingTransaction.runChecks(in:URL(fileURLWithPath:args[i+1]))
                try course.checkRecordingIsolation()
                NSApp.terminate(nil); return
            }
            if args.contains("--comparison-recovery-test") {
                try course.checkComparisonRecovery()
                fflush(stdout); exit(0)
            }
            if args.contains("--comparison-strips-test") {
                try course.checkComparisonStrips()
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of:"--speak-test"), args.count > i+1 {
                try course.runSpeakChecks(to:URL(fileURLWithPath:args[i+1]))
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of:"--export-test"), args.count > i+1 {
                try course.runAudioExportChecks(to:URL(fileURLWithPath:args[i+1]))
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of:"--language-test"), args.count > i+1 {
                func require(_ value:Bool,_ message:String) throws {
                    if !value { throw NSError(domain:"LanguageCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
                }
                let folder = URL(fileURLWithPath:args[i+1])
                try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
                course.selectSourceLanguage(1)
                course.show("TForm_Language")
                try require(course.languagePixelOffset == 0 && course.root.find("DIBI_Cursor")?.number("Top") == 392,"American first row")
                try course.exportSnapshot(to:folder.appendingPathComponent("language-american.png").path)
                let lastPage = course.installedSourceIDs.count - 7
                try require(lastPage == 103,"Finnish disc language count")
                for row in Array(stride(from:7,through:lastPage,by:7)) + [lastPage] {
                    course.scrollLanguages(by:row-course.languageScrollRow)
                    try require(course.languagePixelOffset == row*30,"Language row offset")
                    try course.exportSnapshot(to:folder.appendingPathComponent("language-row-\(row).png").path)
                }
                course.selectSourceLanguage(2)
                try require(course.selectedSourceLanguage == 2,"English source language selected")
                course.show("TForm_Language")
                let up = course.root.find("DIBBS_Up")!, down = course.root.find("DIBBS_Down")!
                try require(course.languageScrollRow == 1 && course.languagePixelOffset == 30,"Selected English starts at top")
                course.scrollLanguages(by:-1)
                try require(!course.canActivate(up) && course.canActivate(down),"Top arrow disabled")
                try course.exportSnapshot(to:folder.appendingPathComponent("language-top.png").path)
                course.beginLanguageScroll(1)
                try require(course.languageScrollRow == 1,"Arrow steps immediately")
                RunLoop.current.run(until:Date().addingTimeInterval(0.18))
                try require((1..<30).contains(course.languagePixelOffset),"First step moves progressively")
                RunLoop.current.run(until:Date().addingTimeInterval(0.30))
                try require(course.languageScrollRow >= 2,"Held arrow repeats")
                course.endLanguageScroll()
                let stoppedRow = course.languageScrollRow
                RunLoop.current.run(until:Date().addingTimeInterval(0.16))
                try require(course.languageScrollRow == stoppedRow,"Released arrow stops")
                course.scrollLanguages(by:10000)
                try require(course.languageScrollRow == course.installedSourceIDs.count-7,"Language bottom boundary")
                try require(course.canActivate(up) && !course.canActivate(down),"Bottom arrow disabled")
                course.selectSourceLanguage(course.installedSourceIDs.last!)
                try require(course.root.find("DIBI_Cursor")?.number("Top") == 572,"Last row cursor")
                try course.exportSnapshot(to:folder.appendingPathComponent("language-bottom.png").path)
                course.selectSourceLanguage(2)
                course.scrollLanguages(by:-10000)
                try require(course.languageScrollRow == 0,"Language top boundary")
                course.beginLanguageScroll(1); course.show("TForm_Menu")
                try require(course.languageScrollDirection == 0,"Navigation cancels held arrow")
                course.show("TForm_Menu")
                try course.exportSnapshot(to:folder.appendingPathComponent("english-menu.png").path)
                try require(course.helpContent() != nil,"English menu help loaded")
                course.section = "Food"; course.show("TForm_FoodPractice"); course.selectFood(1,play:false)
                try course.exportSnapshot(to:folder.appendingPathComponent("english-food.png").path)
                let target = course.food["1"]?["target"] as? [String:Any] ?? [:]
                let original = NSImage(contentsOf:resources.appendingPathComponent("assets/" + (target["file"] as? String ?? "")))
                try require(course.localizedSourceImage(target,fallback:original) === original,"Finnish target artwork is unchanged")
                func capturePrint(_ view:NSView,_ name:String,page:Int = 0) throws {
                    let image = NSImage(size:NSSize(width:595,height:842))
                    image.lockFocusFlipped(true)
                    let offset = NSAffineTransform(); offset.translateX(by:0,yBy:-CGFloat(page)*842); offset.concat()
                    view.draw(NSRect(x:0,y:CGFloat(page)*842,width:595,height:842)); image.unlockFocus()
                    guard let tiff = image.tiffRepresentation,let rep = NSBitmapImageRep(data:tiff),
                          let png = rep.representation(using:.png,properties:[:]) else { throw NSError(domain:"PrintCheck",code:1) }
                    try png.write(to:folder.appendingPathComponent(name))
                }
                guard let lists = (course.forms["TForm_Print"] ?? course.forms["TForm_FoodPrint"])?["imageLists"] as? [String:Any],
                      let raw = lists["DIBVIL_General"] as? [Any] else { throw NSError(domain:"PrintCheck",code:2) }
                let catalogs = course.safePrintCatalog()
                var pages = 0, entries = 0
                for topic in course.sections.dropLast() {
                    guard let catalog = catalogs[topic] else { throw NSError(domain:"PrintCheck",code:3) }
                    let view = EuroTalkStudyPrintView(resources:resources,layout:raw.compactMap { $0 as? [String:Any] },catalog:catalog,section:topic)
                    var rendered = [String]()
                    view.localize = { asset, image in
                        if let file = asset["file"] as? String { rendered.append(file) }
                        return self.course.localizedSourceImage(asset,fallback:image)
                    }
                    for page in 0..<view.pageCount {
                        rendered.removeAll()
                        let name = topic == "Food" && page == 0 ? "english-food-print.png" :
                            topic == "Food" && page == view.pageCount-1 ? "english-food-last.png" :
                            "english-\(topic)-\(page+1).png"
                        try capturePrint(view,name,page:page)
                        let slice = view.items.dropFirst(page*10).prefix(10)
                        let expected = slice.flatMap { item in ["picture","target","source"].compactMap { (item[$0] as? [String:Any])?["file"] as? String } }
                        let files = Set(expected)
                        try require(expected.count == slice.count*3 && rendered.filter { files.contains($0) } == expected,"Printed artwork "+name)
                        pages += 1
                        entries += slice.count
                    }
                }
                try require(pages == 31 && entries == 274,"All English dictionary pages")
                print("Rendered 31 dictionary pages with all 274 picture and label triples.")
                let learner = LearnerProfile(id:"print-check",name:"Print check",createdAt:Date(),lastUsed:Date(),sessions:1,bestScores:["TForm_FoodEasy":950])
                let certificate = EuroTalkCertificateView(resources:resources,assets:course.awardResources(),learner:learner,medal:"bronze")
                certificate.localize = { self.course.localizedSourceImage($0,fallback:$1) }
                try capturePrint(certificate,"english-certificate.png")
                let thresholds = [899,900,1199,1200,1499,1500]
                let learners = (0..<29).map { index in
                    LearnerProfile(id:"records-check-\(index)",name:index == 0 ? String(repeating:"Long learner name ",count:8) : "Learner \(index+1)",createdAt:Date(),lastUsed:Date(),sessions:1,bestScores:["TForm_FoodEasy":thresholds[index % thresholds.count]])
                }
                let records = EuroTalkRecordsPrintView(resources:resources,images:course.learnerRecordsPrintImages(),learners:learners)
                records.localize = { self.course.localizedSourceImage($0,fallback:$1) }
                try require(records.pageCount == 2,"29 records paginate across two pages")
                try capturePrint(records,"english-records-first.png")
                try capturePrint(records,"english-records-last.png",page:1)
                let emptyRecords = EuroTalkRecordsPrintView(resources:resources,images:course.learnerRecordsPrintImages(),learners:[])
                emptyRecords.localize = { self.course.localizedSourceImage($0,fallback:$1) }
                try capturePrint(emptyRecords,"english-records-empty.png")
                course.selectSourceLanguage(7); course.show("TForm_Menu")
                try course.exportSnapshot(to:folder.appendingPathComponent("russian-menu.png").path)
                print("Language checks passed: English/Russian selection, help and preserved Finnish target.")
                NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of:"--practice-audio-test"), args.count > i+1 { startPracticeAudioCheck(target:URL(fileURLWithPath:args[i+1])); return }
            if let i = args.firstIndex(of:"--finale-test"), args.count > i+1 {
                let target = URL(fileURLWithPath:args[i+1]); course.gameTesting = true
                course.show("TForm_FoodEasy"); course.gameTesting = false
                course.easyCollected = Array(1...10); course.gameQuestion = 10; course.gameScore = 50
                course.showEasyPot()
                let finalScore = course.gameScore
                let started = ProcessInfo.processInfo.systemUptime
                Timer.scheduledTimer(withTimeInterval:0.05,repeats:true) { timer in
                    let elapsed = ProcessInfo.processInfo.systemUptime-started
                    if self.course.gameFinaleFinished || elapsed > 90 {
                        timer.invalidate()
                        let result: [String:Any] = ["status":self.course.gameFinaleFinished ? "passed" : "failed", "elapsedSeconds":elapsed,"score":finalScore,"returnScreen":self.course.screen,"realCauldronScoreAndCongratulations":true]
                        if let data = try? JSONSerialization.data(withJSONObject:result,options:.prettyPrinted) { try? data.write(to:target) }
                        NSApp.terminate(nil)
                    }
                }
                return
            }
            if let i = args.firstIndex(of: "--timed-test"), args.count > i+1 {
                let target = URL(fileURLWithPath:args[i+1])
                course.show("TForm_FoodEasy")
                let started = ProcessInfo.processInfo.systemUptime
                var answered = false
                Timer.scheduledTimer(withTimeInterval:0.05,repeats:true) { timer in
                    if !answered && !self.course.gameBusy {
                        answered = true
                        self.course.answerEasyGame(self.course.gameChoices.firstIndex(of:self.course.gameAnswer)!)
                    }
                    let elapsed = ProcessInfo.processInfo.systemUptime - started
                    if self.course.gameQuestion == 1 || elapsed > 60 {
                        timer.invalidate()
                        let ok = self.course.gameQuestion == 1 && self.course.gameScore == 5
                        let result: [String:Any] = ["status":ok ? "passed" : "failed", "elapsedSeconds":elapsed,"question":self.course.gameQuestion,"score":self.course.gameScore,"realAudioAndTimers":true]
                        if let data = try? JSONSerialization.data(withJSONObject:result,options:.prettyPrinted) { try? data.write(to:target) }
                        NSApp.terminate(nil)
                    }
                }
                return
            }
            if let i = args.firstIndex(of:"--practice-scroll-test"), args.count > i+1 {
                try runScrollChecks(folder:URL(fileURLWithPath:args[i+1]))
                fflush(stdout); exit(0)
            }
            if let i = args.firstIndex(of: "--self-test"), args.count > i+1 {
                try runChecks(folder: URL(fileURLWithPath: args[i+1])); try runPracticeChecks(folder: URL(fileURLWithPath: args[i+1])); NSApp.terminate(nil); return
            }
            if let i = args.firstIndex(of: "--snapshot"), args.count > i+2 {
                let name = args[i+1]
                if ["TForm_HelpDlg", "TDeleteDlg"].contains(name) {
                    throw NSError(domain:"EuroTalk.Snapshot", code:2,
                                  userInfo:[NSLocalizedDescriptionKey:"\(name) is modal and requires a parent screen"])
                }
                if ["StartInformation", "StartReadMe", "StartLicence"].contains(name) {
                    course.show("TForm_StartNew")
                    if name == "StartInformation" { course.showStartInformation() }
                    else { course.showStartDocument(name == "StartReadMe" ? "PCReadMe.rtf" : "Licence.rtf") }
                    course.layoutSubtreeIfNeeded()
                } else { course.show(name) }
                try course.exportSnapshot(to: args[i+2]);NSApp.terminate(nil);return
            }
            window.makeKeyAndOrderFront(nil);NSApp.activate(ignoringOtherApps: true)
            if let message = course.pendingNotice {
                course.pendingNotice = nil
                DispatchQueue.main.async { self.course.notice(message) }
            }
        } catch {
            fputs("EuroTalk: \(error)\n", stderr)
            if diagnosticLaunch { exit(1) }
            NSApp.terminate(nil)
        }
    }
    func runChecks(folder: URL) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        func require(_ condition: Bool, _ message: String) throws {
            if !condition { throw NSError(domain: "EuroTalk.Test", code: 1, userInfo: [NSLocalizedDescriptionKey: message]) }
        }
        // CourseView opens through the real StartNew flow.  The regression
        // suite starts from the first course-menu route explicitly so its
        // menu assertions do not depend on that interactive prerequisite.
        course.show("TForm_Menu")
        try course.exportSnapshot(to: folder.appendingPathComponent("menu.png").path)
        guard let section = course.root.find("DIBIS_Sect2") else { throw NSError(domain: "Test", code: 2) }
        course.activate(section); try require(course.screen == "TForm_FoodMenu", "Food menu navigation")
        try course.exportSnapshot(to: folder.appendingPathComponent("food-menu.png").path)
        guard let practice = course.root.find("DIBBS_Practice") else { throw NSError(domain: "Test", code: 3) }
        course.activate(practice); try require(course.screen == "TForm_FoodPractice", "Practice navigation")
        try require(course.root.find("DIBButton18")?.visible == true, "First page contains 18 choices")
        try require(course.root.find("DIBButton_Left")?.visible == false, "First page has no previous arrow")
        for id in 1...41 {
            course.selectFood(id, play: false)
            try require(course.selectedFood == id, "Selected food ID")
            try require(course.pageStart == ((id-1)/18)*18+1, "Page boundary")
            for voice in ["m", "f"] {
                let player = try AVAudioPlayer(contentsOf: course.resources.appendingPathComponent("audio/\(voice)fd\(id).aif"))
                try require(player.duration > 0, "Audio duration")
            }
        }
        try require(course.root.find("DIBButton5")?.visible == true && course.root.find("DIBButton6")?.visible == false, "Last page has exactly five choices")
        try require(course.root.find("DIBButton_Right")?.visible == false, "Last page has no next arrow")
        try course.exportSnapshot(to: folder.appendingPathComponent("food-last-page.png").path)
        course.selectFood(1, play: false)
        try course.exportSnapshot(to: folder.appendingPathComponent("food-first-word.png").path)
        try require(course.actors["m"] != nil && course.actors["f"] != nil && course.actors.count >= 4,
                    "All original actor movies loaded")
        var checkedFrames = 0
        // m and f alias the selected numbered movies.
        for key in ["m1","m2","f1","f2"] {
            guard let actor = course.actors[key], actor.count > 0 else {
                throw NSError(domain:"MissingMovie."+key,code:1)
            }
            let idleLength = actor.end - actor.start
            try require(actor.frameIndex(elapsed: 0) == actor.frameIndex(elapsed: idleLength * 2), "Idle palindrome returns to start")
            try require(actor.frameIndex(elapsed: 0) != actor.frameIndex(elapsed: idleLength / 2), "Actor animation changes frames")
            for index in 0..<actor.count {
                let frameURL = actor.folder.appendingPathComponent(String(format: "%04d.png", index))
                let decoded = autoreleasepool {
                    NSImage(contentsOf:frameURL)?.cgImage(forProposedRect:nil,context:nil,hints:nil)?.dataProvider?.data != nil
                }
                try require(decoded, "Actor frame decodes: "+frameURL.path)
                checkedFrames += 1
            }
        }
        course.gameTesting = true
        course.show("TForm_FoodHard")
        try require(course.gameOrder.count == 10 && Set(course.gameOrder).count == 10, "Each original screen appears once")
        let wrong = course.gameChoices.firstIndex { $0 != course.gameAnswer }!
        course.answerHardGame(wrong)
        try require(course.gameScore == 0 && course.gameQuestion == 0 && !course.gameBusy, "Wrong answer clamps at zero and repeats")
        try course.exportSnapshot(to: folder.appendingPathComponent("food-hard.png").path)
        for question in 0..<10 {
            try require(course.gameQuestion == question, "Question advances exactly once")
            if question == 1 {
                course.answerHardGame(course.gameChoices.firstIndex { $0 != course.gameAnswer }!)
                try require(course.gameScore == 3, "Wrong answer deducts two points")
            }
            course.answerHardGame(course.gameChoices.firstIndex(of: course.gameAnswer)!)
        }
        try require(course.gameQuestion == 10 && course.gameScore == 48, "Ten-question final score")
        try require(course.root.find("Label_EndScore")?.string("Caption") == "48", "Final score displayed")
        try require(course.root.find("DIBBS_1")?.visible == false, "Final answers hidden")
        try course.exportSnapshot(to: folder.appendingPathComponent("food-hard-score.png").path)
        for name in ["bing.wav", "7wdone.mp3"] + (1...6).map({ "pot\($0).wav" }) + (0...50).flatMap({ ["msc\($0).aif", "fsc\($0).aif"] }) {
            let player = try AVAudioPlayer(contentsOf:course.resources.appendingPathComponent("audio/"+name))
            try require(player.duration > 0, "Easy sound decodes: " + name)
        }
        for id in 1...41 {
            for key in ["small", "shelf"] {
                let asset = course.easyAssets[String(id)]?[key] as? [String:Any]
                try require(asset?["file"] as? String != nil, "Easy item resource exists")
                let image = NSImage(contentsOf:course.resources.appendingPathComponent("assets/" + (asset!["file"] as! String)))
                try require(image != nil, "Easy item resource decodes")
            }
        }
        course.show("TForm_FoodMenu")
        course.activate(course.root.find("DIBBS_Easy")!)
        try require(course.screen == "TForm_FoodEasy", "Easy game menu navigation")
        try require(course.gameChoices.count == 4 && Set(course.gameChoices).count == 4, "Four distinct choices")
        try course.exportSnapshot(to:folder.appendingPathComponent("food-easy.png").path)
        for question in 0..<10 {
            try require(course.gameQuestion == question && !course.gameBusy, "Easy question unlocked")
            if question == 0 || question == 1 {
                course.answerEasyGame(course.gameChoices.firstIndex { $0 != course.gameAnswer }!)
                try require(course.gameScore == (question == 0 ? 0 : 3), "Easy penalty and zero clamp")
            }
            course.answerEasyGame(course.gameChoices.firstIndex(of:course.gameAnswer)!)
        }
        try require(course.gameScore == 48 && course.gameQuestion == 10, "Easy final score")
        try require(Set(course.easyCollected).count == 10, "Ten distinct collected foods")
        try require(course.root.find("DIBI_Drop10")?.visible == false, "Final cauldron item removed")
        try course.exportSnapshot(to:folder.appendingPathComponent("food-easy-score.png").path)
        for name in ["TForm_Menu", "TForm_FoodMenu", "TForm_FoodPractice", "TForm_FoodEasy", "TForm_FoodHard"] {
            course.show(name)
            try require(course.helpContent() != nil, "Original help image decodes: " + name)
            let question = course.gameQuestion, score = course.gameScore
            course.showHelp()
            try require(course.helpPanel != nil, "Help sheet opens")
            if name == "TForm_FoodEasy", let view = course.helpPanel?.contentView {
                let image = NSImage(size:view.bounds.size)
                image.lockFocusFlipped(true); view.draw(view.bounds); image.unlockFocus()
                if let tiff = image.tiffRepresentation, let rep = NSBitmapImageRep(data:tiff), let png = rep.representation(using:.png, properties:[:]) {
                    try png.write(to:folder.appendingPathComponent("food-easy-help.png"))
                }
            }
            course.closeOriginalHelp()
            try require(course.helpPanel == nil && course.screen == name && course.gameQuestion == question && course.gameScore == score, "Help closes without resetting course")
        }
        // Every course submenu uses the shared original TForm_SubMenu help
        // page.  Keep this explicit so a newly added section cannot silently
        // fall back to the old "help not transferred" notice.
        for name in ["TForm_WordsMenu", "TForm_PhrasesMenu", "TForm_ColoursMenu", "TForm_CountriesMenu", "TForm_NumbersMenu", "TForm_TimeMenu", "TForm_BodyMenu", "TForm_ShoppingMenu"] {
            course.show(name)
            try require(course.helpContent() != nil, "Original submenu help image decodes: " + name)
        }
        let printableSections = ["Words", "Phrases", "Colours", "Food", "Countries", "Numbers", "Time", "Body", "Shopping"]
        let printCatalog = course.safePrintCatalog()
        for name in printableSections {
            try require(printCatalog[name] != nil, "Original print catalog exists: " + name)
        }
        course.section = "Phrases"
        course.show("TForm_PhrasesMenu")
        if let phrasesEasy = course.root.find("DIBBS_Easy") { course.activate(phrasesEasy) }
        try require(course.screen == "TForm_WordsEasy" && course.wordsOrder.count == 30, "Phrases Easy uses the 30 original phrase cards")
        course.show("TForm_PhrasesMenu")
        if let phrasesHard = course.root.find("DIBBS_Hard") { course.activate(phrasesHard) }
        try require(course.screen == "TForm_WordsHard" && course.wordsOrder.count == 30, "Phrases Hard uses the 30 original phrase cards")
        let allGameForms = [
            "TForm_WordsEasy", "TForm_WordsHard", "TForm_FoodEasy", "TForm_FoodHard",
            "TForm_ColoursEasy", "TForm_ColoursHard", "TForm_CountriesEasy", "TForm_CountriesHard",
            "TForm_NumbersEasy", "TForm_NumbersHard", "TForm_TimeEasy", "TForm_TimeHard",
            "TForm_BodyEasy", "TForm_BodyHard", "TForm_ShoppingEasy", "TForm_ShoppingHard",
            "TForm_QuizEasy", "TForm_QuizHard"
        ]
        for name in allGameForms {
            course.show(name)
            try require(course.screen == name && course.isNativeGame, "Native game route: \(name)")
            if name.hasPrefix("TForm_Quiz") {
                try require(!course.quizPool.isEmpty, "Quiz state machine loaded cards: \(name)")
            } else if name.hasSuffix("Easy") {
                try require(course.gameChoices.count >= 2 || !course.easyCollected.isEmpty, "Easy state machine loaded choices: \(name)")
            } else {
                try require(!course.gameOrder.isEmpty || course.gameChoices.count >= 2, "Hard state machine loaded questions: \(name)")
            }
        }
        course.show("TForm_Menu")
        let profile = LearnerProfile(id:"self-test", name:"Self test", createdAt:Date(), lastUsed:Date(), sessions:1,
                                     bestScores:["TForm_FoodEasy":10, "TForm_FoodPractice":0, "TForm_Speak-Food":0])
        try require(profile.total == 10, "Practice and Speak markers excluded from total")
        let profileData = try JSONEncoder().encode(profile)
        let restoredProfile = try JSONDecoder().decode(LearnerProfile.self, from: profileData)
        try require(restoredProfile.id == profile.id && restoredProfile.name == profile.name && restoredProfile.total == profile.total,
                    "Learner profile survives native persistence encoding")
        course.chooseActor(voice:"m", number:1); course.chooseActor(voice:"f", number:2)
        course.show("TForm_Actor")
        try require(course.selectedMaleActor == 1 && course.selectedFemaleActor == 2, "Actor selection persists")
        try course.exportSnapshot(to: folder.appendingPathComponent("actor.png").path)
        course.chooseActor(voice:"m",number:2)
        course.show("TForm_Award")
        try course.exportSnapshot(to: folder.appendingPathComponent("award.png").path)
        course.show("TForm_Language")
        try course.exportSnapshot(to: folder.appendingPathComponent("language.png").path)
        course.show("TForm_iPod")
        try course.exportSnapshot(to: folder.appendingPathComponent("ipod.png").path)
        course.show("TForm_TypeName")
        try require(course.nameEntry != nil, "TypeName native entry field created")
        course.show("TForm_Menu")
        let report: [String: Any] = ["status":"passed", "formsLoaded":course.forms.count, "foodItems":41, "audioFilesDecoded":82, "actorFramesDecoded": checkedFrames, "easyGameQuestions":10, "hardGameQuestions":10, "hardGameWrongAndCorrectPaths":true, "architecture":"arm64", "fullCourseParityVerified":false]
        try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys]).write(to: folder.appendingPathComponent("checks.json"))
        print("Native checks passed: food practice, both ten-question games, scoring, \(checkedFrames) actor frames.")
    }
    @objc func selectScreen(_ sender: NSMenuItem) { if let name = sender.representedObject as? String { course.show(name) } }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // The narration check closes its help panel before the main window is shown.
        !CommandLine.arguments.contains("--narration-test") && !CommandLine.arguments.contains("--journey-first-test") && !CommandLine.arguments.contains("--name-entry-test") && !CommandLine.arguments.contains("--login-transition-test")
    }
}
