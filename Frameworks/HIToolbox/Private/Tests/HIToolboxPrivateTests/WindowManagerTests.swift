import GraphiteCore
import GraphiteWindows
import Testing
@testable import HIToolboxPrivate

// The Window Manager's model, from Carbon's documented behaviour (Window
// Manager Reference): each test makes its own list, as a program has one.

private func document(_ list: WindowList, address: UInt, top: Int16 = 50, left: Int16 = 50,
                      attributes: WindowAttributes = .standardDocument) throws -> WindowModel {
    let window = try list.manager.newWindow(windowClass: .document, attributes: attributes,
                                            bounds: Rect(top: top, left: left, bottom: top + 100, right: left + 200))
    let model = WindowModel(address: address, window: window)
    list.add(model)
    return model
}

@Suite struct WindowManagerTests {

    @Test func newWindowsGoInFrontAndAreFoundByAddress() throws {
        let list = WindowList()
        let first = try document(list, address: 0x1000)
        let second = try document(list, address: 0x2000)
        #expect(list.ordered.map(\.address) == [0x2000, 0x1000])
        #expect(list.model(at: 0x1000) === first)
        #expect(list.next(after: second) === first)
        #expect(list.previous(before: first) === second)
        #expect(list.next(after: first) == nil)
        #expect(list.previous(before: second) == nil)
    }

    @Test func frontWindowIsTheFrontmostVisibleOne() throws {
        let list = WindowList()
        let back = try document(list, address: 0x1000)
        let front = try document(list, address: 0x2000)
        #expect(list.frontWindow == nil)
        back.window.show()
        #expect(list.frontWindow === back)
        front.window.show()
        #expect(list.frontWindow === front)
        #expect(list.frontNonFloatingWindow === front)
        front.window.hide()
        #expect(list.frontWindow === back)
    }

    @Test func windowsOfAClass() throws {
        let list = WindowList()
        let document = try document(list, address: 0x1000)
        let palette = WindowModel(address: 0x2000, window: try list.manager.newWindow(
            windowClass: .floating, bounds: Rect(top: 40, left: 40, bottom: 80, right: 80)))
        list.add(palette)
        document.window.show()
        #expect(list.windows(ofClass: WindowClass.document.rawValue, visibleOnly: true).map(\.address) == [0x1000])
        #expect(list.windows(ofClass: WindowClass.floating.rawValue, visibleOnly: true).isEmpty)
        #expect(list.windows(ofClass: WindowClass.floating.rawValue, visibleOnly: false).map(\.address) == [0x2000])
        #expect(Set(list.windows(ofClass: 0xFFFF_FFFF, visibleOnly: false).map(\.address)) == [0x1000, 0x2000])
    }

    @Test func forgettingAWindowTakesItOutOfTheList() throws {
        let list = WindowList()
        _ = try document(list, address: 0x1000)
        let kept = try document(list, address: 0x2000)
        #expect(list.forget(0x1000) != nil)
        #expect(list.model(at: 0x1000) == nil)
        #expect(list.ordered.map(\.address) == [kept.address])
        #expect(list.manager.windows.count == 1)
        #expect(list.forget(0x1000) == nil)
    }

    @Test func boundsByRegionCode() throws {
        let list = WindowList()
        let model = try document(list, address: 0x1000)
        // kWindowContentRgn (33) is where it was made.
        #expect(try model.bounds(of: 33) == Rect(top: 50, left: 50, bottom: 150, right: 250))
        // The structure (32) holds it.
        let structure = try model.bounds(of: 32)
        #expect(structure.top < 50 && structure.left <= 50 && structure.bottom >= 150 && structure.right >= 250)
        #expect(throws: ToolboxStatus(WindowStatus.regionCodeInvalid)) { try model.bounds(of: 999) }
        try model.setBounds(Rect(top: 60, left: 70, bottom: 260, right: 370), of: 33)
        #expect(try model.bounds(of: 33) == Rect(top: 60, left: 70, bottom: 260, right: 370))
        #expect(model.portBounds == Rect(top: 0, left: 0, bottom: 200, right: 300))
    }

    @Test func sizingWithoutAnUpdateLeavesNothingToDraw() throws {
        let list = WindowList()
        let model = try document(list, address: 0x1000)
        model.window.show()
        model.window.validate(model.window.contentBounds)
        model.size(width: 300, height: 150, update: false)
        #expect(!model.window.needsUpdate)
        #expect(model.portBounds == Rect(top: 0, left: 0, bottom: 150, right: 300))
        model.size(width: 320, height: 160, update: true)
        #expect(model.window.needsUpdate)
    }

    @Test func zoomingByPartCode() throws {
        let list = WindowList()
        let model = try document(list, address: 0x1000)
        let user = try model.bounds(of: 33)
        // inZoomIn on a window in the user state leaves it there.
        model.zoom(part: 7, front: false)
        #expect(try model.bounds(of: 33) == user)
        model.zoom(part: 8, front: false)
        #expect(model.window.isInStandardState)
        model.zoom(part: 8, front: false)
        #expect(model.window.isInStandardState)
        model.zoom(part: 7, front: false)
        #expect(try model.bounds(of: 33) == user)
    }

    @Test func collapsing() throws {
        let list = WindowList()
        let model = try document(list, address: 0x1000)
        #expect(model.isCollapsable)
        #expect(!model.isCollapsed)
        model.window.collapse()
        #expect(model.isCollapsed)
        // The port keeps the content's size.
        #expect(model.portBounds == Rect(top: 0, left: 0, bottom: 100, right: 200))
        model.window.expand()
        #expect(!model.isCollapsed)
        let plain = try document(list, address: 0x2000, attributes: [])
        #expect(!plain.isCollapsable)
    }

    @Test func classicVariants() throws {
        let list = WindowList()
        let window = try list.manager.newWindow(bounds: Rect(top: 50, left: 50, bottom: 100, right: 100),
                                                definition: ClassicWindowDefinition(procID: 16))
        // rDocProc with a corner radius in its low bits.
        #expect(WindowModel(address: 1, window: window, procID: 16).variant == 0)
        #expect(WindowModel(address: 2, window: window, procID: 5).variant == 5)
        #expect(WindowModel(address: 3, window: window).variant == 0)
    }

    @Test func highlighting() throws {
        let list = WindowList()
        let model = try document(list, address: 0x1000)
        #expect(!model.isHighlighted)
        model.isHilited = true
        #expect(model.isHighlighted)
        model.isHilited = false
        model.window.show()
        model.window.select()
        #expect(model.isHighlighted)
    }

    @Test func properties() throws {
        var properties = WindowProperties()
        #expect(throws: ToolboxStatus(WindowStatus.propertyNotFound)) { try properties.value(creator: 0x6162_6364, tag: 1) }
        #expect(throws: ToolboxStatus(WindowStatus.propertyInvalid)) { try properties.set([1], creator: 0, tag: 1) }
        try properties.set([1, 2, 3], creator: 0x6162_6364, tag: 1)
        #expect(try properties.value(creator: 0x6162_6364, tag: 1) == [1, 2, 3])
        try properties.changeAttributes(creator: 0x6162_6364, tag: 1, set: 1, clear: 0)
        try properties.set([4], creator: 0x6162_6364, tag: 1)
        #expect(try properties.value(creator: 0x6162_6364, tag: 1) == [4])
        #expect(try properties.attributes(creator: 0x6162_6364, tag: 1) == 1)
        try properties.changeAttributes(creator: 0x6162_6364, tag: 1, set: 2, clear: 1)
        #expect(try properties.attributes(creator: 0x6162_6364, tag: 1) == 2)
        try properties.remove(creator: 0x6162_6364, tag: 1)
        #expect(throws: ToolboxStatus(WindowStatus.propertyNotFound)) { try properties.remove(creator: 0x6162_6364, tag: 1) }
    }

    @Test func portsAreFoundByAddress() throws {
        let list = WindowList()
        let model = try document(list, address: 0x1000)
        #expect(list.model(withPort: 0) == nil)
        model.port = 0x8000
        #expect(list.model(withPort: 0x8000) === model)
    }
}
