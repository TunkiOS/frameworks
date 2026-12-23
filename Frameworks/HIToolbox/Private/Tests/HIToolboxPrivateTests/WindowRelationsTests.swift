import GraphiteCore
import GraphiteWindows
import Testing
@testable import HIToolboxPrivate

// Sheets, drawers, modality, focus, floating windows and the ideal zoom,
// from the Window Manager Reference's account of them.

@Suite struct WindowRelationsTests {

    private let windows = WindowList()
    private var nextAddress: UInt = 0x1000

    private mutating func make(_ windowClass: WindowClass, _ bounds: Rect,
                               _ attributes: WindowAttributes = .standardDocument) throws -> WindowModel {
        nextAddress += 0x10
        let model = WindowModel(address: nextAddress, window: try windows.manager.newWindow(
            windowClass: windowClass, attributes: windowClass == .document ? attributes : [], bounds: bounds))
        windows.add(model)
        return model
    }

    @Test mutating func aSheetShowsOverItsParentOnce() throws {
        let parent = try make(.document, Rect(top: 100, left: 100, bottom: 300, right: 500))
        let sheet = try make(.sheet, Rect(top: 0, left: 0, bottom: 80, right: 200))
        parent.window.show()
        try windows.showSheet(sheet, over: parent)
        #expect(sheet.window.isVisible && sheet.relations.sheetParent == parent.address)
        #expect(sheet.window.structureBounds.top == parent.window.contentBounds.top)
        #expect(windows.documentModalOwner(of: parent) === sheet)
        #expect(throws: ToolboxStatus(windowWrongState)) { try windows.showSheet(sheet, over: parent) }
        #expect(throws: ToolboxStatus(WindowStatus.parameter)) { try windows.showSheet(parent, over: parent) }
        windows.hideSheet(sheet)
        #expect(!sheet.window.isVisible && sheet.relations.sheetParent == 0)
        #expect(windows.documentModalOwner(of: parent) == nil)
        #expect(throws: ToolboxStatus(windowWrongState)) { try windows.detachSheet(sheet) }
    }

    @Test mutating func aWindowModalWindowTargetsAnother() throws {
        let target = try make(.document, Rect(top: 100, left: 100, bottom: 300, right: 500))
        let modal = try make(.movableModal, Rect(top: 50, left: 50, bottom: 150, right: 250))
        modal.relations.modality = .window
        modal.relations.modalTarget = target.address
        #expect(windows.documentModalOwner(of: target) == nil)
        modal.window.show()
        #expect(windows.documentModalOwner(of: target) === modal)
    }

    @Test mutating func drawersOpenBesideTheirParent() throws {
        let parent = try make(.document, Rect(top: 100, left: 300, bottom: 300, right: 500))
        let drawer = try make(.drawer, Rect(top: 0, left: 0, bottom: 50, right: 120))
        #expect(throws: ToolboxStatus(windowWrongState)) { try windows.openDrawer(drawer, edge: []) }
        drawer.relations.drawerParent = parent.address
        try windows.openDrawer(drawer, edge: [])
        #expect(drawer.relations.drawerState == .open && drawer.relations.drawerCurrentEdge == .left)
        #expect(drawer.window.isVisible && drawer.window.structureBounds.right == parent.window.structureBounds.left)
        #expect(windows.drawers(of: parent).map(\.address) == [drawer.address])
        windows.closeDrawer(drawer)
        #expect(drawer.relations.drawerState == .closed && drawer.relations.drawerCurrentEdge.isEmpty && !drawer.window.isVisible)
        drawer.relations.drawerPreferredEdge = .bottom
        try windows.openDrawer(drawer, edge: [])
        #expect(drawer.relations.drawerCurrentEdge == .bottom)
        windows.closeDrawer(drawer)
        drawer.relations.drawerLeading = 150
        drawer.relations.drawerTrailing = 150
        #expect(throws: ToolboxStatus(WindowStatus.parameter)) { try windows.openDrawer(drawer, edge: .left) }
    }

    @Test mutating func theFocusFollowsTheActiveWindowUnlessSet() throws {
        let first = try make(.document, Rect(top: 100, left: 100, bottom: 200, right: 200))
        let second = try make(.document, Rect(top: 120, left: 120, bottom: 220, right: 220))
        first.window.show()
        second.window.show()
        second.window.select()
        #expect(windows.userFocusWindow === second)
        windows.userFocus = first.address
        #expect(windows.userFocusWindow === first)
        windows.userFocus = 0
        #expect(windows.userFocusWindow === second)
    }

    @Test mutating func floatingWindowsHideAndShowTogether() throws {
        let palette = try make(.floating, Rect(top: 40, left: 40, bottom: 100, right: 100))
        let hidden = try make(.floating, Rect(top: 40, left: 140, bottom: 100, right: 200))
        let document = try make(.document, Rect(top: 100, left: 100, bottom: 200, right: 200))
        palette.window.show()
        document.window.show()
        windows.hideFloatingWindows()
        #expect(windows.floatingWindowsHidden && !palette.window.isVisible && document.window.isVisible)
        windows.showFloatingWindows()
        #expect(!windows.floatingWindowsHidden && palette.window.isVisible && !hidden.window.isVisible)
    }

    @Test mutating func findingAWindowOfAClass() throws {
        let document = try make(.document, Rect(top: 100, left: 100, bottom: 200, right: 200))
        let palette = try make(.floating, Rect(top: 120, left: 120, bottom: 180, right: 180))
        document.window.show()
        palette.window.show()
        let inside = Point(v: 150, h: 150)
        #expect(windows.findWindow(ofClass: WindowClass.document.rawValue, at: inside)?.model === document)
        #expect(windows.findWindow(ofClass: 0xFFFF_FFFF, at: inside)?.model === palette)
        #expect(windows.findWindow(ofClass: WindowClass.document.rawValue, at: Point(v: 400, h: 400)) == nil)
        #expect(windows.findWindow(at: inside, from: document)?.model === document)
    }

    @Test mutating func theIdealZoomKeepsTheUserState() throws {
        let window = try make(.document, Rect(top: 100, left: 100, bottom: 200, right: 200))
        try window.zoomIdeal(part: 8, idealSize: Point(v: 150, h: 300))
        #expect(window.window.contentBounds.width == 300 && window.window.contentBounds.height == 150)
        #expect(window.relations.idealUserState == Rect(top: 100, left: 100, bottom: 200, right: 200))
        try window.zoomIdeal(part: 7, idealSize: .zero)
        #expect(window.window.contentBounds == Rect(top: 100, left: 100, bottom: 200, right: 200))
        #expect(throws: ToolboxStatus(WindowStatus.parameter)) { try window.zoomIdeal(part: 3, idealSize: .zero) }
    }

    @Test mutating func structureWidthsAndScope() throws {
        let window = try make(.document, Rect(top: 100, left: 100, bottom: 200, right: 200))
        let widths = window.structureWidths
        #expect(widths.top > 0)
        #expect(window.window.structureBounds.top == 100 - widths.top)
        #expect(window.activationScope == 2)
        window.relations.activationScope = 1
        #expect(window.activationScope == 1)
    }
}
