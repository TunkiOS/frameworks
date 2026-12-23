#if os(macOS)
import AppKitPrivate
import CoreGraphics
internal import CTKP
import Darwin
import Foundation
import QuartzCore

// The backend that puts the application on a system through the platform
// layer: a library that exports `TKPGetInterface` and answers through its C
// table and the extensions that table names. When the library is there, the
// application's event loop waits in the platform's event pump, the platform's
// input becomes NSEvents, windows that are shown get platform windows, their
// views are composited into frames with QuartzCore and presented through the
// display extension, the main menu and status items go to the desktop
// extension, and the general pasteboard follows the platform's clipboard.
// Without the library nothing here runs and AppKit keeps its own state.
//
// Every call into the platform is made on the main thread, which is the one
// that pumps its events, as the contract requires.

/// Reads a C string the platform lent for the length of a call.
private func text(_ pointer: UnsafePointer<CChar>?) -> String? { pointer.map { String(cString: $0) } }

/// A window of the platform's, with what draws it.
private final class PlatformWindow: LayerCompositorSink {
    weak var window: NSWindow?
    let handle: TKPWindowRef
    let root = CALayer()
    let compositor: LayerCompositor
    /// Set when the window asked to be shown again with no drawing of its own changed.
    var needsPresent = true
    private let present: (TKPWindowRef, UnsafePointer<TKPPixelBuffer>) -> Bool

    init(window: NSWindow, handle: TKPWindowRef, present: @escaping (TKPWindowRef, UnsafePointer<TKPPixelBuffer>) -> Bool) {
        self.window = window
        self.handle = handle
        self.present = present
        compositor = LayerCompositor(root: root, size: .zero)
        root.anchorPoint = .zero
        compositor.sink = self
    }

    func compositor(_ compositor: LayerCompositor, present frame: LayerFrame) -> Bool {
        guard let base = frame.pixels.baseAddress else { return false }
        var buffer = TKPPixelBuffer(size: UInt32(MemoryLayout<TKPPixelBuffer>.size), pixels: base, width: UInt32(frame.width),
                                    height: UInt32(frame.height), stride: frame.stride, format: .bgra8)
        return present(handle, &buffer)
    }
}

/// An event made from the platform's input: a mouse event with the distance moved, a scroll, or a gesture.
final class PlatformEvent: NSEvent {
    var kind: NSEvent.EventType = .applicationDefined
    var point = NSPoint()
    var flags: NSEvent.ModifierFlags = []
    var time: TimeInterval = 0
    var number = 0
    var sequence = 0
    var button = 0
    var clicks = 0
    var force: Float = 0
    var moved = (x: CGFloat(0), y: CGFloat(0))
    var scrolled = (x: CGFloat(0), y: CGFloat(0))
    var precise = false
    var gesturePhase: NSEvent.Phase = []
    var scale: CGFloat = 0
    var angle: Float = 0

    override init() { super.init() }
    /// Never reached: these events are not archived.
    required init?(coder: NSCoder) { nil }

    override var type: NSEvent.EventType { kind }
    override var locationInWindow: NSPoint { point }
    override var modifierFlags: NSEvent.ModifierFlags { flags }
    override var timestamp: TimeInterval { time }
    override var windowNumber: Int { number }
    override var eventNumber: Int { sequence }
    override var buttonNumber: Int { button }
    override var clickCount: Int { clicks }
    override var pressure: Float { force }
    override var deltaX: CGFloat { kind == .scrollWheel ? scrolled.x : kind == .swipe ? scrolled.x : moved.x }
    override var deltaY: CGFloat { kind == .scrollWheel ? scrolled.y : kind == .swipe ? scrolled.y : moved.y }
    override var scrollingDeltaX: CGFloat { kind == .scrollWheel ? scrolled.x : 0 }
    override var scrollingDeltaY: CGFloat { kind == .scrollWheel ? scrolled.y : 0 }
    override var hasPreciseScrollingDeltas: Bool { precise }
    override var phase: NSEvent.Phase { gesturePhase }
    override var magnification: CGFloat { scale }
    override var rotation: Float { angle }
}

/// The platform backend. One exists while the platform library is loaded.
final class AppKitPlatform {
    /// The backend in use, or nil when there is no platform library.
    nonisolated(unsafe) private(set) static var current: AppKitPlatform?
    nonisolated(unsafe) private static var attempted = false

    /// The environment variable naming the platform library to open.
    static let libraryVariable = "TKP_PLATFORM_LIBRARY"

    private let library: UnsafeMutableRawPointer
    let core: UnsafePointer<TKPInterface>
    private var windowing: UnsafePointer<TKPWindowingInterface>?
    private var display: UnsafePointer<TKPDisplayInterface>?
    private var monitors: UnsafePointer<TKPMonitorsInterface>?
    private var desktop: UnsafePointer<TKPDesktopInterface>?
    private weak var application: NSApplication?

    private var windows: [Int: PlatformWindow] = [:]
    private var keys = KeyEventComposer()
    private var pointer = PointerComposer(doubleClickInterval: NSEvent.doubleClickInterval)
    private var mouseEvents = 0
    /// Seconds to add to the platform's clock for the system's.
    private let clockOffset: Double
    /// Set while a change the platform reported is applied to a window, so that it is not sent back.
    private var applyingPlatformChange = false
    /// Set while the platform pumps its events, which must not be pumped again from inside.
    private var pumping = false
    /// What the platform's events ask for that may run a loop of its own (a delegate's alert, a menu item's
    /// action), done once the pump has returned.
    private var afterPump: [() -> Void] = []

    private var menuBar: PlatformMenu?
    private var statusMenus: [UInt32: PlatformMenu] = [:]
    private var statusPictures: [UInt32: (Int, String?)] = [:]
    private var statusNumbers: [ObjectIdentifier: UInt32] = [:]
    private var nextStatusNumber: UInt32 = 1
    private var lastMenuSync = 0.0

    private var pasteboardCount = -1
    private var clipboardText: String?

    private init(library: UnsafeMutableRawPointer, core: UnsafePointer<TKPInterface>) {
        self.library = library
        self.core = core
        clockOffset = ProcessInfo.processInfo.systemUptime - core.pointee.monotonicTime()
    }

    /// Opens the platform library the first time an application is made, and if it is there, installs the
    /// backend in the application.
    static func attach(to application: NSApplication) {
        guard !attempted else { return }
        attempted = true
        let fallback = "libTunkiPlatform.dylib"
        let path = ProcessInfo.processInfo.environment[libraryVariable] ?? fallback
        guard let handle = dlopen(path, RTLD_NOW | RTLD_LOCAL) else { return }
        guard let symbol = dlsym(handle, "TKPGetInterface") else { dlclose(handle); return }
        let get = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)
        guard let table = get(UInt32(kTKPVersion)) else { dlclose(handle); return }
        let platform = AppKitPlatform(library: handle, core: table)
        current = platform
        var host = TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, event in
            guard let event else { return }
            AppKitPlatform.current?.deliver(event.pointee)
        })
        guard table.pointee.initialize(&host) == .success else {
            current = nil
            dlclose(handle)
            return
        }
        platform.start(application)
    }

    private func lookup<T>(_ name: String, _ version: Int32, as type: T.Type) -> UnsafePointer<T>? {
        guard let find = core.pointee.extension, let raw = name.withCString({ find($0, UInt32(version)) }) else { return nil }
        return raw.assumingMemoryBound(to: T.self)
    }

    private func start(_ application: NSApplication) {
        self.application = application
        windowing = lookup(kTKPWindowingExtension, kTKPWindowingVersion, as: TKPWindowingInterface.self)
        display = lookup(kTKPDisplayExtension, kTKPDisplayVersion, as: TKPDisplayInterface.self)
        monitors = lookup(kTKPMonitorsExtension, kTKPMonitorsVersion, as: TKPMonitorsInterface.self)
        desktop = lookup(kTKPDesktopExtension, kTKPDesktopVersion, as: TKPDesktopInterface.self)
        if let identifier = Bundle.main.bundleIdentifier { identifier.withCString { windowing?.pointee.setApplicationId?($0) } }
        updateScreens()
        startDesktop()
        pasteboardCount = NSPasteboard.general.changeCount
        application._compatSetEventSource { [weak self] deadline in
            guard let self, Thread.isMainThread else { Thread.sleep(until: deadline); return }
            self.turn(until: deadline)
        }
        application._compatSetTerminationHandler { [weak self] in
            self?.shutdown()
            exit(0)
        }
    }

    /// Takes the windows down and stops the platform.
    func shutdown() {
        desktop?.pointee.stop?()
        for record in windows.values { core.pointee.windowDestroy(record.handle) }
        windows = [:]
        core.pointee.shutdown()
        AppKitPlatform.current = nil
    }

    // MARK: The loop

    /// One turn of the loop: sends what changed to the platform, waits for its events until the deadline, and
    /// draws what they changed.
    private func turn(until deadline: Date) {
        guard !pumping else { return }
        syncOutbound()
        pumping = true
        _ = core.pointee.pumpEvents(max(0, deadline.timeIntervalSinceNow))
        pumping = false
        for input in keys.flush() { post(input) }
        let work = afterPump
        afterPump = []
        work.forEach { $0() }
        drawWindows()
    }

    /// Does the work now, or after the pump if it is pumping.
    private func later(_ work: @escaping () -> Void) {
        if pumping { afterPump.append(work) } else { work() }
    }

    private func syncOutbound() {
        pushPasteboard()
        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastMenuSync >= 0.25 else { return }
        lastMenuSync = now
        syncMenuBar()
        syncStatusItems()
    }

    private func systemTime(_ timestamp: Double) -> TimeInterval { timestamp + clockOffset }

    private func record(for handle: TKPWindowRef?) -> PlatformWindow? {
        guard let handle else { return nil }
        return windows[Int(bitPattern: handle)]
    }

    private func record(for window: NSWindow) -> PlatformWindow? {
        windows.values.first { $0.window === window }
    }

    // MARK: Events from the platform

    private func deliver(_ event: TKPEvent) {
        let window = record(for: event.window)?.window
        let time = systemTime(event.timestamp)
        switch event.type {
        case .windowCloseRequested:
            later { window?.performClose(nil) }
        case .windowResized, .windowMoved:
            if let record = record(for: event.window) { followPlatformFrame(record) }
        case .windowFocus:
            for input in keys.releaseAll(timestamp: event.timestamp) { post(input) }
            if event.u.focus.focused {
                applying { window?.makeKeyWindow(); window?.makeMainWindow() }
                pullPasteboard()
            } else if let window, window.isKeyWindow {
                applying { window.resignKeyWindow() }
            }
        case .windowRedraw:
            record(for: event.window)?.needsPresent = true
        case .windowScaleChanged:
            updateScreens()
            window?.backingIsStale = true
        case .displaysChanged:
            updateScreens()
        case .pointer:
            if let window { pointerEvent(event, window: window, time: time) }
        case .scroll:
            if let window { scrollEvent(event, window: window, time: time) }
        case .key:
            let key = event.u.key
            for input in keys.key(usage: key.keyCode, down: key.down, isRepeat: key.`repeat`, characters: text(key.characters),
                                  modifiers: event.modifiers.rawValue, timestamp: event.timestamp) { post(input, window: window) }
        case .text:
            for input in keys.text(text(event.u.text.text) ?? "") { post(input, window: window) }
        case .gesture:
            if let window { gestureEvent(event, window: window, time: time) }
        case .applicationActive:
            application?._compatSetActive(event.u.active.active)
            if event.u.active.active { pullPasteboard() }
        case .applicationWillTerminate:
            later { [weak self] in self?.application?.terminate(nil) }
        case .openURL:
            if let link = text(event.u.openURL.url) { later { [weak self] in self?.open(link) } }
        default:
            break
        }
    }

    /// Runs the body with changes to windows not sent back to the platform.
    private func applying(_ body: () -> Void) {
        let outer = applyingPlatformChange
        applyingPlatformChange = true
        body()
        applyingPlatformChange = outer
    }

    private var mainHeight: Double { Double(NSScreen.screens.first?.frame.height ?? 0) }

    /// Gives the window the frame the platform says it has.
    private func followPlatformFrame(_ record: PlatformWindow) {
        guard let window = record.window else { return }
        let frame = core.pointee.windowGetFrame(record.handle)
        let rect = PlatformGeometry.appKitRect(x: frame.origin.x, y: frame.origin.y, width: frame.size.width, height: frame.size.height,
                                               mainHeight: mainHeight)
        let content = NSRect(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
        let target = window.frameRect(forContentRect: content)
        guard target != window.frame else { return }
        applying { window.setFrame(target, display: false) }
    }

    private func flags(_ event: TKPEvent) -> NSEvent.ModifierFlags {
        NSEvent.ModifierFlags(rawValue: PlatformModifiers.appKitFlags(event.modifiers.rawValue) | keys.modifierFlags)
    }

    /// Where a point from the top left of the window's content is in the window's coordinates.
    private func windowPoint(_ point: TKPPoint, in window: NSWindow) -> NSPoint {
        let height = Double(window.contentRect(forFrameRect: window.frame).height)
        let flipped = PlatformGeometry.windowPoint(x: point.x, y: point.y, contentHeight: height)
        return NSPoint(x: flipped.x, y: flipped.y)
    }

    private func pointerEvent(_ event: TKPEvent, window: NSWindow, time: TimeInterval) {
        let info = event.u.pointer
        guard let phase = PointerComposer.Phase(rawValue: info.phase.rawValue) else { return }
        let modifiers = flags(event)
        for composed in pointer.pointer(phase: phase, x: info.location.x, y: info.location.y, buttons: info.buttons.rawValue,
                                        pressure: info.pressure, timestamp: event.timestamp) {
            let made = PlatformEvent()
            // Per button: primary, secondary, any other.
            let kinds: [NSEvent.EventType]
            switch composed.kind {
            case .down: kinds = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
            case .up: kinds = [.leftMouseUp, .rightMouseUp, .otherMouseUp]
            case .dragged: kinds = [.leftMouseDragged, .rightMouseDragged, .otherMouseDragged]
            case .moved: kinds = [.mouseMoved, .mouseMoved, .mouseMoved]
            @unknown default: continue
            }
            made.kind = kinds[min(max(composed.button, 0), 2)]
            made.point = windowPoint(TKPPoint(x: composed.x, y: composed.y), in: window)
            made.flags = modifiers
            made.time = systemTime(composed.timestamp)
            made.number = window.windowNumber
            mouseEvents += 1
            made.sequence = mouseEvents
            made.button = composed.button
            made.clicks = composed.clickCount
            made.force = Float(composed.pressure)
            made.moved = (CGFloat(composed.deltaX), CGFloat(composed.deltaY))
            application?.postEvent(made, atStart: false)
        }
    }

    private func scrollEvent(_ event: TKPEvent, window: NSWindow, time: TimeInterval) {
        let info = event.u.scroll
        let made = PlatformEvent()
        made.kind = .scrollWheel
        made.point = windowPoint(info.location, in: window)
        made.flags = flags(event)
        made.time = time
        made.number = window.windowNumber
        // The platform gives the distance the content moves, in pixels; AppKit's precise deltas are that
        // distance in points, with the same sense.
        let scale = Double(window.backingScaleFactor)
        made.scrolled = (CGFloat(info.dx / scale), CGFloat(info.dy / scale))
        made.precise = true
        application?.postEvent(made, atStart: false)
    }

    private func gestureEvent(_ event: TKPEvent, window: NSWindow, time: TimeInterval) {
        let info = event.u.gesture
        let made = PlatformEvent()
        made.point = windowPoint(info.location, in: window)
        made.flags = flags(event)
        made.time = time
        made.number = window.windowNumber
        switch info.phase {
        case .began: made.gesturePhase = .began
        case .changed: made.gesturePhase = .changed
        case .ended: made.gesturePhase = .ended
        default: made.gesturePhase = .cancelled
        }
        switch info.kind {
        case .pinch:
            made.kind = .magnify
            made.scale = CGFloat(info.magnification)
        case .rotate:
            made.kind = .rotate
            made.angle = Float(info.rotation * 180 / .pi)
        default:
            // A swipe's deltas are -1, 0 or 1: AppKit's are positive to the left and up.
            made.kind = .swipe
            made.scrolled = (CGFloat(-info.direction.x.rounded()), CGFloat(-info.direction.y.rounded()))
        }
        application?.postEvent(made, atStart: false)
    }

    private func post(_ input: ComposedInput, window: NSWindow? = nil) {
        switch input {
        case .key(let key):
            let kind: NSEvent.EventType = key.kind == .keyDown ? .keyDown : key.kind == .keyUp ? .keyUp : .flagsChanged
            guard let made = NSEvent.keyEvent(with: kind, location: .zero, modifierFlags: NSEvent.ModifierFlags(rawValue: key.modifierFlags),
                                              timestamp: systemTime(key.timestamp), windowNumber: (window ?? NSWindow._compatKeyWindow())?.windowNumber ?? 0,
                                              context: nil, characters: key.characters ?? "", charactersIgnoringModifiers: key.charactersIgnoringModifiers ?? "",
                                              isARepeat: key.isRepeat, keyCode: key.keyCode) else { return }
            application?.postEvent(made, atStart: false)
        case .insertText(let text):
            // Text an input method composed comes with no key, and goes to the first responder as typed text.
            later { Self.insert(text, into: window) }
        @unknown default:
            break
        }
    }

    private static func insert(_ text: String, into window: NSWindow?) {
        guard let responder = (window ?? NSWindow._compatKeyWindow())?.firstResponder else { return }
        if let client = responder as? NSTextInputClient {
            client.insertText(text, replacementRange: NSRange(location: NSNotFound, length: 0))
        } else {
            responder.insertText(text)
        }
    }

    private func open(_ link: String) {
        guard let application, let delegate = application.delegate else { return }
        let url = link.contains("://") ? URL(string: link) : URL(fileURLWithPath: link)
        guard let url else { return }
        if (delegate as AnyObject).responds(to: #selector(NSApplicationDelegate.application(_:open:))) {
            delegate.application?(application, open: [url])
        } else if url.isFileURL {
            _ = delegate.application?(application, openFile: url.path)
        }
    }

    // MARK: Screens

    /// Describes the screens from the platform's displays, the primary one first.
    private func updateScreens() {
        var screens: [NSScreen] = []
        if let monitors, let copy = monitors.pointee.copySnapshot {
            var snapshot: UnsafePointer<TKPMonitorSnapshot>?
            if copy(&snapshot) == .success, let snapshot {
                let list = (0..<snapshot.pointee.count).compactMap { snapshot.pointee.monitors?[$0] }
                    .filter { $0.enabled && $0.mirrorSource == 0 }
                    .sorted { $0.primary && !$1.primary }
                let main = list.first.map { $0.bounds.size.height } ?? 0
                for (index, monitor) in list.enumerated() {
                    let hasWork = monitor.fields.contains(.workArea)
                    let visible = hasWork ? monitor.workArea : monitor.bounds
                    screens.append(screen(bounds: monitor.bounds, visible: visible, main: main, scale: monitor.scale,
                                          rate: monitor.refreshRate, name: text(monitor.name) ?? "Display \(index + 1)"))
                }
                monitors.pointee.destroySnapshot?(snapshot)
            }
        }
        if screens.isEmpty {
            var infos: [TKPDisplayInfo] = []
            for index in 0..<core.pointee.displayCount() {
                var info = TKPDisplayInfo()
                info.size = UInt32(MemoryLayout<TKPDisplayInfo>.size)
                if core.pointee.displayInfo(index, &info) == .success { infos.append(info) }
            }
            let main = infos.first?.frame.size.height ?? 0
            for (index, info) in infos.enumerated() {
                screens.append(screen(bounds: info.frame, visible: info.frame, main: main, scale: info.scale, rate: info.refreshRate,
                                      name: "Display \(index + 1)"))
            }
        }
        guard !screens.isEmpty else { return }
        NSScreen._compatSet(screens: screens)
    }

    private func screen(bounds: TKPRect, visible: TKPRect, main: Double, scale: Double, rate: Double, name: String) -> NSScreen {
        func rect(_ r: TKPRect) -> NSRect {
            let flipped = PlatformGeometry.appKitRect(x: r.origin.x, y: r.origin.y, width: r.size.width, height: r.size.height, mainHeight: main)
            return NSRect(x: flipped.x, y: flipped.y, width: flipped.width, height: flipped.height)
        }
        let made = NSScreen()
        made._compatSet(frame: rect(bounds), visibleFrame: rect(visible), backingScaleFactor: CGFloat(scale > 0 ? scale : 1),
                        localizedName: name, maximumFramesPerSecond: rate > 0 ? Int(rate.rounded()) : 60)
        return made
    }

    // MARK: Windows

    /// The platform's rectangle for a window's content.
    private func platformFrame(of window: NSWindow) -> TKPRect {
        let content = window.contentRect(forFrameRect: window.frame)
        let flipped = PlatformGeometry.platformRect(x: Double(content.minX), y: Double(content.minY), width: Double(content.width),
                                                    height: Double(content.height), mainHeight: mainHeight)
        return TKPRect(origin: TKPPoint(x: flipped.x, y: flipped.y), size: TKPSize(width: flipped.width, height: flipped.height))
    }

    /// The window was ordered onto the screen: it gets a platform window the first time.
    func windowDidShow(_ window: NSWindow) {
        guard !applyingPlatformChange else { return }
        if let record = record(for: window) {
            core.pointee.windowSetVisible(record.handle, true)
            return
        }
        var config = TKPWindowConfig()
        config.size = UInt32(MemoryLayout<TKPWindowConfig>.size)
        config.frame = platformFrame(of: window)
        config.resizable = window.styleMask.contains(.resizable)
        config.borderless = !window.styleMask.contains(.titled)
        var handle: TKPWindowRef?
        let status = window.title.withCString { title -> TKPStatus in
            config.title = title
            return core.pointee.windowCreate(&config, &handle)
        }
        guard status == .success, let handle else { return }
        let display = self.display
        let record = PlatformWindow(window: window, handle: handle) { window, buffer in
            display?.pointee.present?(window, buffer) == .success
        }
        windows[Int(bitPattern: handle)] = record
        window.backingIsStale = true
        windowSizeLimitsDidChange(window)
        core.pointee.windowSetVisible(handle, true)
        followPlatformFrame(record)
        if window.isKeyWindow { windowing?.pointee.activate?(handle) }
    }

    /// The window left the screen.
    func windowDidHide(_ window: NSWindow) {
        guard !applyingPlatformChange, let record = record(for: window) else { return }
        core.pointee.windowSetVisible(record.handle, false)
    }

    /// The window closed: its platform window goes.
    func windowDidClose(_ window: NSWindow) {
        guard let record = record(for: window) else { return }
        windows[Int(bitPattern: record.handle)] = nil
        core.pointee.windowDestroy(record.handle)
    }

    func windowFrameDidChange(_ window: NSWindow) {
        guard !applyingPlatformChange, let record = record(for: window) else { return }
        core.pointee.windowSetFrame(record.handle, platformFrame(of: window))
    }

    func windowTitleDidChange(_ window: NSWindow) {
        guard let record = record(for: window) else { return }
        window.title.withCString { core.pointee.windowSetTitle(record.handle, $0) }
    }

    func windowDidBecomeKey(_ window: NSWindow) {
        guard !applyingPlatformChange, let record = record(for: window) else { return }
        windowing?.pointee.activate?(record.handle)
    }

    func windowMiniaturizedDidChange(_ window: NSWindow) {
        guard !applyingPlatformChange, let record = record(for: window) else { return }
        _ = windowing?.pointee.setState?(record.handle, window.isMiniaturized ? .minimized : .normal, -1)
    }

    /// Sends the window's smallest and largest content sizes.
    func windowSizeLimitsDidChange(_ window: NSWindow) {
        guard let record = record(for: window) else { return }
        func content(_ size: NSSize) -> TKPSize {
            guard size.width < CGFloat.greatestFiniteMagnitude / 2, size.height < CGFloat.greatestFiniteMagnitude / 2 else { return TKPSize(width: 0, height: 0) }
            let inner = window.contentRect(forFrameRect: NSRect(origin: .zero, size: size)).size
            return TKPSize(width: Double(max(0, inner.width)), height: Double(max(0, inner.height)))
        }
        windowing?.pointee.setSizeLimits?(record.handle, content(window.minSize), content(window.maxSize))
    }

    /// Whether anything in the window needs drawing.
    private func needsDrawing(_ window: NSWindow) -> Bool {
        if window.backingIsStale { return true }
        func marked(_ view: NSView) -> Bool { !view.isHidden && (view.needsDisplay || view.needsLayout || view.subviews.contains(where: marked)) }
        return window.contentView.map(marked) ?? false
    }

    /// Draws the windows whose views changed, and shows them again where the platform asked.
    private func drawWindows() {
        // A window that went away without closing takes its platform window with it.
        for (key, record) in windows where record.window == nil {
            windows[key] = nil
            core.pointee.windowDestroy(record.handle)
        }
        guard display?.pointee.present != nil else { return }
        for record in windows.values {
            guard let window = record.window, window.isVisible else { continue }
            if needsDrawing(window) || record.root.contents == nil {
                let bitmap = window._compatRenderedBitmap()
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                record.root.bounds = CGRect(origin: .zero, size: bitmap.size)
                record.root.contents = bitmap.cgImage
                CATransaction.commit()
                record.compositor.size = bitmap.size
                record.compositor.scale = window.backingScaleFactor
                record.needsPresent = true
            }
            if record.needsPresent || record.compositor.needsFrame {
                record.needsPresent = false
                record.compositor.setNeedsFrame()
                record.compositor.tick()
            }
        }
    }

    // MARK: Desktop

    private func startDesktop() {
        guard let desktop, let start = desktop.pointee.start else { return }
        var handler = TKPDesktopHandler()
        handler.size = UInt32(MemoryLayout<TKPDesktopHandler>.size)
        handler.menuItemChosen = { _, menu, tag in AppKitPlatform.current?.later { AppKitPlatform.current?.menuItemChosen(menu: menu, tag: tag) } }
        handler.appearanceChanged = { _ in AppKitPlatform.current?.updateAppearance() }
        _ = start(&handler)
        updateAppearance()
    }

    /// Follows the colour scheme the person prefers.
    private func updateAppearance() {
        guard let scheme = desktop?.pointee.colorScheme?() else { return }
        let style: String
        switch scheme {
        case .dark: style = "Dark"
        case .light: style = "Light"
        default: return
        }
        let previous = NSApplication.shared.effectiveAppearance.name
        UserDefaults.standard.register(defaults: ["AppleInterfaceStyle": style])
        guard NSApplication.shared.effectiveAppearance.name != previous else { return }
        for window in NSApplication.shared.windows where window.appearance == nil {
            window.contentView?.notifyInheritedAppearanceChange()
            window.backingIsStale = true
        }
    }

    private func menuItemChosen(menu: UInt32, tag: UInt32) {
        if menu == 0 {
            guard let path = menuBar?.paths[tag] else { return }
            _ = NSMenu._compatChooseMenuBarItem(at: path.map { NSNumber(value: $0) })
            return
        }
        guard let path = statusMenus[menu]?.paths[tag],
              let item = NSStatusBar.system.items.first(where: { statusNumbers[ObjectIdentifier($0)] == menu }),
              var owner = item.menu else { return }
        for index in path.dropLast() {
            guard let next = owner.item(at: index)?.submenu else { return }
            owner = next
        }
        guard let last = path.last, last < owner.numberOfItems else { return }
        owner.update()
        guard owner.item(at: last)?.isEnabled == true else { return }
        owner.performActionForItem(at: last)
    }

    /// Hands the items to the platform as C memory that lasts for the call.
    private func withPlatformItems<R>(_ nodes: [PlatformMenuNode], _ body: (UnsafePointer<TKPMenuItem>?, Int) -> R) -> R {
        var strings: [UnsafeMutablePointer<CChar>] = []
        var arrays: [UnsafeMutablePointer<TKPMenuItem>] = []
        defer {
            strings.forEach { free($0) }
            arrays.forEach { $0.deallocate() }
        }
        func keep(_ string: String) -> UnsafePointer<CChar>? {
            guard let copy = strdup(string) else { return nil }
            strings.append(copy)
            return UnsafePointer(copy)
        }
        func build(_ nodes: [PlatformMenuNode]) -> UnsafePointer<TKPMenuItem>? {
            guard !nodes.isEmpty else { return nil }
            let array = UnsafeMutablePointer<TKPMenuItem>.allocate(capacity: nodes.count)
            arrays.append(array)
            for (index, node) in nodes.enumerated() {
                var item = TKPMenuItem()
                item.size = UInt32(MemoryLayout<TKPMenuItem>.size)
                item.tag = node.tag
                item.title = node.isSeparator ? nil : keep(node.title)
                item.keyEquivalent = node.keyEquivalent.flatMap(keep)
                item.modifiers = TKPModifierFlags(rawValue: node.modifiers)
                item.enabled = node.isEnabled
                item.checked = node.isChecked
                item.separator = node.isSeparator
                item.children = build(node.children)
                item.childCount = node.children.count
                (array + index).initialize(to: item)
            }
            return UnsafePointer(array)
        }
        return body(build(nodes), nodes.count)
    }

    /// The main menu's entries from what NSMenu reports for a menu bar.
    private static func entry(_ dictionary: [String: Any]) -> MenuBarEntry {
        MenuBarEntry(title: dictionary["title"] as? String ?? "", isSeparator: dictionary["separator"] as? Bool ?? false,
                     isHidden: dictionary["hidden"] as? Bool ?? false, isEnabled: dictionary["enabled"] as? Bool ?? true,
                     state: dictionary["state"] as? Int ?? 0, keyEquivalent: dictionary["keyEquivalent"] as? String ?? "",
                     keyEquivalentModifierMask: dictionary["keyEquivalentModifierMask"] as? UInt ?? KeyModifier.command,
                     submenu: (dictionary["submenu"] as? [[String: Any]])?.map(entry))
    }

    /// A menu's entries, through its public interface.
    private static func entries(of menu: NSMenu, depth: Int = 0) -> [MenuBarEntry] {
        menu.items.map { item in
            MenuBarEntry(title: item.title, isSeparator: item.isSeparatorItem, isHidden: item.isHidden, isEnabled: item.isEnabled,
                         state: item.state.rawValue, keyEquivalent: item.keyEquivalent,
                         keyEquivalentModifierMask: item.keyEquivalentModifierMask.rawValue,
                         submenu: depth + 1 < MenuBarModel.maximumDepth ? item.submenu.map { entries(of: $0, depth: depth + 1) } : nil)
        }
    }

    /// Sends the main menu to the platform's menu bar when it changed.
    private func syncMenuBar() {
        guard let setMenu = desktop?.pointee.setMenu else { return }
        let menu = PlatformMenu(entries: NSMenu._compatMenuBarEntries().map(Self.entry))
        guard menu != menuBar else { return }
        menuBar = menu
        _ = withPlatformItems(menu.items) { setMenu(0, $0, $1) }
    }

    /// Sends the status items' pictures, tips and menus when they changed, and takes away those that went.
    private func syncStatusItems() {
        guard let desktop, let setItem = desktop.pointee.setStatusItem else { return }
        var seen = Set<UInt32>()
        for item in NSStatusBar.system.items where item.isVisible {
            let key = ObjectIdentifier(item)
            let number = statusNumbers[key] ?? {
                let made = nextStatusNumber
                nextStatusNumber += 1
                statusNumbers[key] = made
                return made
            }()
            seen.insert(number)
            let menu = PlatformMenu(entries: item.menu.map { Self.entries(of: $0) } ?? [])
            if statusMenus[number] != menu, let setMenu = desktop.pointee.setMenu {
                statusMenus[number] = menu
                _ = withPlatformItems(menu.items) { setMenu(number, $0, $1) }
            }
            guard let bitmap = item.button?.window?._compatRenderedBitmap(), let image = bitmap.cgImage else { continue }
            let width = image.width, height = image.height
            var pixels = [UInt8](repeating: 0, count: width * height * 4)
            pixels.withUnsafeMutableBytes { bytes in
                guard let context = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                              space: CGColorSpaceCreateDeviceRGB(),
                                              bitmapInfo: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue)
                else { return }
                context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            }
            let tip = item.button?.toolTip
            var hasher = Hasher()
            hasher.combine(pixels)
            hasher.combine(width)
            let picture = (hasher.finalize(), tip)
            if let last = statusPictures[number], last.0 == picture.0, last.1 == picture.1 { continue }
            statusPictures[number] = picture
            let tipText = tip ?? ""
            _ = pixels.withUnsafeBytes { bytes in
                tipText.withCString { setItem(number, bytes.baseAddress, UInt32(width), UInt32(height), tip == nil ? nil : $0) }
            }
        }
        for (key, number) in statusNumbers where !seen.contains(number) {
            if statusPictures.removeValue(forKey: number) != nil { desktop.pointee.removeStatusItem?(number) }
            statusMenus[number] = nil
            if !NSStatusBar.system.items.contains(where: { ObjectIdentifier($0) == key }) { statusNumbers[key] = nil }
        }
    }

    // MARK: Pasteboard

    private static let plainText = NSPasteboard.PasteboardType("public.utf8-plain-text")

    /// Sends the general pasteboard to the platform's clipboard after the application changed it.
    private func pushPasteboard() {
        let general = NSPasteboard.general
        guard general.changeCount != pasteboardCount else { return }
        pasteboardCount = general.changeCount
        if let string = general.string(forType: Self.plainText) {
            clipboardText = string
            _ = string.withCString { core.pointee.clipboardSetText($0) }
            return
        }
        guard let setData = windowing?.pointee.clipboardSetData else { return }
        for type in general.types ?? [] {
            guard let mime = PlatformClipboardTypes.mimeType(forPasteboardType: type.rawValue), let data = general.data(forType: type) else { continue }
            _ = data.withUnsafeBytes { bytes in mime.withCString { setData(.general, $0, bytes.baseAddress, bytes.count) } }
            return
        }
    }

    /// Takes the platform's clipboard into the general pasteboard when someone else put something there.
    private func pullPasteboard() {
        guard let copied = core.pointee.clipboardCopyText() else { return }
        let string = String(cString: copied)
        core.pointee.free(copied)
        guard !string.isEmpty, string != clipboardText else { return }
        clipboardText = string
        let general = NSPasteboard.general
        guard general.string(forType: Self.plainText) != string else { return }
        general.clearContents()
        general.setString(string, forType: Self.plainText)
        pasteboardCount = general.changeCount
    }
}
#endif
