import Darwin

// Quality of service, work item flags and DispatchWorkItem: a block made
// with dispatch_block_create, which queues, groups and sources take.

/// A quality of service: a class and a relative priority within it.
public struct DispatchQoS: Equatable, Sendable {
    /// The class of service.
    public let qosClass: QoSClass
    /// The offset from the class's base priority, zero or negative.
    public let relativePriority: Int

    /// The lowest priority, for work the user isn't waiting on.
    @available(macOS 10.10, iOS 8.0, *)
    public static let background = DispatchQoS(qosClass: .background, relativePriority: 0)
    /// For work that takes a while and shows progress.
    @available(macOS 10.10, iOS 8.0, *)
    public static let utility = DispatchQoS(qosClass: .utility, relativePriority: 0)
    /// The standard priority for work with no stated urgency.
    @available(macOS 10.10, iOS 8.0, *)
    public static let `default` = DispatchQoS(qosClass: .default, relativePriority: 0)
    /// For work the user started and awaits the result of.
    @available(macOS 10.10, iOS 8.0, *)
    public static let userInitiated = DispatchQoS(qosClass: .userInitiated, relativePriority: 0)
    /// For work that keeps the interface responsive.
    @available(macOS 10.10, iOS 8.0, *)
    public static let userInteractive = DispatchQoS(qosClass: .userInteractive, relativePriority: 0)
    /// No quality of service is requested.
    public static let unspecified = DispatchQoS(qosClass: .unspecified, relativePriority: 0)

    /// The classes of service.
    public enum QoSClass: Sendable {
        /// Work the user isn't waiting on.
        @available(macOS 10.10, iOS 8.0, *)
        case background
        /// Long-running work with visible progress.
        @available(macOS 10.10, iOS 8.0, *)
        case utility
        /// Standard priority.
        @available(macOS 10.10, iOS 8.0, *)
        case `default`
        /// Work the user started and awaits.
        @available(macOS 10.10, iOS 8.0, *)
        case userInitiated
        /// Work that keeps the interface responsive.
        @available(macOS 10.10, iOS 8.0, *)
        case userInteractive
        /// No class is requested.
        case unspecified

        /// Makes the class for a C `qos_class_t`, or nil for a value that names none.
        @available(macOS 10.10, iOS 8.0, *)
        public init?(rawValue: qos_class_t) {
            switch rawValue {
            case QOS_CLASS_BACKGROUND: self = .background
            case QOS_CLASS_UTILITY: self = .utility
            case QOS_CLASS_DEFAULT: self = .default
            case QOS_CLASS_USER_INITIATED: self = .userInitiated
            case QOS_CLASS_USER_INTERACTIVE: self = .userInteractive
            case QOS_CLASS_UNSPECIFIED: self = .unspecified
            default: return nil
            }
        }

        /// The C `qos_class_t` for this class.
        @available(macOS 10.10, iOS 8.0, *)
        public var rawValue: qos_class_t {
            switch self {
            case .background: return QOS_CLASS_BACKGROUND
            case .utility: return QOS_CLASS_UTILITY
            case .default: return QOS_CLASS_DEFAULT
            case .userInitiated: return QOS_CLASS_USER_INITIATED
            case .userInteractive: return QOS_CLASS_USER_INTERACTIVE
            case .unspecified: return QOS_CLASS_UNSPECIFIED
            }
        }
    }

    /// Makes a quality of service from a class and a relative priority.
    public init(qosClass: QoSClass, relativePriority: Int) {
        self.qosClass = qosClass
        self.relativePriority = relativePriority
    }

    /// Whether both have the same class and relative priority.
    public static func == (a: DispatchQoS, b: DispatchQoS) -> Bool {
        a.qosClass == b.qosClass && a.relativePriority == b.relativePriority
    }
}

/// Whether a wait ended because it was satisfied or because its time ran out.
@frozen public enum DispatchTimeoutResult: Sendable {
    /// The wait was satisfied before the timeout.
    case success
    /// The timeout passed first.
    case timedOut
}

/// Options for how a work item runs.
public struct DispatchWorkItemFlags: OptionSet, RawRepresentable, Sendable {
    /// Makes the option set from its raw bits.
    public let rawValue: UInt

    /// Makes the option set from its raw bits.
    public init(rawValue: UInt) {
        self.rawValue = rawValue
    }

    // dispatch_block_flags_t's bits.
    /// Runs as a barrier on a concurrent queue, alone with respect to other work.
    public static let barrier = DispatchWorkItemFlags(rawValue: 0x1)
    /// Runs apart from the submitter's context, such as its activity.
    @available(macOS 10.10, iOS 8.0, *)
    public static let detached = DispatchWorkItemFlags(rawValue: 0x2)
    /// Takes the submitter's quality of service and context.
    @available(macOS 10.10, iOS 8.0, *)
    public static let assignCurrentContext = DispatchWorkItemFlags(rawValue: 0x4)
    /// Runs with no quality of service of its own.
    @available(macOS 10.10, iOS 8.0, *)
    public static let noQoS = DispatchWorkItemFlags(rawValue: 0x8)
    /// Prefers the quality of service of the queue it is submitted to.
    @available(macOS 10.10, iOS 8.0, *)
    public static let inheritQoS = DispatchWorkItemFlags(rawValue: 0x10)
    /// Prefers the quality of service of the work item.
    @available(macOS 10.10, iOS 8.0, *)
    public static let enforceQoS = DispatchWorkItemFlags(rawValue: 0x20)
}

/// The block type dispatch functions take.
public typealias _DispatchBlock = @convention(block) () -> Void

// The block functions, which Swift's import of the headers leaves out in
// favor of DispatchWorkItem.
@_silgen_name("dispatch_block_create")
private func dispatchBlockCreate(_ flags: UInt, _ block: _DispatchBlock) -> _DispatchBlock

@_silgen_name("dispatch_block_create_with_qos_class")
private func dispatchBlockCreate(_ flags: UInt, _ qos: UInt32, _ relativePriority: Int32, _ block: _DispatchBlock) -> _DispatchBlock

@_silgen_name("dispatch_block_wait")
private func dispatchBlockWait(_ block: _DispatchBlock, _ timeout: dispatch_time_t) -> Int

@_silgen_name("dispatch_block_notify")
private func dispatchBlockNotify(_ block: _DispatchBlock, _ queue: DispatchQueue, _ notification: _DispatchBlock)

@_silgen_name("dispatch_block_cancel")
private func dispatchBlockCancel(_ block: _DispatchBlock)

@_silgen_name("dispatch_block_testcancel")
private func dispatchBlockTestCancel(_ block: _DispatchBlock) -> Int

/// A block with flags, made with QoS when it has one.
func makeBlock(qos: DispatchQoS, flags: DispatchWorkItemFlags, _ block: @escaping _DispatchBlock) -> _DispatchBlock {
    if qos == .unspecified {
        return dispatchBlockCreate(flags.rawValue, block)
    }
    return dispatchBlockCreate(flags.rawValue, qos.qosClass.rawValue.rawValue, Int32(qos.relativePriority), block)
}

/// A unit of work with flags that can be waited on, cancelled and chained.
@available(macOS 10.10, iOS 8.0, *)
@_objcRuntimeName(_TtC8Dispatch17_DispatchWorkItem)
public class DispatchWorkItem {
    /// The block dispatch runs, as dispatch_block_create made it.
    internal var _block: _DispatchBlock

    /// Makes a work item that runs `block` with the quality of service and flags.
    public init(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], block: @escaping @convention(block) () -> Void) {
        _block = makeBlock(qos: qos, flags: flags, block)
    }

    /// Makes a work item that runs `block` with the flags.
    @available(macOS 11.3, iOS 14.5, watchOS 7.4, tvOS 14.5, *)
    public init(flags: DispatchWorkItemFlags = [], block: @escaping @convention(block) () -> Void) {
        _block = dispatchBlockCreate(flags.rawValue, block)
    }

    /// Runs the work on the calling thread.
    public func perform() {
        _block()
    }

    /// Blocks until the work has finished.
    public func wait() {
        _ = dispatchBlockWait(_block, dispatchTimeForever)
    }

    /// Blocks until the work finishes or the deadline passes.
    public func wait(timeout: DispatchTime) -> DispatchTimeoutResult {
        dispatchBlockWait(_block, timeout.rawValue) == 0 ? .success : .timedOut
    }

    /// Blocks until the work finishes or the wall-clock deadline passes.
    public func wait(wallTimeout: DispatchWallTime) -> DispatchTimeoutResult {
        dispatchBlockWait(_block, wallTimeout.rawValue) == 0 ? .success : .timedOut
    }

    /// Schedules `execute` on `queue` for when the work item has finished.
    public func notify(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], queue: DispatchQueue,
                       execute: @escaping @convention(block) () -> Void) {
        let notification = qos == .unspecified && flags.isEmpty ? execute : makeBlock(qos: qos, flags: flags, execute)
        dispatchBlockNotify(_block, queue, notification)
    }

    /// Schedules another work item on `queue` for when this one has finished.
    public func notify(queue: DispatchQueue, execute: DispatchWorkItem) {
        dispatchBlockNotify(_block, queue, execute._block)
    }

    /// Marks the work item cancelled; work already running isn't interrupted.
    public func cancel() {
        dispatchBlockCancel(_block)
    }

    /// Whether the work item has been cancelled.
    public var isCancelled: Bool {
        dispatchBlockTestCancel(_block) != 0
    }
}
