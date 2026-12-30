import Foundation

// TalkNow.exe 004032c0 and 004de8fc use the same arithmetic but separate state.
// This is the game's reproducible 32-bit sequence, only for picking cards.
final class LessonRandom {
    private(set) var state: UInt32
    init(seed:UInt32) { state = seed }

    // 004de8c0 uses GetSystemTime, i.e. milliseconds since UTC midnight.
    static func effects(at date:Date = Date()) -> LessonRandom {
        let milliseconds = UInt64(date.timeIntervalSince1970 * 1000)
        return LessonRandom(seed:UInt32(milliseconds % 86_400_000))
    }

    // 00402fb4 takes the low word pair of QueryPerformanceCounter.
    static func questions(counter:UInt64 = DispatchTime.now().uptimeNanoseconds) -> LessonRandom {
        LessonRandom(seed:UInt32(truncatingIfNeeded:counter))
    }

    func draw(in range:Range<Int>) -> Int {
        precondition(!range.isEmpty)
        state = state &* 0x08088405 &+ 1
        return range.lowerBound + Int((UInt64(state) * UInt64(range.count)) >> 32)
    }

    // 004de258 selects and removes one item, preserving remaining order.
    func take<T>(_ pool:inout [T]) -> T {
        let index = draw(in:pool.indices)
        return pool.remove(at:index)
    }

    func permutation<T>(_ values:[T]) -> [T] {
        var pool = values
        return values.indices.map { _ in take(&pool) }
    }

    func choices(pool:[Int], answer:Int, slot:Int, count:Int) -> [Int] {
        var others = pool.filter { $0 != answer }
        return (0..<count).map { $0 == slot ? answer : take(&others) }
    }
}
