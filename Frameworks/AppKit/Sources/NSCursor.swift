#if os(macOS)
import Foundation

// The state of the pointer: which cursor is current, a stack for temporary
// ones, and how many times the pointer has been hidden. Nothing here draws;
// a platform backend reads this state.
private enum CursorState {
    nonisolated(unsafe) static var shared: [String: NSCursor] = [:]
    nonisolated(unsafe) static var names: [ObjectIdentifier: String] = [:]
    nonisolated(unsafe) static var current: NSCursor?
    nonisolated(unsafe) static var stack: [NSCursor] = []
    nonisolated(unsafe) static var hideCount = 0
    nonisolated(unsafe) static var flags: [ObjectIdentifier: (entered: Bool, exited: Bool)] = [:]

    static func standard(_ name: String) -> NSCursor {
        if let cursor = shared[name] { return cursor }
        let cursor = NSCursor()
        shared[name] = cursor
        names[ObjectIdentifier(cursor)] = name
        return cursor
    }
}

@objc @implementation
extension NSCursor {
    private var cursorImage: NSImage?
    private var cursorHotSpot = NSPoint.zero

    /// Makes a cursor with no standard shape.
    @objc override init() { super.init() }

    /// Keeps the image and the hot spot as given.
    @objc(initWithImage:hotSpot:) init(image newImage: NSImage, hotSpot point: NSPoint) {
        cursorImage = newImage
        cursorHotSpot = point
        super.init()
    }

    /// The image given, or an empty one.
    @objc var image: NSImage {
        if let cursorImage { return cursorImage }
        let empty = NSImage(size: .zero)
        cursorImage = empty
        return empty
    }

    @objc var hotSpot: NSPoint { cursorHotSpot }

    /// The standard shape.
    @objc(arrowCursor) class var arrow: NSCursor { CursorState.standard("arrow") }
    /// The standard shape.
    @objc(IBeamCursor) class var iBeam: NSCursor { CursorState.standard("IBeam") }
    /// The standard shape.
    @objc(pointingHandCursor) class var pointingHand: NSCursor { CursorState.standard("pointingHand") }
    /// The standard shape.
    @objc(crosshairCursor) class var crosshair: NSCursor { CursorState.standard("crosshair") }
    /// The standard shape.
    @objc(closedHandCursor) class var closedHand: NSCursor { CursorState.standard("closedHand") }
    /// The standard shape.
    @objc(openHandCursor) class var openHand: NSCursor { CursorState.standard("openHand") }
    /// The standard shape.
    @objc(operationNotAllowedCursor) class var operationNotAllowed: NSCursor { CursorState.standard("operationNotAllowed") }
    /// The standard shape.
    @objc(resizeUpCursor) class var resizeUp: NSCursor { CursorState.standard("resizeUp") }
    /// The standard shape.
    @objc(resizeDownCursor) class var resizeDown: NSCursor { CursorState.standard("resizeDown") }
    /// The standard shape.
    @objc(resizeUpDownCursor) class var resizeUpDown: NSCursor { CursorState.standard("resizeUpDown") }
    /// The standard shape.
    @objc(resizeLeftCursor) class var resizeLeft: NSCursor { CursorState.standard("resizeLeft") }
    /// The standard shape.
    @objc(resizeRightCursor) class var resizeRight: NSCursor { CursorState.standard("resizeRight") }
    /// The standard shape.
    @objc(resizeLeftRightCursor) class var resizeLeftRight: NSCursor { CursorState.standard("resizeLeftRight") }
    /// The standard shape.
    @objc(disappearingItemCursor) class var disappearingItem: NSCursor { CursorState.standard("disappearingItem") }
    /// The standard shape.
    @objc(dragCopyCursor) class var dragCopy: NSCursor { CursorState.standard("dragCopy") }
    /// The standard shape.
    @objc(dragLinkCursor) class var dragLink: NSCursor { CursorState.standard("dragLink") }
    /// The standard shape.
    @objc(contextualMenuCursor) class var contextualMenu: NSCursor { CursorState.standard("contextualMenu") }
    /// The standard shape.
    @objc(IBeamCursorForVerticalLayout) class var iBeamCursorForVerticalLayout: NSCursor { CursorState.standard("IBeamVertical") }

    /// The cursor in effect, the arrow if none was set.
    @objc(currentCursor) class var current: NSCursor { CursorState.current ?? CursorState.standard("arrow") }
    /// The cursor the system shows; the same as the current one here.
    @objc(currentSystemCursor) class var currentSystem: NSCursor? { current }

    /// Hides the pointer, counting.
    @objc class func hide() { CursorState.hideCount += 1 }
    /// Undoes one hide; extra calls are ignored.
    @objc class func unhide() { if CursorState.hideCount > 0 { CursorState.hideCount -= 1 } }
    /// Not tracked yet.
    @objc class func setHiddenUntilMouseMoves(_ flag: Bool) {}
    /// Pops the stack and makes the popped cursor current.
    @objc(pop) class func pop() { CursorState.current = CursorState.stack.popLast() }

    /// Makes this the current cursor.
    @objc func set() { CursorState.current = self }
    /// Saves the current cursor on the stack and makes this current.
    @objc func push() {
        CursorState.stack.append(NSCursor.current)
        set()
    }
    /// Pops the stack and makes the popped cursor current.
    @objc(pop) func pop() { NSCursor.pop() }
    /// Records whether to set on mouse entry.
    @objc(setOnMouseEntered:) func setOnMouseEntered(_ flag: Bool) {
        CursorState.flags[ObjectIdentifier(self), default: (false, false)].entered = flag
    }
    /// Records whether to set on mouse exit.
    @objc(setOnMouseExited:) func setOnMouseExited(_ flag: Bool) {
        CursorState.flags[ObjectIdentifier(self), default: (false, false)].exited = flag
    }
    /// Whether to set on mouse entry.
    @objc(setOnMouseEntered) var isSetOnMouseEntered: Bool {
        @objc(isSetOnMouseEntered) get { CursorState.flags[ObjectIdentifier(self)]?.entered ?? false }
    }
    /// Whether to set on mouse exit.
    @objc(setOnMouseExited) var isSetOnMouseExited: Bool {
        @objc(isSetOnMouseExited) get { CursorState.flags[ObjectIdentifier(self)]?.exited ?? false }
    }
    /// Sets this cursor.
    @objc(mouseEntered:) func mouseEntered(_ event: NSEvent) { set() }
    /// Does nothing.
    @objc(mouseExited:) func mouseExited(_ event: NSEvent) {}
}
#endif
