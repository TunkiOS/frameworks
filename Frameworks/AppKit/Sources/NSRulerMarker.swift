#if os(macOS)
import Foundation

// A ruler marker keeps its place and image; its rectangle follows the
// ruler's orientation and baseline. The defaults and the rectangles were
// read from macOS 27.0.1's markers and are pinned by LayoutManagerGlyphTests.

@objc @implementation
extension NSRulerMarker {
    @objc private(set) weak var ruler: NSRulerView?
    private var location: CGFloat = 0
    private var picture = NSImage()
    private var origin = NSPoint.zero
    private var movableFlag = true
    private var removableFlag = false
    private var object: (any NSCopying)?

    /// A marker on the ruler.
    @objc(initWithRulerView:markerLocation:image:imageOrigin:) init(rulerView ruler: NSRulerView, markerLocation location: CGFloat, image: NSImage, imageOrigin: NSPoint) {
        self.ruler = ruler
        self.location = location
        picture = image
        origin = imageOrigin
        super.init()
    }

    /// A marker of no ruler at location 0 with an empty image, for callers that reach the initializer the header
    /// marks unavailable through the runtime; not offered in the header.
    @objc override init() {
        super.init()
    }

    /// Reads the location, origin, flags and image.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        location = CGFloat(coder.decodeDouble(forKey: "NSLocation"))
        origin = coder.decodePoint(forKey: "NSImageOrigin")
        movableFlag = coder.containsValue(forKey: "NSMovable") ? coder.decodeBool(forKey: "NSMovable") : true
        removableFlag = coder.decodeBool(forKey: "NSRemovable")
        picture = coder.decodeObject(forKey: "NSImage") as? NSImage ?? NSImage()
        super.init()
    }

    /// Writes the location, origin, flags and image.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(location), forKey: "NSLocation")
        coder.encode(origin, forKey: "NSImageOrigin")
        coder.encode(movableFlag, forKey: "NSMovable")
        coder.encode(removableFlag, forKey: "NSRemovable")
        coder.encode(picture, forKey: "NSImage")
    }

    /// A new marker with the same settings on the same ruler.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = NSRulerMarker(rulerView: ruler ?? NSRulerView(scrollView: nil, orientation: .horizontalRuler), markerLocation: location, image: picture, imageOrigin: origin)
        made.isMovable = movableFlag
        made.isRemovable = removableFlag
        made.representedObject = object
        return made
    }

    @objc var markerLocation: CGFloat {
        get { location }
        set { location = newValue }
    }
    @objc var image: NSImage {
        get { picture }
        set { picture = newValue }
    }
    @objc var imageOrigin: NSPoint {
        get { origin }
        set { origin = newValue }
    }
    @objc(movable) var isMovable: Bool {
        @objc(isMovable) get { movableFlag }
        set { movableFlag = newValue }
    }
    @objc(removable) var isRemovable: Bool {
        @objc(isRemovable) get { removableFlag }
        set { removableFlag = newValue }
    }
    /// Never: a drag is not followed here.
    @objc(dragging) var isDragging: Bool { @objc(isDragging) get { false } }
    @objc var representedObject: (any NSCopying)? {
        get { object }
        set { object = newValue }
    }

    /// Whether the ruler runs across.
    @nonobjc private final var horizontal: Bool { (ruler?.orientation ?? .horizontalRuler) == .horizontalRuler }

    /// Along a horizontal ruler the image's origin sits at the location on the baseline, the image above it; along a vertical one, the same turned.
    @objc var imageRectInRuler: NSRect {
        let size = picture.size
        let baseline = ruler?.baselineLocation ?? 0
        let offset = ruler?.originOffset ?? 0
        if horizontal {
            return NSRect(x: location + offset - origin.x, y: baseline - (size.height - origin.y), width: size.width, height: size.height)
        }
        return NSRect(x: baseline - origin.x, y: location + offset - origin.y, width: size.width, height: size.height)
    }

    /// The image's extent past its origin across the ruler.
    @objc var thicknessRequiredInRuler: CGFloat {
        let size = picture.size
        return horizontal ? size.height - origin.y : size.width - origin.x
    }

    /// Draws the image in its rectangle.
    @objc(drawRect:) func draw(_ rect: NSRect) {
        let box = imageRectInRuler
        guard box.intersects(rect) else { return }
        picture.draw(in: box, from: .zero, operation: .sourceOver, fraction: 1)
    }

    /// QUIRK: no for an event that starts no drag, as an event made with no type; observed on macOS 27.0.1, pinned by LayoutManagerGlyphTests.
    @objc(trackMouse:adding:) func trackMouse(_ mouseDownEvent: NSEvent, adding isAdding: Bool) -> Bool {
        guard movableFlag || isAdding, mouseDownEvent.type == .leftMouseDown else { return false }
        return ruler?.trackMarker(self, withMouseEvent: mouseDownEvent) ?? false
    }
}
#endif
