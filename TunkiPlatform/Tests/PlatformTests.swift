import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import TunkiPlatform

// The Swift layer over a platform library, run against the POSIX one.
var failures = 0
func check(_ condition: @autoclosure () -> Bool, _ message: String, line: Int = #line) {
    if !condition() { print("FAIL line \(line): \(message)"); failures += 1 }
}

var events: [PlatformEvent] = []
let path = CommandLine.arguments.dropFirst().first ?? "libTunkiPlatform.so"
let platform: CPlatform
do { platform = try CPlatform(libraryPath: path, handler: { events.append($0) }) } catch {
    print("FAIL: could not load \(path): \(error)"); exit(1)
}
check((try? CPlatform(libraryPath: "/no/such/library", handler: { _ in })) == nil, "a missing library throws")
check(platform.name == "posix", "the library names itself")

let window = try! platform.makeWindow(title: "w", frame: CGRect(x: 1, y: 2, width: 300, height: 200))
check(window.frame == CGRect(x: 1, y: 2, width: 300, height: 200), "the frame is what it was made with")
window.frame = CGRect(x: 1, y: 2, width: 320, height: 240)
window.requestRedraw()
platform.pumpEvents(timeout: 0)
check(events == [.resized(window: window.id, size: CGSize(width: 320, height: 240)), .redraw(window: window.id)], "frame and redraw requests become events: \(events)")

var ticks = 0
var timer: AnyObject? = try! platform.schedule(after: 0.01, repeats: true) { ticks += 1 }
for _ in 0..<5 { platform.pumpEvents(timeout: 0.02) }
check(ticks >= 3, "a repeating timer fires repeatedly")
timer = nil
let seen = ticks
for _ in 0..<3 { platform.pumpEvents(timeout: 0.02) }
check(ticks == seen, "releasing the timer stops it")
try! platform.setClipboardText("text")
check((try! platform.clipboardText()) == "text", "the clipboard round-trips")
check(platform.supports(.display), "the display extension is there")
check(!platform.supports(.wifi) && !platform.supports(.bluetooth), "no radio extensions without a backend")
var frames = 0
let link = try! platform.makeDisplayLink(display: 0) { _, target in frames += 1; check(target > 0, "a frame has a target time") }
check(link.frameDuration > 0, "a display link has a frame duration")
link.start()
for _ in 0..<6 { platform.pumpEvents(timeout: 0.05) }
check(frames >= 3, "a started link calls back each frame")
link.stop()
var pixels = [UInt32](repeating: 0, count: 16)
check((try? pixels.withUnsafeBytes { try platform.present(window: window, bgra: $0.baseAddress!, width: 4, height: 4, bytesPerRow: 16) }) != nil, "a frame is presented")
check((try? pixels.withUnsafeBytes { try platform.present(window: window, bgra: $0.baseAddress!, width: 4, height: 4, bytesPerRow: 8) }) == nil, "a short row stride throws")
check((try? platform.randomBytes(count: 32))?.count == 32, "entropy is provided")
setenv("TKP_STORAGE_DIRECTORY", NSTemporaryDirectory() + "tkp-swift-\(getpid())", 1)
do {
    let storage = try platform.storage()
    check(try! storage.value(domain: "d", key: "k") == nil, "nothing stored yet")
    try storage.set([9, 8, 7], domain: "d", key: "k")
    check(try! storage.value(domain: "d", key: "k") == [9, 8, 7], "a stored value comes back")
    check(try! storage.keys(domain: "d") == ["k"], "keys are listed")
    try storage.purge(domain: "d")
    check(try! storage.value(domain: "d", key: "k") == nil, "purging removes the domain")
    do { try storage.set([1], domain: "../x", key: "k"); check(false, "a bad domain throws") } catch let error as PlatformError { check(error.status == .invalid, "a bad domain is invalid") }
} catch {
    check(false, "storage works: \(error)")
}

// Loop integration: a descriptor of the platform's own, watches, and work posted from elsewhere.
check(platform.pollDescriptor != nil, "the loop has a descriptor to poll")
do {
    var fds: [Int32] = [0, 0]
    check(pipe(&fds) == 0, "a pipe is made")
    var seen: [WatchEvents] = []
    let watch = try platform.watch(descriptor: fds[0], interests: .readable) { events in
        var byte: UInt8 = 0
        _ = read(fds[0], &byte, 1)
        seen.append(events)
    }
    var byte: UInt8 = 1
    _ = write(fds[1], &byte, 1)
    platform.pumpEvents(timeout: 1.0)
    check(seen == [.readable], "a watched descriptor reports it is readable")
    withExtendedLifetime(watch) {}
    var posted = 0
    try platform.post { posted += 1 }
    platform.pumpEvents(timeout: 0.5)
    check(posted == 1, "posted work runs in the loop")
    check(platform.nextDeadline == nil, "no deadline with nothing scheduled")
    close(fds[0]); close(fds[1])
} catch {
    check(false, "loop integration works: \(error)")
}
check(platform.nativeDisplay == nil, "a headless platform has no native display")

// Windowing: state, parents, cursors, typed clipboard data and text input.
do {
    let windowing = try platform.windowing()
    let parent = try platform.makeWindow(title: "parent", frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    let popup = try platform.makeWindow(title: "popup", frame: CGRect(x: 0, y: 0, width: 50, height: 50))
    check(windowing.state(of: parent) == .normal, "a window starts normal")
    try windowing.setState(.fullscreen(display: 0), of: parent)
    check(windowing.state(of: parent) == .fullscreen(), "a window can be made fullscreen")
    do { try windowing.setState(.fullscreen(display: 9), of: parent); check(false, "a missing display throws") } catch let error as PlatformError { check(error.status == .invalid, "a missing display is invalid") }
    windowing.activate(parent)
    check(windowing.isActive(parent) && !windowing.isActive(popup), "one window is active")
    try windowing.setParent(parent, role: .popup, anchor: CGRect(x: 1, y: 1, width: 10, height: 10), of: popup)
    do { try windowing.setParent(nil, role: .popup, of: popup); check(false, "a popup without a parent throws") } catch {}
    windowing.setCursor(.pointingHand, of: parent)
    try windowing.setCursorImage(bgra: [0, 0, 0, 255], width: 1, height: 1, hotSpot: .zero, of: parent)
    try windowing.setPointerLocked(true, of: parent)
    check(try! windowing.clipboardData(type: "image/png") == nil, "an absent clipboard type is nil")
    try windowing.setClipboardData(Data([1, 2, 3]), type: "image/png")
    check(try! windowing.clipboardData(type: "image/png") == Data([1, 2, 3]), "typed clipboard data round-trips")
    check(try! windowing.clipboardTypes() == ["image/png"], "clipboard types are listed")
    windowing.setDropTypes(["text/uri-list"], of: parent)
    parent.beginTextInput(purpose: .email)
    parent.setCaret(CGRect(x: 1, y: 2, width: 1, height: 10))
    parent.setSurroundingText("hello", cursor: 5, anchor: 5)
    parent.endTextInput()
} catch {
    check(false, "windowing works: \(error)")
}
check(!platform.supports(.desktop) && !platform.supports(.secrets) && !platform.supports(.audio), "services without a backend are absent")
check(platform.supports(.windowing), "the windowing extension is there")

// Input from outside, and permissions.
do {
    var received: [PlatformEvent] = []
    let host = try CPlatform(libraryPath: path, handler: { received.append($0) })
    let window = try host.makeWindow(title: "i", frame: .zero)
    host.pumpEvents(timeout: 0)
    received.removeAll()
    var move = TKPEvent()
    move.type = .pointer
    move.u.pointer.phase = .move
    move.u.pointer.kind = .pen
    move.u.pointer.buttons = .primary
    for x in 1...3 { move.u.pointer.location = TKPPoint(x: Double(x), y: 0); try host.inject(move, in: window) }
    host.pumpEvents(timeout: 0)
    if case .pointer(_, let phase, let location, _, let kind, let buttons, _, _)? = received.first, received.count == 1 {
        check(phase == .move && location.x == 3 && kind == .pen && buttons == .primary, "pointer moves coalesce and carry kind and buttons")
    } else {
        check(false, "one coalesced pointer event arrives, got \(received)")
    }
    let permissions = try host.permissions()
    check(permissions.status(of: .notifications) == .allowed && permissions.status(of: .camera) == .unsupported, "permission statuses are reported")
    var answers: [(Permission, PermissionStatus)] = []
    try permissions.request(.camera) { answers.append(($0, $1)) }
    host.pumpEvents(timeout: 0.1)
    check(answers.count == 1 && answers[0].0 == .camera && answers[0].1 == .unsupported, "a permission request is answered in the loop")
} catch {
    check(false, "input and permissions work: \(error)")
}

// The overlay on the C types.
let rect = CGRect(x: 1.5, y: 2.5, width: 30, height: 40)
check(TKPRect(rect).cgRect == rect, "rectangles round-trip")
check(TKPPoint(CGPoint(x: 3, y: 4)).cgPoint == CGPoint(x: 3, y: 4) && TKPSize(CGSize(width: 5, height: 6)).cgSize == CGSize(width: 5, height: 6), "points and sizes round-trip")
let modifiers: KeyModifiers = [.shift, .command]
check(modifiers.contains(.shift) && !modifiers.contains(.control) && modifiers.rawValue == 0b1001, "modifier flags keep the C bit values")
check(PlatformError(.invalid) == PlatformError(.invalid) && PlatformError(.noMemory).description == "out of memory", "errors describe themselves")
check(TKPStatus.success.rawValue == 0 && TKPEventType.windowResized.rawValue == 2 && TKPPixelFormat.rgba8.rawValue == 1, "enum values are the C ones")
check(TKPModifierFlags.alt.rawValue == 4 && TKPGATTProperties.notify.rawValue == 16 && TKPStreamEvents.writable.rawValue == 2, "option sets import with the C bits")
check(kTKPDisplayExtension == "org.tunki.display" && kTKPVersion == 1, "string and number constants import")
do { _ = try platform.makeWindow(title: "ok", frame: .zero) } catch { check(false, "a window can be made: \(error)") }
exit(failures == 0 ? { print("ok"); return 0 }() : 1)
