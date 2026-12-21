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
