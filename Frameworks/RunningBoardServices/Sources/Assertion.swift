import Foundation
import RunningBoardServicesPrivate

@objc @implementation
extension RBSAssertion {
    @objc let explanation: String
    @objc let target: RBSTarget
    @objc let attributes: [RBSAttribute]?
    @nonobjc private final let kept = Kept(Hold())
    @nonobjc private final let lock = NSLock()

    @available(*, unavailable)
    override init() { raise(.internalInconsistencyException, "-init is not allowed on RBSAssertion") }
    @objc(initWithExplanation:target:attributes:)
    init(explanation: String?, target: RBSTarget?, attributes: [RBSAttribute]?) {
        guard let target else { raise(.internalInconsistencyException, "Invalid parameter not satisfying: target") }
        guard let explanation else { raise(.internalInconsistencyException, "Invalid parameter not satisfying: explanation") }
        (self.explanation, self.target, self.attributes) = (explanation, target, attributes)
        super.init()
    }

    @objc(valid) var isValid: Bool { @objc(isValid) get { lock.withLock { kept.value.phase == .held } } }

    // Nothing suspends or ends processes here, so that the process that asks already has what an assertion could ask for it.
    // Which domains and names exist isn't known, so none is refused.
    @objc(acquireWithError:)
    func acquire() throws {
        let refusal = lock.withLock { kept.value.acquire(attributeCount: attributes?.count ?? 0, targetIsThisProcess: target.isOwnProcess) }
        if let refusal { throw NSError(domain: RBSAssertionErrorDomain, code: refusal.code, userInfo: [NSLocalizedFailureReasonErrorKey: refusal.reason]) }
    }
    func invalidate() { lock.withLock { kept.value.end() } }
    @objc(invalidateWithError:)
    func invalidateWithError() throws { invalidate() }
}
