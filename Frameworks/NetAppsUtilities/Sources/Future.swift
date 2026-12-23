import Foundation
import NetAppsUtilitiesPrivate

private typealias End = Outcome<Any, NSError>

private extension NAFuture {
    var waiting: Waiting<Any, NSError> { { handler in self.addCompletionBlock { handler($0, $1 as NSError?) } } }
}

@objc @implementation
extension NAFuture {
    var descriptor: String?
    private final let state = FutureState<Any, NSError>()

    public override init() { super.init() }
    @objc(initWithResult:error:)
    convenience init(result: Any?, error: (any Error)?) {
        self.init()
        finish(withResult: result, error: error)
    }

    // MARK: Making them

    /// All of the others are made by this. The class is this one: nothing derives from it here.
    private class func make(_ prepare: (NAFuture) -> Void) -> Self {
        let future = NAFuture()
        prepare(future)
        return unsafeDowncast(future, to: self)
    }
    @objc(futureWithResult:)
    class func future(withResult result: Any?) -> Self { make { $0.finish(withResult: result) } }
    @objc(futureWithNoResult) class func withNoResult() -> Self { make { $0.finishWithNoResult() } }
    @objc(futureWithError:)
    class func future(withError error: (any Error)?) -> Self { make { $0.finishWithError(error) } }

    @objc(futureWithBlock:)
    class func future(with block: @escaping (any NAPromiseProtocol) -> Void) -> Self { make { block(NAPromise(future: $0)) } }
    @objc(futureWithBlock:scheduler:)
    class func future(with block: @escaping (any NAPromiseProtocol) -> Void, scheduler: any NASchedulerProtocol) -> Self {
        make { future in scheduler.perform { block(NAPromise(future: future)) } }
    }
    @objc(lazyFutureWithBlock:)
    class func lazyFuture(with block: @escaping (any NAPromiseProtocol) -> Void) -> Self { lazyFuture(with: block, scheduler: NAScheduler.immediate) }
    @objc(lazyFutureWithBlock:scheduler:)
    class func lazyFuture(with block: @escaping (any NAPromiseProtocol) -> Void, scheduler: any NASchedulerProtocol) -> Self {
        make { future in
            // Whoever waits first has the future, so it is there.
            future.state.startWhenWanted { [unowned future] in
                let promise = NAPromise(future: future)
                scheduler.perform { block(promise) }
            }
        }
    }
    @objc(futureWithCompletionHandlerAdapterBlock:)
    class func future(withCompletionHandlerAdapterBlock block: @escaping (@escaping (Any?, (any Error)?) -> Void) -> Void) -> Self {
        make { block($0.completionHandlerAdapter()) }
    }
    @objc(futureWithErrorOnlyHandlerAdapterBlock:)
    class func future(withErrorOnlyHandlerAdapterBlock block: @escaping (@escaping ((any Error)?) -> Void) -> Void) -> Self {
        make { block($0.errorOnlyCompletionHandlerAdapter()) }
    }

    // MARK: Several

    @objc(chainFutures:)
    class func chainFutures(_ futures: [NAFuture]) -> NAFuture {
        make { all in chainAll(futures.map(\.waiting), last: NSNull()) { all.finish(withResult: $0, error: $1) } }
    }
    @objc(combineAllFutures:)
    class func combineAllFutures(_ futures: [NAFuture]) -> NAFuture { combineAllFutures(futures, ignoringErrors: false, scheduler: NAScheduler.immediate) }
    @objc(combineAllFutures:scheduler:)
    class func combineAllFutures(_ futures: [NAFuture], scheduler: any NASchedulerProtocol) -> NAFuture {
        combineAllFutures(futures, ignoringErrors: false, scheduler: scheduler)
    }
    @objc(combineAllFutures:ignoringErrors:scheduler:)
    class func combineAllFutures(_ futures: [NAFuture], ignoringErrors: Bool, scheduler: any NASchedulerProtocol) -> NAFuture {
        make { all in
            combineAll(futures.map(\.waiting), result: { result, error in
                if error == nil, let result { return (result, nil) }
                // QUIRK: a future that has neither a result nor an error counts as failed with this code. Observed on macOS 27.0;
                // testSeveral in Tests/main.swift pins it.
                let error = error ?? NSError(domain: NAErrorDomain, code: 330669)
                return ignoringErrors ? (error, nil) : (nil, error)
            }, done: { results, error in
                scheduler.perform { all.finish(withResult: error == nil ? results : nil, error: error) }
            })
        }
    }

    // MARK: Finishing

    @objc(finished) var isFinished: Bool { @objc(isFinished) get { state.outcome != nil } }
    @objc(cancelled) var isCancelled: Bool { @objc(isCancelled) get { state.outcome?.isCanceled == true } }

    @objc(finishWithResult:)
    func finish(withResult result: Any?) -> Bool { state.end(End(value: result)) }
    @objc(finishWithError:)
    func finishWithError(_ error: (any Error)?) -> Bool { state.end(End(failure: error as NSError?)) }
    func finishWithNoResult() -> Bool { state.end(End(value: NSNull())) }
    @objc(finishWithResult:error:)
    func finish(withResult result: Any?, error: (any Error)?) -> Bool { state.end(End(value: result, failure: error as NSError?)) }
    func cancel() -> Bool { state.end(End(failure: CocoaError(.userCancelled) as NSError, isCanceled: true)) }

    func completionHandlerAdapter() -> (Any?, (any Error)?) -> Void { { self.finish(withResult: $0, error: $1) } }
    func errorOnlyCompletionHandlerAdapter() -> ((any Error)?) -> Void {
        { error in _ = error == nil ? self.finishWithNoResult() : self.finishWithError(error) }
    }

    // MARK: Waiting

    @objc(addCompletionBlock:)
    func addCompletionBlock(_ block: ((Any?, (any Error)?) -> Void)?) -> NAFuture {
        if let block { state.wait { block($0.value, $0.failure) } }
        return self
    }
    @objc(addSuccessBlock:)
    func addSuccessBlock(_ block: ((Any?) -> Void)?) -> NAFuture {
        if let block { state.wait { if $0.failure == nil { block($0.value) } } }
        return self
    }
    @objc(addFailureBlock:)
    func addFailureBlock(_ block: ((any Error) -> Void)?) -> NAFuture {
        if let block { state.wait { $0.failure.map(block) } }
        return self
    }

    @objc(flatMap:)
    func flatMap(_ block: @escaping (Any?) -> NAFuture?) -> NAFuture {
        NAFuture.make { next in
            addCompletionBlock { result, error in
                if let error { next.finishWithError(error) } else { block(result)?.addCompletionBlock(next.completionHandlerAdapter()) }
            }
        }
    }
    @objc(recover:)
    func recover(_ block: @escaping (any Error) -> NAFuture?) -> NAFuture {
        NAFuture.make { next in
            addCompletionBlock { result, error in
                if let error { block(error)?.addCompletionBlock(next.completionHandlerAdapter()) } else { next.finish(withResult: result) }
            }
        }
    }
    func recoverIgnoringError() -> NAFuture { recover { _ in NAFuture.withNoResult() } }
    @objc(reschedule:)
    func reschedule(_ scheduler: any NASchedulerProtocol) -> NAFuture {
        NAFuture.make { next in addCompletionBlock { result, error in scheduler.perform { next.finish(withResult: result, error: error) } } }
    }

    public override var description: String {
        let place = "<NAFuture \(Unmanaged.passUnretained(self).toOpaque())", name = descriptor.map { ": \"\($0)\"" } ?? ""
        guard let outcome = state.outcome else { return place + " (active)" + name + ">" }
        if let failure = outcome.failure { return place + (outcome.isCanceled ? " (canceled)" : " (failed)") + name + ", error = \(failure)>" }
        return place + " (succeeded)" + name + ", result = " + (outcome.value.map { "\($0)" } ?? "(null)") + ">"
    }
}
