import Foundation

extension CourseView {
    // DAT_0054fb74 / DAT_0054fc4c map Quiz categories to lesson indices
    // [9,0,1,2,4,5,6,7,8]. Phrases (lesson 3) is absent; sc is Numbers.
    static let quizTopics = ["", "Words", "Food", "Colours", "Body", "Numbers", "Time", "Shopping", "Countries"]

    func quizWeight(_ card: QuizCard) -> Int {
        max(1, min(800, quizAdaptiveWeights[card.category]?[card.id] ?? 100))
    }

    static func quizWeightedIndex(_ weights: [Int], ticket: Int) -> Int {
        precondition(!weights.isEmpty && weights.allSatisfy { $0 > 0 })
        precondition(ticket >= 0 && ticket < weights.reduce(0, +))
        var remaining = ticket
        for (index, weight) in weights.enumerated() {
            if remaining < weight { return index }
            remaining -= weight
        }
        preconditionFailure("Quiz weight total mismatch")
    }

    // Original +0x539 permits one weight update per question, including a
    // wrong first attempt followed by successful retries. It updates the
    // requested word, not the distractor chosen by the learner.
    func recordQuizAttempt(correct: Bool) {
        guard !quizAttemptRecorded, quizCards.indices.contains(quizTargetSlot) else { return }
        quizAttemptRecorded = true
        let card = quizCards[quizTargetSlot]
        let weight = quizWeight(card)
        quizAdaptiveWeights[card.category, default: [:]][card.id] =
            correct ? max(1, weight*71/100) : min(800, weight*2)
    }

    func saveQuizAdaptiveWeights(at profileIndex: Int) {
        learnerProfiles[profileIndex].adaptiveWeights = learnerProfiles[profileIndex].adaptiveWeights ?? [:]
        for (category, values) in quizAdaptiveWeights where Self.quizTopics.indices.contains(category) && category > 0 {
            learnerProfiles[profileIndex].adaptiveWeights?[Self.quizTopics[category]] =
                Dictionary(uniqueKeysWithValues: values.map { (String($0.key), $0.value) })
        }
    }
}
