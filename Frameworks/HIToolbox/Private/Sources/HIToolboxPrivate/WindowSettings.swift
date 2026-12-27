// A window's settings that the window server keeps on Mac OS X and that
// nothing draws from here: its number, the features a frame view changed,
// its availability to Exposé and Spaces, who may read its buffer, where
// the buffer lives, the content border, and the picture SetWindowPic gave
// it. Also changing a window's class, with HIWindowChangeClass's limits.

import GraphiteWindows

/// HIWindowSharingType: whether other processes may read or change the
/// window's buffer.
public enum WindowSharing: UInt32, Sendable {
    case none = 0
    case readOnly = 1
    case readWrite = 2
}

/// HIWindowBackingLocation: where the window's buffer is kept.
public enum WindowBackingLocation: UInt32, Sendable {
    case `default` = 0
    case videoMemory = 1
    case mainMemory = 2
}

/// HIContentBorderMetrics: how far the frame's gradient reaches into the
/// content on each edge.
public struct ContentBorder: Equatable, Sendable {
    public var top: Double
    public var left: Double
    public var bottom: Double
    public var right: Double

    public init(top: Double = 0, left: Double = 0, bottom: Double = 0, right: Double = 0) {
        self.top = top
        self.left = left
        self.bottom = bottom
        self.right = right
    }

    /// Whether every edge is a thickness a window can have.
    public var isValid: Bool {
        [top, left, bottom, right].allSatisfy { $0 >= 0 && $0.isFinite }
    }
}

public struct WindowSettings {
    /// The number HIWindowGetCGWindowID answers, given when first asked.
    public var number: UInt32 = 0
    /// The features HIWindowChangeFeatures added and took away, over the
    /// ones the window definition reports.
    public var addedFeatures: UInt64 = 0
    public var removedFeatures: UInt64 = 0
    /// HIWindowChangeAvailability's bits.
    public var availability: UInt32 = 0
    public var sharing = WindowSharing.readOnly
    /// HIWindowSetBackingLocation's preference.
    public var backingLocation = WindowBackingLocation.default
    public var contentBorder = ContentBorder()
    /// SetThemeWindowBackground's brush, nil if none was set.
    public var themeBrush: Int16?
    /// SetWindowDockTileMenu's menu, retained by the C interface.
    public var dockTileMenu: UInt = 0
    /// SetWindowPic's PicHandle, which the window doesn't own.
    public var picture: UInt = 0

    public init() {}

    /// The features a window reports: its definition's, changed.
    public func features(over reported: UInt32) -> UInt32 {
        UInt32(truncatingIfNeeded: (UInt64(reported) | addedFeatures) & ~removedFeatures)
    }

    public mutating func changeFeatures(add: UInt64, remove: UInt64) {
        addedFeatures = (addedFeatures | add) & ~remove
        removedFeatures = (removedFeatures | remove) & ~add
    }

    public mutating func changeAvailability(add: UInt32, remove: UInt32) {
        availability = (availability | add) & ~remove
    }
}

/// errUnrecognizedWindowClass.
public extension WindowStatus {
    static let unrecognizedClass: Int32 = -5605
}

public extension WindowList {
    /// The window's number, given the first time it's asked for; each
    /// window has its own, never 0.
    func number(of model: WindowModel) -> UInt32 {
        if model.settings.number == 0 {
            nextWindowNumber &+= 1
            if nextWindowNumber == 0 { nextWindowNumber = 1 }
            model.settings.number = nextWindowNumber
        }
        return model.settings.number
    }

    /// HIWindowFromCGWindowID: the window that answered with the number.
    func window(numbered number: UInt32) -> WindowModel? {
        guard number != 0 else { return nil }
        return manager.windows.lazy.compactMap { self.model(of: $0) }.first { $0.settings.number == number }
    }
}

public extension WindowModel {
    /// SetWindowClass: another class, the frame and attributes kept.
    func setClass(_ code: UInt32) throws(ToolboxStatus) {
        guard let newClass = WindowClass(rawValue: code) else { throw ToolboxStatus(WindowStatus.unrecognizedClass) }
        window.changeClass(to: newClass)
    }

    /// HIWindowChangeClass: another class among documents, palettes and
    /// movable modals, keeping only the attributes the new class allows.
    func changeClass(_ code: UInt32) throws(ToolboxStatus) {
        let convertible: Set<WindowClass> = [.document, .floating, .utility, .movableModal]
        guard let newClass = WindowClass(rawValue: code) else { throw ToolboxStatus(WindowStatus.unrecognizedClass) }
        guard convertible.contains(window.windowClass), convertible.contains(newClass) else {
            throw ToolboxStatus(WindowStatus.parameter)
        }
        window.changeClass(to: newClass)
        let unavailable = window.attributes.subtracting(newClass.availableAttributes)
        if !unavailable.isEmpty { window.changeAttributes(remove: unavailable) }
    }
}
