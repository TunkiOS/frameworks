import Foundation
import RunningBoardServicesPrivate

/// Stops with an exception that Objective-C code can catch.
func raise(_ name: NSExceptionName, _ reason: String) -> Never {
    NSException(name: name, reason: reason, userInfo: nil).raise()
    fatalError(reason)
}

/// Lets the class methods make instances through `init`, which raises an exception for everyone else.
enum Making {
    private static let key = "RunningBoardServices.making"

    static var isAllowed: Bool {
        get { Thread.current.threadDictionary[key] != nil }
        set { Thread.current.threadDictionary[key] = newValue ? true : nil }
    }
    /// Stops unless a class method of the framework is making the instance.
    static func require(_ type: String) {
        if !isAllowed { raise(.internalInconsistencyException, "-init is not allowed on \(type)") }
    }
}

/// What a class can't keep as a stored property: a value of the private module.
final class Kept<Value> {
    var value: Value
    init(_ value: Value) { self.value = value }
}

@objc @implementation
extension RBSTarget {
    @nonobjc private final let kept = Kept(Subject.system)
    @nonobjc private final var subject: Subject { kept.value }

    @nonobjc private static let own = made(Subject(process: getpid()) ?? .system)
    @nonobjc private static let whole = made(.system)

    @nonobjc private static func made(_ subject: Subject) -> RBSTarget {
        Making.isAllowed = true
        defer { Making.isAllowed = false }
        let target = RBSTarget()
        target.kept.value = subject
        return target
    }

    override init() {
        Making.require("RBSTarget")
        super.init()
    }
    @objc(targetWithPid:)
    class func target(pid: pid_t) -> Self { target(pid: pid, environmentIdentifier: nil) }
    @objc(targetWithPid:environmentIdentifier:)
    class func target(pid: pid_t, environmentIdentifier environment: String?) -> Self {
        guard let subject = Subject(process: pid, environment: environment) else { raise(.internalInconsistencyException, "must specify a valid pid") }
        return unsafeDowncast(made(subject), to: self)
    }
    @objc(currentProcess)
    class func currentProcess() -> Self { unsafeDowncast(own, to: self) }
    @objc(systemTarget)
    class func system() -> Self { unsafeDowncast(whole, to: self) }

    @objc(system) var isSystem: Bool { @objc(isSystem) get { subject.process == nil } }
    var environment: String? { subject.environment }
    var shortDescription: String { subject.summary }
    /// Whether the target is the process that asks.
    @nonobjc final var isOwnProcess: Bool { subject.process == getpid() }

    public override var description: String { subject.summary }
    public override var debugDescription: String { subject.details(type: "RBSTarget", address: String(format: "%p", unsafeBitCast(self, to: Int.self))) }
    public override func isEqual(_ object: Any?) -> Bool { (object as? RBSTarget)?.subject == subject }
    // QUIRK: the hash is the process number, combined by exclusive or with the hash of the environment's string, and 0 for the
    // system. Seen by calling `hash` on Apple's RBSTarget on macOS 27.0; Tests/main.m pins it.
    public override var hash: Int { Int(subject.process ?? 0) ^ ((subject.environment as NSString?)?.hash ?? 0) }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any { self }
}
