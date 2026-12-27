import GraphiteCore
import GraphiteWindows
import Testing
@testable import HIToolboxPrivate

// Window proxies, from the Window Manager Reference's account of them.

@Suite struct WindowProxyTests {

    @Test func aNewWindowHasNoProxy() {
        let proxy = WindowProxy()
        #expect(!proxy.exists)
        #expect(throws: ToolboxStatus(WindowStatus.noProxy)) { try proxy.requireAlias() }
        #expect(throws: ToolboxStatus(WindowStatus.noProxy)) { try proxy.requireIcon() }
        #expect(proxy.track() == WindowStatus.noProxy)
    }

    @Test func oneFileReplacesAnother() throws {
        var proxy = WindowProxy()
        proxy.creatorAndType = (creator: 0x7474_7874, type: 0x5445_5854, volume: -1)
        #expect(proxy.exists)
        proxy.setFile(spec: Array(repeating: 1, count: 70))
        #expect(proxy.creatorAndType == nil && proxy.fileSpec?.count == 70)
        proxy.setFile(alias: 0x2000)
        #expect(proxy.fileSpec == nil)
        #expect(try proxy.requireAlias() == 0x2000)
        #expect(proxy.track() == WindowStatus.userWantsToDragWindow)
    }

    @Test func removingTheProxyForgetsEverything() {
        var proxy = WindowProxy()
        proxy.setFile(reference: Array(repeating: 2, count: 80))
        proxy.icon = 0x3000
        proxy = WindowProxy()
        #expect(!proxy.exists)
    }

    @Test func aCommandPressInTheTitleAsksForThePath() throws {
        let windows = WindowList()
        let model = WindowModel(address: 0x1000, window: try windows.manager.newWindow(
            windowClass: .document, attributes: .standardDocument, bounds: Rect(top: 100, left: 100, bottom: 200, right: 300)))
        let title = Point(v: 92, h: 200)
        #expect(!model.isPathSelect(at: title, modifiers: 0x0100))
        model.proxy.setFile(alias: 0x2000)
        #expect(model.isPathSelect(at: title, modifiers: 0x0100))
        #expect(!model.isPathSelect(at: title, modifiers: 0x0200))
        #expect(!model.isPathSelect(at: Point(v: 150, h: 200), modifiers: 0x0100))
    }
}
