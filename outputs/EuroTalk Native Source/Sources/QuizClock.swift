import Foundation

// WaitUserEntry resumes the current cover angle (+0x554); WaitUserExit
// stops its animator. Only the next spread replenishes the answer budget.
struct QuizAnswerClock {
    private var budget: TimeInterval = 0
    private var startedAt: TimeInterval?

    mutating func reset(seconds: TimeInterval) {
        budget = max(0, seconds)
        startedAt = nil
    }

    func remaining(now: TimeInterval = ProcessInfo.processInfo.systemUptime) -> TimeInterval {
        max(0, budget - (startedAt.map { max(0, now - $0) } ?? 0))
    }

    mutating func resume(now: TimeInterval = ProcessInfo.processInfo.systemUptime) {
        if startedAt == nil { startedAt = now }
    }

    mutating func pause(now: TimeInterval = ProcessInfo.processInfo.systemUptime) {
        budget = remaining(now: now)
        startedAt = nil
    }
}
