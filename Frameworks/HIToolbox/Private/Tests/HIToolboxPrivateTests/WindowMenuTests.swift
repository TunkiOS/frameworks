import GraphiteCore
import GraphiteMenus
import GraphiteWindows
import Testing
@testable import HIToolboxPrivate

// The standard Window menu, from the CreateStandardWindowMenu reference and
// the Human Interface Guidelines' account of the menu.

@Suite struct WindowMenuTests {

    private func texts(_ menu: MenuModel) -> [String] {
        (0 ..< menu.count).map { menu[$0 + 1] }.filter { !$0.attributes.contains(.hidden) }.map { MacRoman.decode($0.text.bytes) }
    }

    @Test func windowsAreListedBetweenTheirMarkers() {
        let menu = MenuModel(address: 16, menuID: 1)
        menu.fillAsWindowMenu(includesRotate: false)
        #expect(texts(menu) == ["Minimize", "Zoom", "-", "Bring All to Front"])
        // The program's own item after the list.
        menu.insert(classic: Array("Mine".utf8), after: menu.count)
        menu.update(windows: [WindowMenuEntry(window: 0x100, title: "One", isActive: true),
                              WindowMenuEntry(window: 0x200, title: "Two", isCollapsed: true)], canMinimize: true, canZoom: false)
        #expect(texts(menu) == ["Minimize", "Zoom", "-", "Bring All to Front", "-", "One", "Two", "Mine"])
        #expect(menu.listedWindow(of: 6) == 0x100 && menu.listedWindow(of: 7) == 0x200 && menu.listedWindow(of: 1) == nil)
        #expect(menu[6].mark == .checkmark && menu[7].mark == .diamond)
        #expect(menu.isEnabled(item: 1) && !menu.isEnabled(item: 2))
        menu.update(windows: [], canMinimize: false, canZoom: false)
        #expect(texts(menu) == ["Minimize", "Zoom", "-", "Bring All to Front", "Mine"])
    }

    @Test func rotatingIsAskedFor() {
        let menu = MenuModel(address: 16, menuID: 1)
        menu.fillAsWindowMenu(includesRotate: true)
        #expect(menu[3].commandID.rawValue == WindowCommand.rotateForward.rawValue)
    }

    @Test func everyWindowHasItsTurn() throws {
        let windows = WindowList()
        let models = try (1 ... 3).map { number in
            WindowModel(address: UInt(number) * 16, window: try windows.manager.newWindow(
                windowClass: .document, attributes: number == 3 ? .standardDocument : [.standardDocument, .inWindowMenu],
                bounds: Rect(top: 100, left: 100, bottom: 200, right: 300), title: ["B", "A", "C"][number - 1]))
        }
        for model in models { windows.add(model) }
        #expect(windows.rotate(forward: true) == nil && windows.menuEntries { _ in nil }.isEmpty)
        for model in models { model.window.show(); model.window.select() }
        #expect(windows.menuEntries { _ in nil }.map(\.window) == [32, 16])
        #expect(windows.menuEntries { $0.address == 16 ? "0" : nil }.map(\.window) == [16, 32])
        let turns = (1 ... 3).compactMap { _ in windows.rotate(forward: true)?.address }
        #expect(turns == [32, 16, 48])
        #expect(windows.rotate(forward: false)?.address == 16)
        #expect(windows.activeNonFloatingWindow === models[0])
    }
}
