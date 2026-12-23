import Foundation
import NetAppsUtilitiesPrivate

@objc @implementation
extension NACancelationToken {
    private final let state = Cancelation()

    public override init() { super.init() }

    @objc(tokenWithCancelationBlock:)
    class func token(withCancelationBlock block: @escaping () -> Void) -> Self {
        let token = NACancelationToken()
        token.addCancelationBlock(block)
        return unsafeDowncast(token, to: self)
    }
    @objc(tokenWrappingCancelable:)
    class func token(wrapping cancelable: any NACancelable) -> Self { token(withCancelationBlock: cancelable.cancel) }

    var isCanceled: Bool { state.isCanceled }
    @objc(addCancelationBlock:)
    func addCancelationBlock(_ block: @escaping () -> Void) { state.add(block) }
    @objc(addCancelable:)
    func add(_ cancelable: any NACancelable) { state.add(cancelable.cancel) }
    func cancel() { state.cancel() }
}
