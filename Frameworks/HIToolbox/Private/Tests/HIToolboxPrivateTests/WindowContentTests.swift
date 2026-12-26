import GraphiteCore
import Graphite2D
import GraphiteWindows
import Testing
@testable import HIToolboxPrivate

// Window content painting, scrolling and registered definitions, from the
// Window Manager Reference.

@Suite struct WindowContentTests {

    private let asked = Region(rect: Rect(top: 0, left: 0, bottom: 10, right: 10))
    private let left = Region(rect: Rect(top: 5, left: 0, bottom: 10, right: 10))

    @Test func aPaintProcedureLeavesARegionToTheSystem() {
        #expect(WindowContent.systemRegion(asked: asked, status: 0, left: left).bounds == left.bounds)
        #expect(WindowContent.systemRegion(asked: asked, status: 0, left: Region()).isEmpty)
        // What a failed one left is ignored.
        #expect(WindowContent.systemRegion(asked: asked, status: -1, left: left).bounds == asked.bounds)
    }

    @Test func scrollingInvalidatesWhatNobodyTakes() {
        #expect(!WindowContent.scrollingInvalidates(options: 0, givesRegion: true))
        #expect(!WindowContent.scrollingInvalidates(options: 2, givesRegion: true))
        #expect(WindowContent.scrollingInvalidates(options: 1, givesRegion: true))
        #expect(WindowContent.scrollingInvalidates(options: 0, givesRegion: false))
    }

    @Test func contentIsInvalidatedWhereTheWindowIs() throws {
        let windows = WindowList()
        let model = WindowModel(address: 0x10, window: try windows.manager.newWindow(
            windowClass: .document, bounds: Rect(top: 100, left: 200, bottom: 200, right: 400)))
        windows.add(model)
        model.window.validate(model.window.structureBounds)
        #expect(!model.window.needsUpdate)
        // What is past the content is left out.
        model.invalidateContent(Rect(top: 90, left: 10, bottom: 120, right: 30))
        #expect(model.window.updateRegion.bounds == Rect(top: 190, left: 210, bottom: 200, right: 230))
        model.invalidateContent(Rect(top: 300, left: 0, bottom: 310, right: 10))
        #expect(model.window.updateRegion.bounds == Rect(top: 190, left: 210, bottom: 200, right: 230))
    }

    @Test func registeredDefinitions() throws {
        var registry = WindowDefinitionRegistry()
        registry.register(200, procedure: 0x1000)
        let found = try #require(registry.definition(procID: 200 * 16 + 3))
        #expect(found.procedure == 0x1000 && found.variation == 3)
        #expect(registry.definition(procID: 201 * 16) == nil)
        // A standard procID stays the standard definition's.
        registry.register(0, procedure: 0x2000)
        #expect(registry.definition(procID: 0) == nil)
        registry.register(200, procedure: 0)
        #expect(registry.definition(procID: 200 * 16) == nil)
    }

    @Test func keyboardSettingsKeepWhatIsSet() {
        var settings = KeyboardSettings()
        #expect(settings.keyThreshold == KeyboardInput.keyThreshold)
        #expect(settings.keyRepeatThreshold == KeyboardInput.keyRepeatThreshold)
        #expect(settings.keyboardType == nil && settings.lastKeyboardType == nil && settings.wordRedraw == 0)
        settings.keyThreshold = 12
        #expect(settings.keyThreshold == 12 && KeyboardInput.keyThreshold == 30)
    }
}
