// A window's proxy: the file its title bar stands for, given as an
// alias, an FSSpec, an FSRef, or only a creator and type, with the icon
// drawn for it. Nothing here reads the file; the window keeps what the
// program gave it and answers with it.

import Graphite2D
import GraphiteCore
import GraphiteWindows

/// errWindowDoesNotHaveProxy and errUserWantsToDragWindow.
public extension WindowStatus {
    static let noProxy: Int32 = -5602
    static let userWantsToDragWindow: Int32 = -5607
}

public extension WindowModel {
    /// Whether a press at a global point asks for the menu of the path to
    /// the window's file: one with the Command key in the title bar.
    func isPathSelect(at point: Point, modifiers: UInt32) -> Bool {
        proxy.exists && modifiers & 0x0100 != 0 && window.region(.titleBar).contains(point)
    }

    /// The outline a drag of the proxy starts with, in global coordinates:
    /// the definition's proxy icon, or, of a definition that has none, a
    /// small icon's square in the middle of the title bar.
    var proxyOutline: Region {
        let icon = window.region(.titleProxyIcon)
        guard icon.isEmpty else { return icon }
        let title = window.region(.titleBar).bounds
        guard !title.isEmpty else { return Region() }
        let top = Int16((Int(title.top) + Int(title.bottom)) / 2 - 8), left = Int16((Int(title.left) + Int(title.right)) / 2 - 8)
        return Region(rect: Rect(top: top, left: left, bottom: top + 16, right: left + 16))
    }
}

public struct WindowProxy {
    /// SetWindowProxyAlias's AliasHandle, which the window doesn't own.
    public var alias: UInt = 0
    /// SetWindowProxyFSSpec's record and HIWindowSetProxyFSRef's, as bytes.
    public var fileSpec: [UInt8]?
    public var fileReference: [UInt8]?
    /// SetWindowProxyCreatorAndType's file kind, for a window whose file
    /// isn't saved yet.
    public var creatorAndType: (creator: UInt32, type: UInt32, volume: Int16)?
    /// SetWindowProxyIcon's IconRef.
    public var icon: UInt = 0

    public init() {}

    /// Whether the window has a proxy at all.
    public var exists: Bool {
        alias != 0 || fileSpec != nil || fileReference != nil || creatorAndType != nil || icon != 0
    }

    /// The alias, or noProxy when there is none.
    public func requireAlias() throws(ToolboxStatus) -> UInt {
        guard alias != 0 else { throw ToolboxStatus(WindowStatus.noProxy) }
        return alias
    }

    public func requireIcon() throws(ToolboxStatus) -> UInt {
        guard icon != 0 else { throw ToolboxStatus(WindowStatus.noProxy) }
        return icon
    }

    /// A file given one way replaces a file given another: the proxy
    /// stands for one file.
    public mutating func setFile(spec: [UInt8]? = nil, reference: [UInt8]? = nil, alias: UInt = 0) {
        self.fileSpec = spec
        self.fileReference = reference
        self.alias = alias
        creatorAndType = nil
    }

    /// Whether the proxy stands for a file on disk, rather than only
    /// having an icon or the kind of a file not saved yet.
    public var hasFile: Bool { alias != 0 || fileSpec != nil || fileReference != nil }

    /// Why the proxy can't be dragged, or 0: a modified window's file is
    /// out of date, so only a proxy with no file can be dragged then.
    public func dragStatus(isModified: Bool) -> Int32 {
        guard exists else { return WindowStatus.noProxy }
        return isModified && hasFile ? windowWrongState : 0
    }
}
