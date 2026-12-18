import CTKP
import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// An event from the platform, reduced to what the frameworks act on.
public enum PlatformEvent: Equatable {
    case closeRequested(window: PlatformWindow.ID)
    case resized(window: PlatformWindow.ID, width: Double, height: Double)
    case moved(window: PlatformWindow.ID, x: Double, y: Double)
    case redraw(window: PlatformWindow.ID)
    case wake
    /// An event kind the layer has no case for yet, with its raw type number.
    case other(type: UInt32)
}

/// A window the platform made.
public final class PlatformWindow {
    /// Identifies a window in the events that name one.
    public struct ID: Hashable { fileprivate let raw: UnsafeRawPointer? }

    /// The platform's handle for the window.
    internal let handle: OpaquePointer
    internal unowned let platform: CPlatform

    /// The window's identity in events.
    public var id: ID { ID(raw: UnsafeRawPointer(handle)) }

    fileprivate init(handle: OpaquePointer, platform: CPlatform) {
        self.handle = handle
        self.platform = platform
    }

    deinit { platform.table.pointee.windowDestroy(handle) }

    /// The window's frame, in points.
    public var frame: CGRect {
        get {
            let r = platform.table.pointee.windowGetFrame(handle)
            return CGRect(x: r.origin.x, y: r.origin.y, width: r.size.width, height: r.size.height)
        }
        set {
            platform.table.pointee.windowSetFrame(
                handle, TKPRect(origin: TKPPoint(x: newValue.origin.x, y: newValue.origin.y),
                                 size: TKPSize(width: newValue.size.width, height: newValue.size.height)))
        }
    }

    /// Asks the platform for a redraw event on its next turn.
    public func requestRedraw() { platform.table.pointee.windowRequestRedraw(handle) }
}

/// What the frameworks need from a platform, as Swift sees it. A platform
/// is provided as a C table (`TKPInterface`) by a shared library, and
/// `CPlatform` is this protocol over such a table; a test double can
/// implement the protocol directly.
public protocol Platform: AnyObject {
    /// A short name for diagnostics.
    var name: String { get }
    /// Seconds from an arbitrary start that never goes backward.
    var monotonicTime: Double { get }
    /// Runs the platform's events and due timers for up to `timeout` seconds; negative waits for one. Returns how many were delivered.
    @discardableResult func pumpEvents(timeout: Double) -> Int
    /// Ends a wait in `pumpEvents`; callable from any thread.
    func wake()
    /// Runs `body` after `interval` seconds, and every `interval` after that if `repeats`; the timer stops when the returned object is released.
    func schedule(after interval: Double, repeats: Bool, _ body: @escaping () -> Void) -> AnyObject?
    /// The clipboard's text.
    var clipboardText: String? { get set }
}

/// A platform behind a `TKPInterface` table.
public final class CPlatform: Platform {
    internal let table: UnsafePointer<TKPInterface>
    private var handler: (PlatformEvent) -> Void
    private var library: UnsafeMutableRawPointer?

    /// Wraps the table a platform library returned, and starts it. `handler` receives every event, inside `pumpEvents`.
    public init?(table: UnsafePointer<TKPInterface>, handler: @escaping (PlatformEvent) -> Void) {
        self.table = table
        self.handler = handler
        var host = TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: nil)
        host.context = Unmanaged.passUnretained(self).toOpaque()
        host.deliverEvent = { context, event in
            let platform = Unmanaged<CPlatform>.fromOpaque(context!).takeUnretainedValue()
            platform.handler(PlatformEvent(event!.pointee))
        }
        guard table.pointee.initialize(&host) == kTKPStatusOK else { return nil }
    }

    /// Loads a platform library by path and wraps the table it exports; nil if it has none for this version.
    public convenience init?(libraryPath: String, handler: @escaping (PlatformEvent) -> Void) {
        guard let library = dlopen(libraryPath, RTLD_NOW | RTLD_LOCAL),
              let symbol = dlsym(library, "TKPGetInterface") else { return nil }
        let get = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)
        guard let table = get(UInt32(kTKPVersion)) else { dlclose(library); return nil }
        self.init(table: table, handler: handler)
        self.library = library
    }

    deinit { table.pointee.shutdown() }

    public var name: String { String(cString: table.pointee.name) }
    public var monotonicTime: Double { table.pointee.monotonicTime() }

    @discardableResult public func pumpEvents(timeout: Double) -> Int { Int(table.pointee.pumpEvents(timeout)) }
    public func wake() { table.pointee.wake() }

    /// Makes a window with the title and frame.
    public func makeWindow(title: String, frame: CGRect) -> PlatformWindow? {
        var window: OpaquePointer?
        let status = title.withCString { title -> TKPStatus in
            var config = TKPWindowConfig(
                size: UInt32(MemoryLayout<TKPWindowConfig>.size), title: title,
                frame: TKPRect(origin: TKPPoint(x: frame.origin.x, y: frame.origin.y),
                                size: TKPSize(width: frame.size.width, height: frame.size.height)),
                resizable: true, borderless: false)
            return table.pointee.windowCreate(&config, &window)
        }
        guard status == kTKPStatusOK, let window else { return nil }
        return PlatformWindow(handle: window, platform: self)
    }

    private final class Timer {
        let platform: CPlatform
        var handle: OpaquePointer?
        let body: () -> Void
        init(platform: CPlatform, body: @escaping () -> Void) { self.platform = platform; self.body = body }
        deinit { if let handle { platform.table.pointee.timerCancel(handle) } }
    }

    public func schedule(after interval: Double, repeats: Bool, _ body: @escaping () -> Void) -> AnyObject? {
        let timer = Timer(platform: self, body: body)
        let context = Unmanaged.passUnretained(timer).toOpaque()
        var handle: OpaquePointer?
        let status = table.pointee.timerCreate(interval, repeats, { context in
            Unmanaged<Timer>.fromOpaque(context!).takeUnretainedValue().body()
        }, context, &handle)
        guard status == kTKPStatusOK else { return nil }
        timer.handle = handle
        return timer
    }

    public var clipboardText: String? {
        get {
            guard let text = table.pointee.clipboardCopyText() else { return nil }
            defer { table.pointee.free(text) }
            return String(cString: text)
        }
        set {
            if let newValue { _ = table.pointee.clipboardSetText(newValue) }
        }
    }
}

extension PlatformEvent {
    fileprivate init(_ event: TKPEvent) {
        let window = PlatformWindow.ID(raw: event.window.map { UnsafeRawPointer($0) })
        switch event.type {
        case kTKPEventWindowCloseRequested: self = .closeRequested(window: window)
        case kTKPEventWindowResized: self = .resized(window: window, width: event.u.resized.size.width, height: event.u.resized.size.height)
        case kTKPEventWindowMoved: self = .moved(window: window, x: event.u.moved.origin.x, y: event.u.moved.origin.y)
        case kTKPEventWindowRedraw: self = .redraw(window: window)
        case kTKPEventWake: self = .wake
        default: self = .other(type: event.type.rawValue)
        }
    }
}

extension CPlatform {
    internal func windowHandle(_ window: PlatformWindow) -> OpaquePointer { window.handle }
}
