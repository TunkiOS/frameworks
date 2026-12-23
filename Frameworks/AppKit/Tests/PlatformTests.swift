import AppKit
import Foundation

// The platform backend, over the mock platform library (MockPlatform.c) that
// the test script names in TKP_PLATFORM_LIBRARY. The hooks play the person and
// read back what AppKit asked of the platform; windows are numbered in the
// order the platform made them.

private final class PlatformProbe: NSView {
    var events: [NSEvent] = []
    var draws = 0
    override var acceptsFirstResponder: Bool { true }
    override func draw(_ dirtyRect: NSRect) {
        draws += 1
        NSColor(srgbRed: 1, green: 0, blue: 0, alpha: 1).setFill()
        bounds.fill()
    }
    override func mouseDown(with event: NSEvent) { events.append(event) }
    override func mouseUp(with event: NSEvent) { events.append(event) }
    override func mouseDragged(with event: NSEvent) { events.append(event) }
    override func rightMouseDown(with event: NSEvent) { events.append(event) }
    override func keyDown(with event: NSEvent) { events.append(event) }
    override func keyUp(with event: NSEvent) { events.append(event) }
    override func flagsChanged(with event: NSEvent) { events.append(event) }
    override func scrollWheel(with event: NSEvent) { events.append(event) }
}

private final class PlatformMenuTarget: NSObject {
    var chosen = 0
    @objc func choose(_ sender: Any?) { chosen += 1 }
}

func runPlatformTests() {
    guard let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"], let mock = dlopen(path, RTLD_NOW | RTLD_LOCAL) else {
        print("platform tests skipped: TKP_PLATFORM_LIBRARY names no mock platform")
        return
    }
    func hook<T>(_ name: String, _ type: T.Type) -> T {
        guard let symbol = dlsym(mock, name) else { fatalError("the mock platform has no \(name)") }
        return unsafeBitCast(symbol, to: type)
    }
    let windowCount = hook("MockWindowCount", (@convention(c) () -> Int32).self)
    let windowTitle = hook("MockWindowTitle", (@convention(c) (Int32) -> UnsafePointer<CChar>).self)
    let windowVisible = hook("MockWindowVisible", (@convention(c) (Int32) -> Int32).self)
    let windowDestroyed = hook("MockWindowDestroyed", (@convention(c) (Int32) -> Int32).self)
    let windowResizable = hook("MockWindowResizable", (@convention(c) (Int32) -> Int32).self)
    let windowState = hook("MockWindowState", (@convention(c) (Int32) -> Int32).self)
    let windowFrame = hook("MockWindowFrame", (@convention(c) (Int32, UnsafeMutablePointer<Double>) -> Void).self)
    let windowLimits = hook("MockWindowLimits", (@convention(c) (Int32, UnsafeMutablePointer<Double>) -> Void).self)
    let windowPresents = hook("MockWindowPresents", (@convention(c) (Int32) -> Int32).self)
    let presentSize = hook("MockWindowPresentSize", (@convention(c) (Int32, UnsafeMutablePointer<UInt32>) -> Void).self)
    let windowPixel = hook("MockWindowPixel", (@convention(c) (Int32, UInt32, UInt32) -> UInt32).self)
    let activeWindow = hook("MockActiveWindow", (@convention(c) () -> Int32).self)
    let postPointer = hook("MockPostPointer", (@convention(c) (Int32, Int32, Double, Double, UInt32) -> Void).self)
    let postScroll = hook("MockPostScroll", (@convention(c) (Int32, Double, Double, Double, Double) -> Void).self)
    let postKey = hook("MockPostKey", (@convention(c) (Int32, UInt32, Int32, UnsafePointer<CChar>?, UInt32) -> Void).self)
    let postText = hook("MockPostText", (@convention(c) (Int32, UnsafePointer<CChar>) -> Void).self)
    let postFocus = hook("MockPostFocus", (@convention(c) (Int32, Int32) -> Void).self)
    let postClose = hook("MockPostClose", (@convention(c) (Int32) -> Void).self)
    let postResize = hook("MockPostResize", (@convention(c) (Int32, Double, Double) -> Void).self)
    let postDisplays = hook("MockPostDisplaysChanged", (@convention(c) () -> Void).self)
    let postActive = hook("MockPostActive", (@convention(c) (Int32) -> Void).self)
    let menuBarCount = hook("MockMenuBarCount", (@convention(c) () -> Int32).self)
    let menuTag = hook("MockMenuTag", (@convention(c) (UInt32, UnsafePointer<CChar>) -> UInt32).self)
    let chooseMenuItem = hook("MockChooseMenuItem", (@convention(c) (UInt32, UInt32) -> Void).self)
    let statusItemCount = hook("MockStatusItemCount", (@convention(c) () -> Int32).self)
    let statusItemTip = hook("MockStatusItemTip", (@convention(c) () -> UnsafePointer<CChar>).self)
    let clipboardText = hook("MockClipboardText", (@convention(c) () -> UnsafePointer<CChar>).self)
    let setClipboardText = hook("MockSetClipboardText", (@convention(c) (UnsafePointer<CChar>) -> Void).self)
    let setColorScheme = hook("MockSetColorScheme", (@convention(c) (Int32) -> Void).self)

    let app = NSApplication.shared
    /// Runs the loop as NSApplication's run does, for a while.
    func pump(_ seconds: Double = 0.1) {
        let end = Date().addingTimeInterval(seconds)
        while Date() < end {
            if let event = app.nextEvent(matching: .any, until: Date().addingTimeInterval(0.01), inMode: .default, dequeue: true) {
                app.sendEvent(event)
            }
        }
    }
    func frame(_ index: Int32) -> [Double] {
        var values = [Double](repeating: 0, count: 4)
        windowFrame(index, &values)
        return values
    }

    // Screens come from the platform's monitors.
    postDisplays()
    pump()
    let screen = NSScreen.screens.first
    check(NSScreen.screens.count == 1 && screen?.localizedName == "Mock Display", "the screens are the platform's")
    check(screen?.frame == NSRect(x: 0, y: 0, width: 1920, height: 1080) && screen?.visibleFrame == NSRect(x: 0, y: 0, width: 1920, height: 1055),
          "a screen's work area is its visible frame, counted from the bottom")

    // A window that is shown gets a platform window with its content's place, from the top left.
    let made = windowCount()
    let window = NSWindow(contentRect: NSRect(x: 100, y: 200, width: 300, height: 200), styleMask: [.titled, .closable, .resizable, .miniaturizable],
                          backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.title = "Platform"
    check(windowCount() == made, "a window that was never shown has no platform window")
    let probe = PlatformProbe(frame: NSRect(x: 0, y: 0, width: 300, height: 200))
    window.contentView = probe
    window.makeKeyAndOrderFront(nil)
    let index = windowCount() - 1
    check(windowCount() == made + 1 && String(cString: windowTitle(index)) == "Platform" && windowVisible(index) == 1, "showing makes a visible platform window")
    check(frame(index) == [100, 680, 300, 200] && windowResizable(index) == 1, "it has the content's frame and can be resized")
    check(activeWindow() == index, "the key window is the platform's active one")

    // Drawing: the views are composited and presented.
    pump()
    var size = [UInt32](repeating: 0, count: 2)
    presentSize(index, &size)
    check(windowPresents(index) >= 1 && size == [300, 200], "the window's views are presented at its size")
    let pixel = windowPixel(index, 150, 100)
    check(pixel >> 24 == 0xFF && (pixel >> 16) & 0xFF > 0xE0 && (pixel >> 8) & 0xFF < 0x20 && pixel & 0xFF < 0x20, "the frame holds what the view drew: \(String(pixel, radix: 16))")
    let presented = windowPresents(index)
    pump()
    check(windowPresents(index) == presented, "an unchanged window is not presented again")
    probe.needsDisplay = true
    pump()
    check(windowPresents(index) > presented, "a view that needs display is drawn and presented again")

    // Changes to the window go to the platform.
    window.title = "Renamed"
    check(String(cString: windowTitle(index)) == "Renamed", "the title follows")
    window.setFrameOrigin(NSPoint(x: 150, y: 300))
    check(frame(index) == [150, 580, 300, 200], "the place follows")
    window.minSize = NSSize(width: 200, height: 182)
    var limits = [Double](repeating: 0, count: 4)
    windowLimits(index, &limits)
    check(limits == [200, 150, 0, 0], "size limits are the content's, with no largest size")
    window.miniaturize(nil)
    check(windowState(index) == 1, "minimizing")
    window.deminiaturize(nil)
    check(windowState(index) == 0, "and back")

    // Input comes as events in the window's coordinates.
    probe.events = []
    postPointer(index, 0, 50, 30, 1)
    postPointer(index, 1, 60, 40, 1)
    postPointer(index, 2, 60, 40, 0)
    pump()
    let mouse = probe.events
    check(mouse.map(\.type) == [.leftMouseDown, .leftMouseDragged, .leftMouseUp], "a press, a drag and a release: \(mouse.map(\.type.rawValue))")
    if mouse.count == 3 {
        check(mouse[0].locationInWindow == NSPoint(x: 50, y: 170) && mouse[0].clickCount == 1 && mouse[0].window === window, "the press is flipped into the window")
        check(mouse[1].deltaX == 10 && mouse[1].deltaY == 10, "the drag says how far it went")
    }
    probe.events = []
    postPointer(index, 0, 5, 5, 2)
    pump()
    check(probe.events.first?.type == .rightMouseDown && probe.events.first?.buttonNumber == 1, "the secondary button")
    postPointer(index, 2, 5, 5, 0)
    pump()

    probe.events = []
    postKey(index, 0x04, 1, "a", 0)
    postKey(index, 0x04, 0, nil, 0)
    pump()
    check(probe.events.map(\.type) == [.keyDown, .keyUp] && probe.events.first?.characters == "a" && probe.events.first?.keyCode == 0,
          "keys go to the first responder with their text and virtual key code")
    probe.events = []
    postKey(index, 0x08, 1, nil, 0)
    postText(index, "é")
    pump()
    check(probe.events.first?.characters == "é" && probe.events.first?.charactersIgnoringModifiers == "e", "text that follows a key is the key's")
    postKey(index, 0x08, 0, nil, 0)
    pump()
    probe.events = []
    postKey(index, 0xE1, 1, nil, 0)
    pump()
    check(probe.events.first?.type == .flagsChanged && probe.events.first?.modifierFlags.contains(.shift) == true, "a modifier key changes the flags")
    postKey(index, 0xE1, 0, nil, 0)
    pump()
    probe.events = []
    postKey(index, 0x16, 1, nil, 8)
    pump()
    check(probe.events.contains { $0.type == .keyDown && $0.charactersIgnoringModifiers == "s" && $0.modifierFlags.contains(.command) },
          "a command chord carries the layout's character")
    postKey(index, 0x16, 0, nil, 8)
    pump()

    probe.events = []
    postScroll(index, 10, 10, 0, 12)
    pump()
    check(probe.events.first?.type == .scrollWheel && probe.events.first?.scrollingDeltaY == 12 && probe.events.first?.hasPreciseScrollingDeltas == true,
          "scrolling gives the distance in points")

    // The platform resizes and focuses windows.
    postResize(index, 400, 250)
    pump()
    check(window.contentRect(forFrameRect: window.frame) == NSRect(x: 150, y: 250, width: 400, height: 250), "a resize keeps the top left corner")
    let other = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 100, height: 100), styleMask: [.titled], backing: .buffered, defer: false)
    other.isReleasedWhenClosed = false
    other.orderFront(nil)
    let otherIndex = windowCount() - 1
    postFocus(otherIndex, 1)
    pump()
    check(other.isKeyWindow && !window.isKeyWindow, "the window the platform focused is key")
    other.close()
    check(windowDestroyed(otherIndex) == 1, "closing takes the platform window away")
    postClose(index)
    pump()
    check(!window.isVisible && windowDestroyed(index) == 1, "the platform's close button closes the window")

    // The main menu is the platform's menu bar, and choosing an item there sends its action.
    let target = PlatformMenuTarget()
    let saved = app.mainMenu
    let main = NSMenu(title: "Main")
    let appItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    let appMenu = NSMenu(title: "Mock")
    let doIt = NSMenuItem(title: "Do It", action: #selector(PlatformMenuTarget.choose(_:)), keyEquivalent: "d")
    doIt.target = target
    appMenu.addItem(doIt)
    appItem.submenu = appMenu
    main.addItem(appItem)
    app.mainMenu = main
    pump(0.4)
    let tag = menuTag(0, "Do It")
    check(menuBarCount() == 1 && tag != 0, "the menu bar has the application's menu")
    chooseMenuItem(0, tag)
    pump()
    check(target.chosen == 1, "choosing the item sends its action")
    app.mainMenu = saved

    // A status item's picture and tip.
    let status = NSStatusBar.system.statusItem(withLength: 24)
    status.button?.title = "S"
    status.button?.toolTip = "Mock tip"
    pump(0.4)
    check(statusItemCount() >= 1 && String(cString: statusItemTip()) == "Mock tip", "a status item goes to the platform with its tip")
    NSStatusBar.system.removeStatusItem(status)
    pump(0.4)

    // The general pasteboard follows the clipboard.
    let general = NSPasteboard.general
    general.clearContents()
    general.setString("copied here", forType: .string)
    pump()
    check(String(cString: clipboardText()) == "copied here", "text the application copies goes to the clipboard")
    setClipboardText("copied elsewhere")
    postActive(1)
    pump()
    check(general.string(forType: .string) == "copied elsewhere", "what another application copied comes in when this one is active")

    // The colour scheme the person prefers.
    if app.appearance == nil {
        setColorScheme(2)
        pump()
        check(app.effectiveAppearance.name == .darkAqua, "a dark scheme gives the dark appearance")
        setColorScheme(1)
        pump()
        if UserDefaults.standard.persistentDomain(forName: UserDefaults.globalDomain)?["AppleInterfaceStyle"] == nil {
            check(app.effectiveAppearance.name == .aqua, "and a light one the light appearance")
        }
    }
}
