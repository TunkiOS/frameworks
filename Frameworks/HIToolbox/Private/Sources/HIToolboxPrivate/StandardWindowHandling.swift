// What the standard window handler is made of: the event a click in each
// part of a window becomes, which targets have the handler, and which
// windows take clicks while one is application-modal.

import Foundation
import GraphiteCore
import GraphiteEvents

/// The events of a click in a window and of what follows it.
public enum WindowClick {
    /// kEventMouseDown.
    public static let mouseDown = EventType(eventClass: "mous", kind: 1)
    /// kEventMouseUp.
    public static let mouseUp = EventType(eventClass: "mous", kind: 2)
    /// kEventWindowClickDragRgn.
    public static let drag = EventType(eventClass: "wind", kind: 32)
    /// kEventWindowClickResizeRgn.
    public static let resize = EventType(eventClass: "wind", kind: 33)
    /// kEventWindowClickCollapseRgn.
    public static let collapseBox = EventType(eventClass: "wind", kind: 34)
    /// kEventWindowClickCloseRgn.
    public static let closeBox = EventType(eventClass: "wind", kind: 35)
    /// kEventWindowClickZoomRgn.
    public static let zoomBox = EventType(eventClass: "wind", kind: 36)
    /// kEventWindowClickContentRgn.
    public static let content = EventType(eventClass: "wind", kind: 37)
    /// kEventWindowClickToolbarButtonRgn.
    public static let toolbarButton = EventType(eventClass: "wind", kind: 41)
    /// kEventWindowGetDockTileMenu.
    public static let getDockTileMenu = EventType(eventClass: "wind", kind: 90)
    /// kEventWindowHandleContentClick.
    public static let handleContent = EventType(eventClass: "wind", kind: 85)
    /// kEventWindowCollapse.
    public static let collapse = EventType(eventClass: "wind", kind: 66)
    /// kEventWindowCollapsed.
    public static let collapsed = EventType(eventClass: "wind", kind: 67)
    /// kEventWindowExpand.
    public static let expand = EventType(eventClass: "wind", kind: 69)
    /// kEventWindowExpanded.
    public static let expanded = EventType(eventClass: "wind", kind: 70)
    /// kEventWindowClose.
    public static let close = EventType(eventClass: "wind", kind: 72)
    /// kEventWindowZoom.
    public static let zoom = EventType(eventClass: "wind", kind: 75)
    /// kEventWindowZoomed.
    public static let zoomed = EventType(eventClass: "wind", kind: 76)
    /// kEventWindowToolbarSwitchMode.
    public static let toolbarSwitch = EventType(eventClass: "wind", kind: 150)
    /// kEventControlClick.
    public static let controlClick = EventType(eventClass: "cntl", kind: 13)
    /// kEventControlHit.
    public static let controlHit = EventType(eventClass: "cntl", kind: 1)

    /// The event the standard handler sends for a mouse down in a part of
    /// a window, by FindWindow's part code: the content (3), the drag
    /// region (4), the grow box (5), the close box (6), the zoom box (7
    /// and 8), the collapse box (11) and the toolbar button (13). Nil for any
    /// other part.
    public static func event(forPart part: Int) -> EventType? {
        switch part {
        case 3: return content
        case 4: return drag
        case 5: return resize
        case 6: return closeBox
        case 7, 8: return zoomBox
        case 11: return collapseBox
        case 13: return toolbarButton
        default: return nil
        }
    }

    /// An event of a click's kind for a window: the mouse event's
    /// parameters, and the window as the direct object.
    public static func event(_ type: EventType, from mouse: CarbonEvent, window: [UInt8]) -> CarbonEvent {
        var event = CarbonEvent(type: type, time: mouse.time)
        for (name, parameter) in mouse.parameters { event.setParameter(name, type: parameter.type, bytes: parameter.bytes) }
        event.setParameter("----", type: "wind", bytes: window)
        return event
    }
}

/// The targets InstallStandardEventHandler was called for.
public final class StandardHandlers: @unchecked Sendable {
    /// The program's own.
    public static let shared = StandardHandlers()

    private let lock = NSLock()
    private var owners: Set<UInt> = []

    public init() {}

    /// Notes the handler for a window. False when it has it already.
    @discardableResult
    public func install(for window: UInt) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return owners.insert(window).inserted
    }

    /// Takes the handler from a window. False when it had none.
    @discardableResult
    public func remove(from window: UInt) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return owners.remove(window) != nil
    }

    /// Whether the handler was installed for a window.
    public func isInstalled(for window: UInt) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return owners.contains(window)
    }
}

public extension ApplicationRun {

    /// Whether a window takes clicks: with a window application-modal,
    /// only that window and those in front of it do. The order is the
    /// windows' from the front; a modal window that isn't among them
    /// holds nothing back.
    func takesClicks(_ window: UInt, order: [UInt]) -> Bool {
        guard let modal = modalWindows.last(where: { order.contains($0) }),
              let limit = order.firstIndex(of: modal) else { return true }
        guard let index = order.firstIndex(of: window) else { return false }
        return index <= limit
    }
}
