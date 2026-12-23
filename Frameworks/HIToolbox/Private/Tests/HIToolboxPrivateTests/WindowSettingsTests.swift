import GraphiteCore
import GraphiteWindows
import Testing
@testable import HIToolboxPrivate

// Window numbers, class changes, changed features and the settings the
// window server keeps, from the Mac OS X 10.5 headers' account of them.

@Suite struct WindowSettingsTests {

    private let windows = WindowList()
    private var nextAddress: UInt = 0x1000

    private mutating func make(_ windowClass: WindowClass, _ attributes: WindowAttributes = []) throws -> WindowModel {
        nextAddress += 0x10
        let model = WindowModel(address: nextAddress, window: try windows.manager.newWindow(
            windowClass: windowClass, attributes: attributes, bounds: Rect(top: 100, left: 100, bottom: 200, right: 300)))
        windows.add(model)
        return model
    }

    @Test mutating func eachWindowHasItsOwnNumber() throws {
        let first = try make(.document)
        let second = try make(.floating)
        let number = windows.number(of: first)
        #expect(number != 0)
        #expect(windows.number(of: first) == number)
        #expect(windows.number(of: second) != number)
        #expect(windows.window(numbered: number) === first)
        #expect(windows.window(numbered: 0) == nil)
        #expect(windows.window(numbered: number &+ 100) == nil)
    }

    @Test mutating func setWindowClassKeepsTheAttributes() throws {
        let window = try make(.document, .standardDocument)
        try window.setClass(WindowClass.plain.rawValue)
        #expect(window.window.windowClass == .plain)
        #expect(window.window.attributes.contains(.closeBox))
        #expect(throws: ToolboxStatus(WindowStatus.unrecognizedClass)) { try window.setClass(99) }
    }

    @Test mutating func changeClassDropsWhatTheNewClassCannotHave() throws {
        let window = try make(.document, [.closeBox, .collapseBox, .toolbarButton, .resizable])
        try window.changeClass(WindowClass.movableModal.rawValue)
        #expect(window.window.windowClass == .movableModal)
        #expect(window.window.attributes == [.closeBox, .resizable])
        #expect(throws: ToolboxStatus(WindowStatus.parameter)) { try window.changeClass(WindowClass.plain.rawValue) }
        let plain = try make(.plain)
        #expect(throws: ToolboxStatus(WindowStatus.parameter)) { try plain.changeClass(WindowClass.document.rawValue) }
    }

    @Test func featuresAddedAndTakenAway() {
        var settings = WindowSettings()
        settings.changeFeatures(add: 0b1000, remove: 0b0001)
        #expect(settings.features(over: 0b0011) == 0b1010)
        settings.changeFeatures(add: 0b0001, remove: 0b1000)
        #expect(settings.features(over: 0b0011) == 0b0011)
        settings.changeAvailability(add: 0b11, remove: 0)
        settings.changeAvailability(add: 0, remove: 0b01)
        #expect(settings.availability == 0b10)
    }

    @Test func defaultsAndBorders() {
        let settings = WindowSettings()
        #expect(settings.sharing == .readOnly)
        #expect(settings.backingLocation == .default)
        #expect(settings.contentBorder == ContentBorder())
        #expect(ContentBorder(top: 22, bottom: 32).isValid)
        #expect(!ContentBorder(top: -1).isValid)
        #expect(!ContentBorder(bottom: .infinity).isValid)
    }
}
