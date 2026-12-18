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
guard let platform = CPlatform(libraryPath: path, handler: { events.append($0) }) else {
    print("FAIL: could not load \(path)"); exit(1)
}
check(platform.name == "posix", "the library names itself")

let window = platform.makeWindow(title: "w", frame: CGRect(x: 1, y: 2, width: 300, height: 200))!
check(window.frame == CGRect(x: 1, y: 2, width: 300, height: 200), "the frame is what it was made with")
window.frame = CGRect(x: 1, y: 2, width: 320, height: 240)
window.requestRedraw()
platform.pumpEvents(timeout: 0)
check(events == [.resized(window: window.id, width: 320, height: 240), .redraw(window: window.id)], "frame and redraw requests become events: \(events)")

var ticks = 0
var timer = platform.schedule(after: 0.01, repeats: true) { ticks += 1 }
check(timer != nil, "a timer is made")
for _ in 0..<5 { platform.pumpEvents(timeout: 0.02) }
check(ticks >= 3, "a repeating timer fires repeatedly")
timer = nil
let seen = ticks
for _ in 0..<3 { platform.pumpEvents(timeout: 0.02) }
check(ticks == seen, "releasing the timer stops it")
platform.clipboardText = "text"
check(platform.clipboardText == "text", "the clipboard round-trips")
check(platform.supports(.display), "the display extension is there")
check(!platform.supports(.wifi) && !platform.supports(.bluetooth), "no radio extensions without a backend")
var frames = 0
let link = platform.makeDisplayLink(display: 0) { _, target in frames += 1; check(target > 0, "a frame has a target time") }
check(link != nil && link!.frameDuration > 0, "a display link is made")
link?.start()
for _ in 0..<6 { platform.pumpEvents(timeout: 0.05) }
check(frames >= 3, "a started link calls back each frame")
link?.stop()
var pixels = [UInt32](repeating: 0, count: 16)
check(pixels.withUnsafeBytes { platform.present(window: window, bgra: $0.baseAddress!, width: 4, height: 4, bytesPerRow: 16) }, "a frame is presented")
check(!pixels.withUnsafeBytes { platform.present(window: window, bgra: $0.baseAddress!, width: 4, height: 4, bytesPerRow: 8) }, "a short row stride is refused")
check(platform.randomBytes(count: 32)?.count == 32, "entropy is provided")
setenv("TKP_STORAGE_DIRECTORY", NSTemporaryDirectory() + "tkp-swift-\(getpid())", 1)
if let storage = platform.storage {
    check(storage.value(domain: "d", key: "k") == nil, "nothing stored yet")
    check(storage.set([9, 8, 7], domain: "d", key: "k") && storage.value(domain: "d", key: "k") == [9, 8, 7], "a stored value comes back")
    check(storage.keys(domain: "d") == ["k"], "keys are listed")
    check(storage.purge(domain: "d") && storage.value(domain: "d", key: "k") == nil, "purging removes the domain")
} else {
    check(false, "storage is present")
}
exit(failures == 0 ? { print("ok"); return 0 }() : 1)
