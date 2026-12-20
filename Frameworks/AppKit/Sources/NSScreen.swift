#if os(macOS)
import Foundation

// A screen is a few numbers a platform backend fills in. Until it does, the
// one standard screen stands in.
private enum ScreenState {
    nonisolated(unsafe) static var list: [NSScreen] = []

    /// The standard screen: 1920 by 1080 points at 1x, a menu bar's height off the top.
    static func standard() -> NSScreen {
        let screen = NSScreen()
        screen._compatSet(frame: NSRect(x: 0, y: 0, width: 1920, height: 1080),
                          visibleFrame: NSRect(x: 0, y: 0, width: 1920, height: 1055),
                          backingScaleFactor: 1, localizedName: "Built-in Display", maximumFramesPerSecond: 60)
        return screen
    }
}

@objc @implementation
extension NSScreen {
    private var screenFrame = NSRect(x: 0, y: 0, width: 1920, height: 1080)
    private var screenVisibleFrame = NSRect(x: 0, y: 0, width: 1920, height: 1055)
    private var screenScale: CGFloat = 1
    private var screenName = "Built-in Display"
    private var screenRate = 60

    /// Makes a screen with the standard description.
    @objc override init() { super.init() }

    /// The screens, main one first; the standard one if none were set.
    @objc class var screens: [NSScreen] {
        if ScreenState.list.isEmpty { ScreenState.list = [ScreenState.standard()] }
        return ScreenState.list
    }
    /// The first screen.
    @objc(mainScreen) class var main: NSScreen? { screens.first }
    /// The first screen too: they all have the same depth here.
    @objc(deepestScreen) class var deepest: NSScreen? { screens.first }

    /// The whole screen.
    @objc var frame: NSRect { screenFrame }
    /// The screen without the menu bar and dock.
    @objc var visibleFrame: NSRect { screenVisibleFrame }
    /// Pixels per point.
    @objc var backingScaleFactor: CGFloat { screenScale }
    /// The display's name.
    @objc var localizedName: String { screenName }
    /// The refresh rate.
    @objc var maximumFramesPerSecond: Int { screenRate }
    /// Scales a rectangle up to pixels.
    @objc(convertRectToBacking:) func convertRectToBacking(_ rect: NSRect) -> NSRect {
        NSRect(x: rect.minX * screenScale, y: rect.minY * screenScale, width: rect.width * screenScale, height: rect.height * screenScale)
    }
    /// Scales a rectangle down from pixels.
    @objc(convertRectFromBacking:) func convertRectFromBacking(_ rect: NSRect) -> NSRect {
        NSRect(x: rect.minX / screenScale, y: rect.minY / screenScale, width: rect.width / screenScale, height: rect.height / screenScale)
    }

    /// Describes the screen; for a platform backend.
    @objc(_compatSetFrame:visibleFrame:backingScaleFactor:localizedName:maximumFramesPerSecond:)
    func _compatSet(frame: NSRect, visibleFrame: NSRect, backingScaleFactor scale: CGFloat, localizedName name: String, maximumFramesPerSecond rate: Int) {
        screenFrame = frame
        screenVisibleFrame = visibleFrame
        screenScale = scale > 0 ? scale : 1
        screenName = name
        screenRate = rate
    }
    /// Replaces the list of screens; for a platform backend.
    @objc(_compatSetScreens:) class func _compatSet(screens: [NSScreen]) { ScreenState.list = screens }
}
#endif
