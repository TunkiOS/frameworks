#if os(macOS)
import Foundation

// A tracking area is a record: where, what to report, who to tell. The
// window reads it when it routes pointer events; nothing here watches the
// pointer.
@objc @implementation
extension NSTrackingArea {
    private let areaRect: NSRect
    private let areaOptions: NSTrackingArea.Options
    private let areaUserInfo: [AnyHashable: Any]?

    /// Makes an area from its parts; the owner is not retained.
    @objc(initWithRect:options:owner:userInfo:)
    init(rect: NSRect, options: NSTrackingArea.Options, owner: Any?, userInfo: [AnyHashable: Any]?) {
        areaRect = rect
        areaOptions = options
        self.owner = owner as AnyObject?
        areaUserInfo = userInfo
        super.init()
    }

    /// Reads an area from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        areaRect = coder.decodeRect(forKey: "NSRect")
        areaOptions = NSTrackingArea.Options(rawValue: UInt(coder.archivedFlags("NSOptions")))
        owner = coder.decodeObject(forKey: "NSOwner") as AnyObject?
        areaUserInfo = coder.decodeObject(forKey: "NSUserInfo") as? [AnyHashable: Any]
        super.init()
    }

    /// Writes the area to an archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(areaRect, forKey: "NSRect")
        coder.encode(Int(areaOptions.rawValue), forKey: "NSOptions")
        coder.encode(owner, forKey: "NSOwner")
        coder.encodePresent(areaUserInfo as NSDictionary?, forKey: "NSUserInfo")
    }

    /// Another area with the same parts.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        NSTrackingArea(rect: areaRect, options: areaOptions, owner: owner, userInfo: areaUserInfo)
    }

    /// The rectangle, in the owner view's coordinates.
    @objc var rect: NSRect { areaRect }
    /// What the area reports and when it is active.
    @objc var options: NSTrackingArea.Options { areaOptions }
    /// The object that hears about the pointer, not retained.
    @objc private(set) weak var owner: AnyObject?
    /// The dictionary given at creation.
    @objc var userInfo: [AnyHashable: Any]? { areaUserInfo }
}
#endif
