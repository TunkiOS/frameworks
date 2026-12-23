import Foundation
import NetAppsUtilities

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
let failure = NSError(domain: "test", code: 1)

/// How a future ended, as "result|error". Nil if it hasn't.
func end(_ future: NAFuture, wait seconds: Double = 0) -> String? {
    var end: String?
    let lock = NSLock()
    future.addCompletionBlock { result, error in
        let error = error as NSError?
        lock.withLock { end = (result.map { $0 is NSNull ? "null" : "\($0)" } ?? "") + "|" + (error.map { "\($0.domain) \($0.code)" } ?? "") }
    }
    let until = Date(timeIntervalSinceNow: seconds)
    while lock.withLock({ end }) == nil, Date() < until { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    return lock.withLock { end }
}

func testFinishing() {
    let future = NAFuture()
    var heard: [String] = []
    check(!future.isFinished && !future.isCancelled && end(future) == nil, "new")
    check(future.addSuccessBlock { heard.append("success \($0!)") } === future, "the same")
    future.addFailureBlock { _ in heard.append("failure") }
    future.addCompletionBlock { result, error in heard.append("end \(result!) \(error == nil)") }
    check(future.finish(withResult: "R") && !future.finish(withResult: "S") && !future.finishWithError(failure) && !future.cancel(), "once")
    check(heard == ["success R", "end R true"] && end(future) == "R|" && future.isFinished, "heard")

    check(end(.future(withResult: 1)) == "1|" && end(.future(withResult: nil)) == "|", "results")
    check(end(.withNoResult()) == "null|" && end(.future(withError: failure)) == "|test 1" && end(.future(withError: nil)) == "|", "others")
    check(end(NAFuture(result: "x", error: failure)) == "x|test 1", "both")
}

func testCanceling() {
    let future = NAFuture()
    var failures = 0
    future.addFailureBlock { _ in failures += 1 }
    check(future.cancel() && !future.cancel() && future.isCancelled && future.isFinished && failures == 1, "canceled")
    check(end(future) == "|NSCocoaErrorDomain 3072", "error")
    // What was made of another future doesn't cancel that one.
    let first = NAFuture()
    check(first.flatMap { .future(withResult: $0) }.cancel() && !first.isFinished, "flat map")
}

func testDescriptions() {
    func text(_ future: NAFuture) -> String { future.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "*", options: .regularExpression) }
    let future = NAFuture()
    check(text(future) == "<NAFuture * (active)>", "active")
    future.descriptor = "D"
    check(text(future) == "<NAFuture * (active): \"D\">", "named")
    check(text(.future(withResult: "R")) == "<NAFuture * (succeeded), result = R>", "succeeded")
    check(text(.future(withError: failure)).hasPrefix("<NAFuture * (failed), error = Error Domain=test Code=1"), "failed")
    future.cancel()
    check(text(future).hasPrefix("<NAFuture * (canceled): \"D\", error = "), "canceled")
}

func testMaking() {
    check(end(.future { check($0 is NAPromise, "promise"); _ = $0.finish(withResult: "P") }) == "P|", "block")
    var runs = 0
    let lazy = NAFuture.lazyFuture {
        runs += 1
        _ = $0.finish(withResult: "L")
    }
    check(runs == 0 && !lazy.isFinished && end(lazy) == "L|" && end(lazy) == "L|" && runs == 1, "lazy")
    let canceled = NAFuture.lazyFuture { _ in runs += 1 }
    canceled.cancel()
    check(end(canceled) == "|NSCocoaErrorDomain 3072" && runs == 1, "lazy and canceled")
    check(end(.future(withCompletionHandlerAdapterBlock: { $0("H", nil) })) == "H|", "handler")
    check(end(.future(withErrorOnlyHandlerAdapterBlock: { $0(nil) })) == "null|" && end(.future(withErrorOnlyHandlerAdapterBlock: { $0(failure) })) == "|test 1", "errors")
    check(end(.future(with: { _ = $0.finish(withResult: Thread.isMainThread) }, scheduler: NAScheduler.globalAsync), wait: 5) == "0|", "background")
    let promise = NAPromise()
    check(promise.future === promise.future && !promise.future.isFinished && promise.finish(withResult: "R") && end(promise.future) == "R|", "promise")
}

func testDeriving() {
    let good = NAFuture.future(withResult: "A"), bad = NAFuture.future(withError: failure)
    check(end(good.flatMap { .future(withResult: "\($0!)B") }) == "AB|" && end(bad.flatMap { _ in .future(withResult: "no") }) == "|test 1", "flat map")
    check(end(good.recover { _ in nil }) == "A|" && end(bad.recover { _ in .future(withResult: "ok") }) == "ok|" && end(bad.recoverIgnoringError()) == "null|", "recover")
    let first = NAFuture(), moved = first.reschedule(NAScheduler.globalAsync)
    first.finish(withResult: "Z")
    check(end(moved, wait: 5) == "Z|", "reschedule")
}

func testSeveral() {
    func results(_ future: NAFuture) -> [String]? {
        var results: [String]?
        future.addSuccessBlock { results = ($0 as? [Any])?.map { $0 is NSNull ? "null" : ($0 as? NSError).map { "\($0.domain) \($0.code)" } ?? "\($0)" } }
        return results
    }
    let one = NAFuture.future(withResult: 1), none = NAFuture.withNoResult(), bad = NAFuture.future(withError: failure), nothing = NAFuture.future(withResult: nil)
    check(results(.combineAllFutures([one, none, one])) == ["1", "null", "1"] && results(.combineAllFutures([])) == [], "combined")
    check(end(.combineAllFutures([one, bad, one])) == "|test 1" && end(.combineAllFutures([nothing])) == "|NAErrorDomain 330669", "failed")
    check(results(.combineAllFutures([one, bad], ignoringErrors: true, scheduler: NAScheduler.immediate)) == ["1", "test 1"], "with errors")
    let first = NAFuture(), second = NAFuture(), both = NAFuture.combineAllFutures([first, second])
    first.finishWithError(failure)
    check(both.isFinished && !second.isFinished, "the first error is enough")
    check(end(.chainFutures([one, .future(withResult: 2)])) == "2|" && end(.chainFutures([])) == "null|" && end(.chainFutures([one, bad, one])) == "|test 1", "chained")
}

func testTokens() {
    var count = 0
    let token = NACancelationToken.token { count += 1 }
    token.addCancelationBlock { count += 10 }
    check(!token.isCanceled && count == 0, "new token")
    token.cancel()
    token.cancel()
    check(token.isCanceled && count == 11, "canceled once")
    token.addCancelationBlock { count += 100 }
    check(count == 111, "late block")
    let inner = NACancelationToken(), late = NACancelationToken()
    NACancelationToken.token(wrapping: inner).cancel()
    token.add(late)
    check(inner.isCanceled && late.isCanceled, "other tokens")
}

func testSchedulers() {
    func wait(_ isDone: () -> Bool) {
        let until = Date(timeIntervalSinceNow: 5)
        while !isDone(), Date() < until { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    }
    let lock = NSLock()
    var ran = false, wasMain = false
    func note() { lock.withLock { (ran, wasMain) = (true, Thread.isMainThread) } }
    for (scheduler, isMain) in [(NAScheduler.mainThread, true), (NAScheduler.immediate, true), (NAScheduler.globalAsync, false),
                                (NAScheduler.serialDispatchQueue(withName: "test"), false), (NAScheduler.operationQueue(withMaxConcurrentOperationCount: 1), false)] {
        ran = false
        scheduler.perform(note)
        check(!isMain || ran, "at once")
        wait { lock.withLock { ran } }
        check(ran && wasMain == isMain, "ran")
        ran = false
        _ = scheduler.afterDelay(0.02, perform: note)
        wait { lock.withLock { ran } }
        check(ran && wasMain == isMain, "ran later")
    }
    ran = false
    NAScheduler.mainThread.afterDelay(0.02, perform: note).cancel()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
    check(!ran, "called off")
}

testFinishing()
testCanceling()
testDescriptions()
testMaking()
testDeriving()
testSeveral()
testTokens()
testSchedulers()
print("NetAppsUtilities tests passed")
