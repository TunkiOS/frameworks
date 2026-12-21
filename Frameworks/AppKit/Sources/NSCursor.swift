#if os(macOS)
import Foundation

// The state of the pointer: which cursor is current, a stack for temporary
// ones, and how many times the pointer has been hidden. Nothing here draws;
// a platform backend reads this state.
/// The number of each standard shape, as an archive of the cursor records it.
/// QUIRK: these are the NSCursorType values the system's cursors archive with, and a shape
/// reached by two names (the column resize cursor and resizeLeftRight, say) is one object
/// (observed on macOS 27.0.1); pinned by ApplicationPlaceholderTests.
private let shapeNumbers: [String: Int] = [
    "arrow": 0, "IBeam": 1, "dragLink": 2, "operationNotAllowed": 3, "dragCopy": 5, "closedHand": 11, "openHand": 12,
    "pointingHand": 13, "resizeLeft": 17, "resizeRight": 18, "resizeLeftRight": 19, "crosshair": 20, "resizeUp": 21,
    "resizeDown": 22, "resizeUpDown": 23, "contextualMenu": 24, "disappearingItem": 25, "IBeamVertical": 26,
    "zoomIn": 42, "zoomOut": 43,
]

/// The shapes for dragging a frame's edge or corner, by position, for inward, outward and both
/// ways. An edge dragged inward shows the shape of the opposite edge dragged outward.
private let frameShapes: [UInt: (inward: Int, outward: Int, both: Int)] = [
    1: (36, 31, 32), 2: (27, 38, 28), 4: (31, 36, 32), 8: (38, 27, 28),
    3: (35, 33, 34), 9: (37, 29, 30), 6: (29, 37, 30), 12: (33, 35, 34),
]

// The state of the pointer: which cursor is current, a stack for temporary
// ones, and how many times the pointer has been hidden. Nothing here draws;
// a platform backend reads this state.
private enum CursorState {
    nonisolated(unsafe) static var shared: [Int: NSCursor] = [:]
    nonisolated(unsafe) static var numbers: [ObjectIdentifier: Int] = [:]
    nonisolated(unsafe) static var current: NSCursor?
    nonisolated(unsafe) static var stack: [NSCursor] = []
    nonisolated(unsafe) static var hideCount = 0
    nonisolated(unsafe) static var flags: [ObjectIdentifier: (entered: Bool, exited: Bool)] = [:]

    /// The shared cursor of the shape with the number.
    static func shape(_ number: Int) -> NSCursor {
        if let cursor = shared[number] { return cursor }
        let cursor = NSCursor()
        shared[number] = cursor
        numbers[ObjectIdentifier(cursor)] = number
        return cursor
    }

    /// The shared cursor of the named standard shape.
    static func standard(_ name: String) -> NSCursor { shape(shapeNumbers[name] ?? 0) }
}

@objc @implementation
extension NSCursor {
    private var cursorImage: NSImage?
    private var cursorHotSpot = NSPoint.zero
    /// The standard shape an archive named, read back as the shared cursor of that shape.
    @nonobjc private var archivedShape: Int?

    /// Makes a cursor with no standard shape.
    @objc override init() { super.init() }

    /// Keeps the image and the hot spot as given.
    @objc(initWithImage:hotSpot:) init(image newImage: NSImage, hotSpot point: NSPoint) {
        cursorImage = newImage
        cursorHotSpot = point
        super.init()
    }

    /// Reads a standard cursor's shape number, or a custom cursor's image, and the hot spot, which
    /// is kept as a string such as "{3, 4}".
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        if coder.containsValue(forKey: "NSCursorType") {
            archivedShape = coder.decodeInteger(forKey: "NSCursorType")
        } else {
            cursorImage = coder.decodeObject(of: NSImage.self, forKey: "NSImage")
        }
        if let spot = coder.decodeObject(of: NSString.self, forKey: "NSHotSpot") {
            cursorHotSpot = NSPointFromString(spot as String)
        }
        super.init()
    }

    /// A cursor read from an archive that named a standard shape is that shape's shared cursor.
    @objc(awakeAfterUsingCoder:) public override func awakeAfter(using coder: NSCoder) -> Any? {
        archivedShape.map { CursorState.shape($0) } ?? self
    }

    @objc(initWithImage:foregroundColorHint:backgroundColorHint:hotSpot:)
    convenience init(image newImage: NSImage, foregroundColorHint fg: NSColor?, backgroundColorHint bg: NSColor?, hotSpot: NSPoint) {
        self.init(image: newImage, hotSpot: hotSpot)
    }

    /// Writes a standard cursor's shape number, or a custom cursor's image, and the hot spot.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let number = CursorState.numbers[ObjectIdentifier(self)] {
            coder.encode(number, forKey: "NSCursorType")
        } else {
            coder.encode(image, forKey: "NSImage")
        }
        coder.encode(NSStringFromPoint(hotSpot) as NSString, forKey: "NSHotSpot")
    }

    @objc class var supportsSecureCoding: Bool { true }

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

    /// The standard shape.
    @objc(zoomInCursor) class var zoomIn: NSCursor { CursorState.standard("zoomIn") }
    /// The standard shape.
    @objc(zoomOutCursor) class var zoomOut: NSCursor { CursorState.standard("zoomOut") }
    /// The standard shape; the same cursor as resizeLeftRightCursor.
    @objc(columnResizeCursor) class var columnResize: NSCursor { CursorState.standard("resizeLeftRight") }
    /// The standard shape; the same cursor as resizeUpDownCursor.
    @objc(rowResizeCursor) class var rowResize: NSCursor { CursorState.standard("resizeUpDown") }

    /// The left, right or both-ways resize cursor; the arrow for no direction.
    @objc(columnResizeCursorInDirections:) class func __columnResize(in directions: NSHorizontalDirections) -> NSCursor {
        switch directions.rawValue & NSHorizontalDirections.all.rawValue {
        case NSHorizontalDirections.left.rawValue: return resizeLeft
        case NSHorizontalDirections.right.rawValue: return resizeRight
        case 0: return arrow
        default: return columnResize
        }
    }

    /// The up, down or both-ways resize cursor; the arrow for no direction.
    @objc(rowResizeCursorInDirections:) class func __rowResize(in directions: NSVerticalDirections) -> NSCursor {
        switch directions.rawValue & NSVerticalDirections.all.rawValue {
        case NSVerticalDirections.up.rawValue: return resizeUp
        case NSVerticalDirections.down.rawValue: return resizeDown
        case 0: return arrow
        default: return rowResize
        }
    }

    /// The arrow for no direction or an unknown position.
    @objc(frameResizeCursorFromPosition:inDirections:)
    class func __frameResize(from position: NSCursor.FrameResizePosition, in directions: NSCursorFrameResizeDirections) -> NSCursor {
        guard let shapes = frameShapes[position.rawValue] else { return arrow }
        switch directions.rawValue & 3 {
        case 1: return CursorState.shape(shapes.inward)
        case 2: return CursorState.shape(shapes.outward)
        case 3: return CursorState.shape(shapes.both)
        default: return arrow
        }
    }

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
