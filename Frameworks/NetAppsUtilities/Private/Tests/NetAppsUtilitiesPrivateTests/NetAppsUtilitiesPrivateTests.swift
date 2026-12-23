import Foundation
import Testing
@testable import NetAppsUtilitiesPrivate

private typealias State = FutureState<Int, String>
private final class Log: @unchecked Sendable {
    private let lock = NSLock()
    private var lines: [String] = []
    func add(_ line: String) { lock.withLock { lines.append(line) } }
    var all: [String] { lock.withLock { lines } }
}
private func text(_ value: Int?, _ failure: String?) -> String { "\(value.map(String.init) ?? "-") \(failure ?? "-")" }

@Suite struct FutureStateTests {
    @Test func endsOnce() {
        let state = State(), log = Log()
        state.wait { log.add("a " + text($0.value, $0.failure)) }
        state.wait { log.add("b " + text($0.value, $0.failure)) }
        #expect(state.outcome == nil && log.all.isEmpty)
        #expect(state.end(.init(value: 1)) && !state.end(.init(failure: "late")))
        state.wait { log.add("c " + text($0.value, $0.failure)) }
        #expect(log.all == ["a 1 -", "b 1 -", "c 1 -"] && state.outcome?.isCanceled == false)
    }
    @Test func waitsWhileEnding() {
        let state = State(), log = Log()
        state.wait { _ in
            log.add("outer")
            state.wait { _ in log.add("nested") }
        }
        state.wait { _ in log.add("second") }
        state.end(.init())
        #expect(log.all == ["outer", "nested", "second"])
    }
    @Test func starts() {
        let log = Log()
        let state = State()
        state.startWhenWanted { [unowned state] in
            log.add("start")
            state.end(.init(value: 2))
        }
        #expect(log.all.isEmpty)
        state.wait { log.add(text($0.value, $0.failure)) }
        state.wait { log.add(text($0.value, $0.failure)) }
        #expect(log.all == ["start", "2 -", "2 -"])
        // One that ended before never starts.
        let ended = State()
        ended.startWhenWanted { log.add("start") }
        ended.end(.init(failure: "f", isCanceled: true))
        ended.wait { _ in }
        #expect(log.all.count == 3 && ended.outcome?.isCanceled == true)
    }
    @Test func manyThreads() {
        let state = State(), log = Log()
        DispatchQueue.concurrentPerform(iterations: 100) { index in
            if index == 50 { state.end(.init(value: 7)) } else { state.wait { log.add(text($0.value, $0.failure)) } }
        }
        #expect(log.all == Array(repeating: "7 -", count: 99))
    }
}

@Suite struct CombinationTests {
    private func waiting(_ state: State) -> Waiting<Int, String> { { handler in state.wait { handler($0.value, $0.failure) } } }

    @Test func combines() {
        let states = [State(), State(), State()], log = Log()
        combineAll(states.map(waiting), result: { ($0, $1) }) { log.add("\($0) \($1 ?? "-")") }
        states[2].end(.init(value: 3))
        states[0].end(.init(value: 1))
        #expect(log.all.isEmpty)
        states[1].end(.init(value: 2))
        #expect(log.all == ["[1, 2, 3] -"])
    }
    @Test func combinesFailures() {
        let states = [State(), State(), State()], log = Log()
        combineAll(states.map(waiting), result: { ($0, $1) }) { log.add("\($0) \($1 ?? "-")") }
        combineAll(states.map(waiting), result: { value, failure in (value ?? -1, nil) }) { log.add("\($0) \($1 ?? "-")") }
        states[0].end(.init(value: 1))
        states[2].end(.init(failure: "x"))
        #expect(log.all == ["[] x"])
        states[1].end(.init(failure: "y"))
        #expect(log.all == ["[] x", "[1, -1, -1] -"])
    }
    @Test func combinesNone() {
        let log = Log()
        combineAll([] as [Waiting<Int, String>], result: { ($0, $1) }) { log.add("\($0) \($1 ?? "-")") }
        #expect(log.all == ["[] -"])
    }
    @Test func chains() {
        let states = [State(), State(), State()], log = Log()
        chainAll(states.map(waiting), last: 0) { log.add(text($0, $1)) }
        states[1].end(.init(value: 2))
        states[2].end(.init(value: 3))
        #expect(log.all.isEmpty)
        states[0].end(.init(value: 1))
        #expect(log.all == ["3 -"])
        chainAll([waiting(states[0]), { $0(nil, "x") }, waiting(State())], last: 0) { log.add(text($0, $1)) }
        chainAll([], last: 0) { (value: Int?, failure: String?) in log.add(text(value, failure)) }
        #expect(log.all == ["3 -", "- x", "0 -"])
    }
}

@Suite struct WorkTests {
    @Test func cancelation() {
        let cancelation = Cancelation(), log = Log()
        cancelation.add { log.add("a") }
        cancelation.add { log.add("b") }
        #expect(!cancelation.isCanceled)
        cancelation.cancel()
        cancelation.cancel()
        cancelation.add { log.add("late") }
        #expect(cancelation.isCanceled && log.all == ["a", "b", "late"])
    }
    @Test func here() {
        let log = Log(), start = Date()
        WorkPlace.here.run { log.add("now") }
        WorkPlace.here.run(after: 0.05) { log.add("later") }
        #expect(log.all == ["now", "later"] && -start.timeIntervalSinceNow >= 0.05)
    }
    @Test func queues() async {
        let queue = DispatchQueue(label: "test")
        for place in [WorkPlace.main, .queue(queue), .operations(OperationQueue())] {
            await withCheckedContinuation { continuation in place.run { continuation.resume() } }
            await withCheckedContinuation { continuation in place.run(after: 0.01) { continuation.resume() } }
        }
        let mark = DispatchSpecificKey<Bool>()
        DispatchQueue.main.setSpecific(key: mark, value: true)
        let (isMainQueue, isMainThread) = await withCheckedContinuation { continuation in
            WorkPlace.main.run { continuation.resume(returning: (DispatchQueue.getSpecific(key: mark) == true, Thread.isMainThread)) }
        }
        #expect(isMainQueue)
        // On Linux, another thread than the first serves the main queue of an async program.
        #if canImport(Darwin)
        #expect(isMainThread)
        #else
        _ = isMainThread
        #endif
    }
}
