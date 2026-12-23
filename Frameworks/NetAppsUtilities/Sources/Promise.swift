import Foundation

@objc @implementation
extension NAPromise {
    let future: NAFuture

    public override convenience init() { self.init(future: NAFuture()) }
    @objc(initWithFuture:)
    init(future: NAFuture) {
        self.future = future
        super.init()
    }

    var descriptor: String? {
        get { future.descriptor }
        set { future.descriptor = newValue }
    }
    @objc(finishWithResult:)
    func finish(withResult result: Any?) -> Bool { future.finish(withResult: result) }
    @objc(finishWithError:)
    func finishWithError(_ error: (any Error)?) -> Bool { future.finishWithError(error) }
    func finishWithNoResult() -> Bool { future.finishWithNoResult() }
    @objc(finishWithResult:error:)
    func finish(withResult result: Any?, error: (any Error)?) -> Bool { future.finish(withResult: result, error: error) }
    func completionHandlerAdapter() -> (Any?, (any Error)?) -> Void { future.completionHandlerAdapter() }
    func errorOnlyCompletionHandlerAdapter() -> ((any Error)?) -> Void { future.errorOnlyCompletionHandlerAdapter() }
}
