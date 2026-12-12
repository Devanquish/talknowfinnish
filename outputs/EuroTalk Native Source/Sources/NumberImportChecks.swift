import AppKit

extension CourseView {
    func runNumberImportChecks() throws {
        func require(_ ok: Bool, _ message: String) throws {
            if !ok { throw NSError(domain:"NumberImportCheck",code:1,userInfo:[NSLocalizedDescriptionKey:message]) }
        }
        let previous = selectedSourceLanguage, owner = window
        // Exercise errors offscreen: notice stores pendingNotice instead of
        // opening an interactive alert. This is isolated diagnostic storage.
        owner?.contentView = nil
        defer {
            stopCourseAudio(); selectedSourceLanguage = previous
            sourceLanguageFiles.removeAll(); pendingNotice = nil
            owner?.contentView = self
        }
        selectedSourceLanguage = 7; sourceLanguageFiles.removeAll()
        show("TForm_NumbersPractice")
        activate(root.find("EtCM_FemaleSpeaker")!)
        try require(practiceIndex == -1 && audio == nil,"Unselected number remains silent")
        for (index,id) in practiceOrder.enumerated() {
            selectPractice(index)
            try require(audio?.url?.lastPathComponent.hasSuffix("sc\(id).aif") == true,"Number selection \(id)")
            for (name,prefix) in [("DIBI_Picture","nu"),("DIBI_Target","sc"),("DIBI_Source","sc"),("EtCM_FemaleSpeaker","fsc"),("EtCM_MaleSpeaker","msc")] {
                activate(root.find(name)!)
                try require(audio?.isPlaying == true && audio?.url?.lastPathComponent.hasSuffix("\(prefix)\(id).aif") == true,"\(name) number \(id)")
            }
        }
        stopCourseAudio()
        selectedSourceLanguage = 126; sourceLanguageFiles.removeAll()
        show("TForm_NumbersPractice")
        guard let one = practiceOrder.firstIndex(of:1), let zero = practiceOrder.firstIndex(of:0) else {
            throw NSError(domain:"NumberImportCheck",code:2)
        }
        func file(_ slot: Int) -> String? { (lists["DIBVIL_General"]?[slot] as? [String:Any])?["file"] as? String }
        selectPractice(one,play:false)
        let oldSource = file(1), oldPicture = file(3)
        stopCourseAudio(); pendingNotice = nil
        selectPractice(zero)
        try require(practiceIndex == zero && pendingNotice?.contains("126source/nu/nu0.png") == true,"Failed number is selected and reports its missing source")
        try require(file(1) == oldSource && file(3) == oldPicture,"Failure retains previous source and picture")
        try require(file(2) == (practiceItem(0)["target"] as? [String:Any])?["file"] as? String,"Target was imported before the source failure")
        try require(audio == nil,"Failed import does not start new narration")
        pendingNotice = nil
        selectPractice(zero)
        try require(pendingNotice == nil && audio?.url?.lastPathComponent.hasSuffix("sc0.aif") == true && audio?.isPlaying == true,"Repeat bypasses the failed import and pronounces selected zero")
        selectPractice(one,play:false); stopCourseAudio()
        try require(file(1) == oldSource && file(3) == oldPicture,"Valid selection recovers")
        show("TForm_NumbersPractice"); pendingNotice = nil
        selectPractice(zero,play:false)
        try require(root.find("DIBI_Source")?.visible == false && root.find("DIBI_Picture")?.visible == false,"First-selection failure keeps previously hidden content hidden")
        print("Number import checks passed: original partial update, missing-source error, no Russian substitution, repeated-zero audio, valid selection recovery and initial visibility.")
    }
}
