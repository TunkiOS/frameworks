// The application's own run of its event loop: RunApplicationEventLoop
// and the application-modal windows, what ends each, the quit command's
// default, and what is kept about the user's input.

import Foundation
import GraphiteCore
import GraphiteEvents

/// What the application's event loops keep between calls.
public final class ApplicationRun: @unchecked Sendable {
    /// The program's own.
    public static let shared = ApplicationRun()

    private let lock = NSLock()
    private var runs = 0
    private var quitsRun = false
    private var launchRecordGiven = false
    private var launchEventSent = false
    private var modal: [UInt] = []
    private var modalLoops: [(window: UInt, quits: Bool)] = []
    private var coalesces = true
    private var lastUserEvent: Double = 0
    private var inputObservers: [UInt: (Double) -> Void] = [:]

    public init() {}

    // MARK: RunApplicationEventLoop

    /// RunApplicationEventLoop began; a quit asked for before it began is
    /// forgotten.
    public func beginRun() {
        lock.lock()
        defer { lock.unlock() }
        runs += 1
        quitsRun = false
    }

    /// RunApplicationEventLoop is returning.
    public func endRun() {
        lock.lock()
        defer { lock.unlock() }
        runs = max(0, runs - 1)
        quitsRun = false
    }

    /// Whether RunApplicationEventLoop is running.
    public var isRunning: Bool {
        lock.lock()
        defer { lock.unlock() }
        return runs > 0
    }

    /// QuitApplicationEventLoop: the innermost run is to end. Answers
    /// whether one is running to end.
    @discardableResult
    public func quitRun() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard runs > 0 else { return false }
        quitsRun = true
        return true
    }

    /// Whether the run was told to end.
    public var shouldQuitRun: Bool {
        lock.lock()
        defer { lock.unlock() }
        return quitsRun
    }

    // MARK: The launch Apple event

    /// Whether the event queue should give the record of the Apple event
    /// the application launches with: once, and not after the event was
    /// sent some other way.
    public func takeLaunchRecord() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard !launchRecordGiven, !launchEventSent else { return false }
        launchRecordGiven = true
        return true
    }

    /// Whether the launch Apple event is still to be sent to the
    /// application's handler: once, whoever asks first.
    public func takeLaunchSend() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard !launchEventSent else { return false }
        launchEventSent = true
        return true
    }

    // MARK: Application-modal windows

    /// BeginAppModalStateForWindow: the window becomes the frontmost
    /// modal one. False for a window that is modal already.
    public func beginModalState(for window: UInt) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard !modal.contains(window) else { return false }
        modal.append(window)
        return true
    }

    /// EndAppModalStateForWindow. False for a window that isn't modal.
    public func endModalState(for window: UInt) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard let index = modal.lastIndex(of: window) else { return false }
        modal.remove(at: index)
        return true
    }

    /// The modal windows, the latest last.
    public var modalWindows: [UInt] {
        lock.lock()
        defer { lock.unlock() }
        return modal
    }

    /// RunAppModalLoopForWindow began for a window.
    public func beginModalLoop(for window: UInt) {
        lock.lock()
        defer { lock.unlock() }
        modalLoops.append((window, false))
    }

    /// RunAppModalLoopForWindow is returning.
    public func endModalLoop(for window: UInt) {
        lock.lock()
        defer { lock.unlock() }
        if let index = modalLoops.lastIndex(where: { $0.window == window }) { modalLoops.remove(at: index) }
    }

    /// QuitAppModalLoopForWindow: the window's loop is to end. False for
    /// a window with no loop running.
    public func quitModalLoop(for window: UInt) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard let index = modalLoops.lastIndex(where: { $0.window == window }) else { return false }
        modalLoops[index].quits = true
        return true
    }

    /// Whether the window's loop was told to end.
    public func shouldQuitModalLoop(for window: UInt) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return modalLoops.last { $0.window == window }?.quits ?? true
    }

    // MARK: The user's input

    /// SetMouseCoalescingEnabled's setting, on at first.
    public var coalescesMouse: Bool {
        get {
            lock.lock()
            defer { lock.unlock() }
            return coalesces
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            coalesces = newValue
        }
    }

    /// Whether an event is the user's input: a mouse or keyboard event.
    public static func isUserInput(_ type: EventType) -> Bool {
        type.eventClass == "mous" || type.eventClass == "keyb"
    }

    /// An event arrived in the main queue at a time.
    public func noteArrival(of type: EventType, at time: Double) {
        guard Self.isUserInput(type) else { return }
        lock.lock()
        lastUserEvent = time
        let observers = Array(inputObservers.values)
        lock.unlock()
        for observer in observers { observer(time) }
    }

    /// Has something told of the user's input as it arrives, with its
    /// time, under a number of its own; nil stops the telling.
    public func observeUserInput(id: UInt, _ observer: ((Double) -> Void)?) {
        lock.lock()
        defer { lock.unlock() }
        inputObservers[id] = observer
    }

    /// GetLastUserEventTime: when the user's input last arrived, 0 before
    /// any has.
    public var lastUserEventTime: Double {
        lock.lock()
        defer { lock.unlock() }
        return lastUserEvent
    }
}

public extension CommandEvent {

    /// kHICommandQuit.
    static let quit: UInt32 = 0x7175_6974

    /// kEventAppQuit: the application is asked to quit.
    static let applicationQuit = EventType(eventClass: "appl", kind: 3)

    /// An HICommand's bytes for a menu item's command: that it comes from
    /// a menu (kHICommandFromMenu), the command, the menu's reference as
    /// its bytes, and the item's number after it, in a record of a size.
    static func menuRecord(commandID: UInt32, menu: [UInt8], item: UInt16, size: Int) -> [UInt8] {
        var record: [UInt8] = []
        withUnsafeBytes(of: UInt32(1)) { record.append(contentsOf: $0) }
        withUnsafeBytes(of: commandID) { record.append(contentsOf: $0) }
        record.append(contentsOf: menu)
        withUnsafeBytes(of: item) { record.append(contentsOf: $0) }
        if record.count < size { record.append(contentsOf: [UInt8](repeating: 0, count: size - record.count)) }
        return Array(record.prefix(max(size, 0)))
    }

    /// The command ID of a command process event: the second long of its
    /// HICommand. Nil for any other event.
    static func commandID(of event: CarbonEvent) -> UInt32? {
        guard event.type == EventType(eventClass: "cmds", kind: 1),
              let bytes = event.parameter("----")?.bytes, bytes.count >= 8 else { return nil }
        return bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 4, as: UInt32.self) }
    }
}

public extension EventDispatchTarget {
    /// GetUserFocusEventTarget's target.
    static let userFocus = EventDispatchTarget()
}
