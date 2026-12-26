// What a window's content is erased with and scrolled by, and the window
// definitions a program registers: the rules the C interface follows.

import GraphiteCore
import Graphite2D
import GraphiteWindows

/// What erases a window's content where it is newly exposed.
public struct WindowContent: Sendable {

    /// SetWindowContentPattern's pattern, the C interface's own copy; 0
    /// until one was set. It is kept once made, since a port may hold it.
    public var pattern: UInt = 0
    /// Whether the pattern is used over the content color.
    public var usesPattern = false
    /// InstallWindowContentPaintProc's function and what it is given.
    public var paintProcedure: UInt = 0
    public var paintReference: UInt = 0

    public init() {}

    /// The part the Window Manager erases itself after a paint procedure:
    /// what the procedure left to it, or everything if it failed.
    public static func systemRegion(asked: Region, status: Int32, left: Region) -> Region {
        status == 0 ? left : asked
    }

    /// Whether the area ScrollWindowRect or ScrollWindowRegion exposes is
    /// added to what the window must draw: with kScrollWindowInvalidate, or
    /// whatever the options when the caller doesn't take the area itself.
    public static func scrollingInvalidates(options: UInt32, givesRegion: Bool) -> Bool {
        options & 1 != 0 || !givesRegion
    }
}

extension WindowModel {

    /// Adds a part of the content, in local coordinates, to what the window
    /// must draw, which is kept in global ones.
    public func invalidateContent(_ area: Rect) {
        let origin = window.uncollapsedContentBounds, port = portBounds
        let part = Rect(top: max(area.top, port.top), left: max(area.left, port.left),
                        bottom: min(area.bottom, port.bottom), right: min(area.right, port.right))
        guard !part.isEmpty else { return }
        window.invalidate(part.offsetBy(dh: origin.left, dv: origin.top))
    }
}

/// RegisterWindowDefinition's functions, by the resource ID in a procID.
public struct WindowDefinitionRegistry: Sendable {

    private var procedures: [Int16: UInt] = [:]

    public init() {}

    /// Registers a function's address for a resource ID; 0 forgets it.
    public mutating func register(_ id: Int16, procedure: UInt) {
        procedures[id] = procedure == 0 ? nil : procedure
    }

    /// The function for a procID, whose high 12 bits are the resource ID
    /// and low 4 the variation code. The standard procIDs aren't looked up.
    public func definition(procID: Int16) -> (procedure: UInt, variation: Int16)? {
        guard ClassicWindowDefinition(procID: procID) == nil, let procedure = procedures[procID >> 4] else { return nil }
        return (procedure, procID & 15)
    }
}
