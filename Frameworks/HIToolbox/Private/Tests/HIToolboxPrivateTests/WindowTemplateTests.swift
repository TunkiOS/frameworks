import Testing
import GraphiteCore
@testable import HIToolboxPrivate

// 'WIND' resources, laid out as MacWindows.r's template gives them.

@Suite struct WindowTemplateTests {

    private func resource(title: String, visible: UInt8 = 1, goAway: UInt8 = 1, extra: [UInt8] = []) -> [UInt8] {
        let text = Array(title.utf8)
        return [0, 40, 0, 20, 0, 240, 1, 64,  // bounds: 40, 20, 240, 320
                0, 8,                          // procID: zoomDocProc
                visible, 0, goAway, 0,
                0x12, 0x34, 0x56, 0x78,        // refCon
                UInt8(text.count)] + text + extra
    }

    @Test func aTemplateIsReadAsTheResourceLaysItOut() throws {
        let template = try #require(WindowTemplate(bytes: resource(title: "Untitled", extra: [0x28, 0x0A])))
        #expect(template.bounds == Rect(top: 40, left: 20, bottom: 240, right: 320))
        #expect(template.procID == 8)
        #expect(template.isVisible && template.hasGoAway)
        #expect(template.referenceConstant == 0x1234_5678)
        #expect(template.title == PascalString("Untitled"))
    }

    @Test func flagsAreOff() throws {
        let template = try #require(WindowTemplate(bytes: resource(title: "", visible: 0, goAway: 0)))
        #expect(!template.isVisible && !template.hasGoAway)
        #expect(template.title.bytes.isEmpty)
    }

    @Test func shortResourcesAreRefused() {
        #expect(WindowTemplate(bytes: [UInt8](repeating: 0, count: 18)) == nil)
        #expect(WindowTemplate(bytes: Array(resource(title: "Untitled").dropLast())) == nil)
    }
}
