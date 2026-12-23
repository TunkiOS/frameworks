import GraphiteCore
import GraphiteWindows

// How windows stand to each other: modality, sheets over their parents,
// drawers beside them, the user focus, floating windows hidden as a set,
// and the ideal zoom. GraphiteWindows places them; this keeps who belongs
// to whom, by the WindowRef's address.

/// WindowModality: none, system modal, application modal, or window
/// modal (to one other window).
public enum WindowModalityKind: UInt32, Sendable {
    case none = 0
    case system = 1
    case application = 2
    case window = 3
}

/// A drawer's state, as GetDrawerState gives it.
public enum DrawerState: UInt32, Sendable {
    case opening = 1
    case open = 2
    case closing = 3
    case closed = 4
}

/// What a window keeps about the windows it belongs to.
public struct WindowRelations {
    /// SetWindowModality's kind, and the window it makes unavailable.
    public var modality = WindowModalityKind.none
    public var modalTarget: UInt = 0
    /// The window a sheet is shown over, while it is.
    public var sheetParent: UInt = 0
    /// A drawer's parent, edges, offsets and state.
    public var drawerParent: UInt = 0
    public var drawerPreferredEdge = WindowEdges()
    public var drawerCurrentEdge = WindowEdges()
    public var drawerLeading = 0.0
    public var drawerTrailing = 0.0
    public var drawerState = DrawerState.closed
    /// SetWindowIdealUserState's bounds, which ZoomWindowIdeal returns to.
    public var idealUserState: Rect?
    /// SetWindowActivationScope's scope, over the class's.
    public var activationScope: UInt32?
    /// SetWindowContentColor's color, red, green and blue.
    public var contentColor: (red: UInt16, green: UInt16, blue: UInt16) = (0xFFFF, 0xFFFF, 0xFFFF)
    /// Hidden by HideFloatingWindows, to be shown again with the rest.
    public var hiddenWithFloaters = false

    public init() {}
}

/// windowWrongStateErr: the window isn't in a state the call can act on.
public let windowWrongState: Int32 = -5615

extension WindowModel {
    /// The activation scope, the one set or the class's: none (0),
    /// independent (1) or all (2).
    public var activationScope: UInt32 {
        if let scope = relations.activationScope { return scope }
        switch window.windowClass.activationScope {
        case .none: return 0
        case .independent: return 1
        case .all: return 2
        }
    }

    /// GetWindowStructureWidths: how far the structure reaches beyond the
    /// content on each side.
    public var structureWidths: Rect {
        let structure = window.structureBounds, content = window.uncollapsedContentBounds
        return Rect(top: content.top &- structure.top, left: content.left &- structure.left,
                    bottom: structure.bottom &- content.bottom, right: structure.right &- content.right)
    }

    /// ZoomWindowIdeal: out (inZoomOut, 8) to the content at an ideal
    /// size, keeping where the window was as its ideal user state unless
    /// it is already there; in (inZoomIn, 7) to the ideal user state, or
    /// the user state when none was kept. paramErr for any other part.
    public func zoomIdeal(part: Int16, idealSize: Point) throws(ToolboxStatus) {
        switch part {
        case 8:
            let standard = window.idealStandardState(contentSize: idealSize)
            let content = window.uncollapsedContentBounds
            if content != standard { relations.idealUserState = content }
            window.setStandardState(standard)
            try? window.setBounds(standard, region: .content)
        case 7:
            let target = relations.idealUserState ?? window.userState
            guard !target.isEmpty else { return }
            try? window.setBounds(target, region: .content)
        default:
            throw ToolboxStatus(WindowStatus.parameter)
        }
    }
}

extension WindowList {

    // MARK: Modality and sheets

    /// HIWindowIsDocumentModalTarget: the shown sheet over a window, or the
    /// shown window modal to it.
    public func documentModalOwner(of target: WindowModel) -> WindowModel? {
        ordered.first {
            $0.window.isVisible && ($0.relations.sheetParent == target.address
                || $0.relations.modality == .window && $0.relations.modalTarget == target.address)
        }
    }

    /// ShowSheetWindow: the sheet placed over its parent and shown, in front.
    /// windowWrongStateErr when it is shown over a window already; paramErr
    /// for a window over itself.
    public func showSheet(_ sheet: WindowModel, over parent: WindowModel) throws(ToolboxStatus) {
        guard sheet !== parent else { throw ToolboxStatus(WindowStatus.parameter) }
        guard sheet.relations.sheetParent == 0 else { throw ToolboxStatus(windowWrongState) }
        try? sheet.window.setBounds(sheet.window.sheetBounds(over: parent.window), region: .structure)
        sheet.relations.sheetParent = parent.address
        sheet.relations.modality = .window
        sheet.relations.modalTarget = parent.address
        sheet.window.show()
        sheet.window.bringToFront()
    }

    /// DetachSheetWindow: the sheet stays shown but belongs to no window.
    public func detachSheet(_ sheet: WindowModel) throws(ToolboxStatus) {
        guard sheet.relations.sheetParent != 0 else { throw ToolboxStatus(windowWrongState) }
        sheet.relations.sheetParent = 0
        sheet.relations.modality = .none
        sheet.relations.modalTarget = 0
    }

    /// HideSheetWindow.
    public func hideSheet(_ sheet: WindowModel) {
        try? detachSheet(sheet)
        sheet.window.hide()
    }

    // MARK: Drawers

    /// The desktop windows may be placed in.
    public var availableBounds: Rect { manager.mainDesktopBounds }

    /// OpenDrawer: beside its parent, on the edge asked for, else its
    /// preferred one, else where it fits. windowWrongStateErr without a
    /// parent; paramErr when the offsets leave it no room. Opening at once,
    /// it is open, never opening.
    public func openDrawer(_ drawer: WindowModel, edge: WindowEdges) throws(ToolboxStatus) {
        guard let parent = model(at: drawer.relations.drawerParent) else { throw ToolboxStatus(windowWrongState) }
        guard drawer.relations.drawerState != .open else { return }
        let chosen = edge.isEmpty ? drawer.relations.drawerPreferredEdge : edge
        guard let placed = drawer.window.drawerBounds(beside: parent.window, edge: chosen,
                                                      leading: Int16(clamping: Int(drawer.relations.drawerLeading.rounded())),
                                                      trailing: Int16(clamping: Int(drawer.relations.drawerTrailing.rounded())),
                                                      screen: availableBounds)
        else { throw ToolboxStatus(WindowStatus.parameter) }
        try? drawer.window.setBounds(placed.structure, region: .structure)
        drawer.relations.drawerCurrentEdge = placed.edge
        drawer.relations.drawerState = .open
        drawer.window.show()
    }

    /// CloseDrawer: hidden, its edge forgotten.
    public func closeDrawer(_ drawer: WindowModel) {
        guard drawer.relations.drawerState == .open else { return }
        drawer.window.hide()
        drawer.relations.drawerState = .closed
        drawer.relations.drawerCurrentEdge = []
    }

    /// The drawers whose parent a window is, front to back.
    public func drawers(of parent: WindowModel) -> [WindowModel] {
        ordered.filter { $0.relations.drawerParent == parent.address }
    }

    // MARK: Focus and floating windows

    /// GetUserFocusWindow: the window SetUserFocusWindow chose, if it is
    /// still there, else the active document, else the front one.
    public var userFocusWindow: WindowModel? {
        model(at: userFocus) ?? activeNonFloatingWindow ?? frontNonFloatingWindow
    }

    /// HideFloatingWindows: every shown floating window hidden, to come back
    /// with ShowFloatingWindows.
    public func hideFloatingWindows() {
        guard !floatingWindowsHidden else { return }
        floatingWindowsHidden = true
        for model in ordered where model.window.windowClass.isFloating && model.window.isVisible {
            model.relations.hiddenWithFloaters = true
            model.window.hide()
        }
    }

    public func showFloatingWindows() {
        guard floatingWindowsHidden else { return }
        floatingWindowsHidden = false
        for model in ordered where model.relations.hiddenWithFloaters {
            model.relations.hiddenWithFloaters = false
            model.window.show()
        }
    }

    // MARK: Finding

    /// FindWindowOfClass: the frontmost shown window of a class (any for
    /// kAllWindowClasses) with a part at a global point, and the part.
    public func findWindow(ofClass windowClass: UInt32, at point: Point) -> (model: WindowModel, part: WindowPart)? {
        for model in windows(ofClass: windowClass, visibleOnly: true) {
            if let part = model.window.hitTest(point), part != .desk { return (model, part) }
        }
        return nil
    }

    /// HIWindowFindAtLocation: the frontmost shown window from a start (the
    /// front when nil) with a part at a global point.
    public func findWindow(at point: Point, from start: WindowModel?) -> (model: WindowModel, part: WindowPart)? {
        var list = ordered.filter { $0.window.isVisible }
        if let start, let index = list.firstIndex(where: { $0 === start }) { list = Array(list[index...]) }
        for model in list {
            if let part = model.window.hitTest(point), part != .desk { return (model, part) }
        }
        return nil
    }
}
