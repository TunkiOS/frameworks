import GraphiteCore
import GraphiteControls
import Testing
@testable import HIToolboxPrivate

@Suite struct ViewContentTests {

    private func view(_ kind: ControlKind) -> ControlModel {
        ControlModel(address: 1, window: 1, control: Control(kind: kind, bounds: Rect(top: 0, left: 0, bottom: 20, right: 100)))
    }

    @Test func whichViewsLayTextOut() {
        // Recorded on Mac OS X 10.5.8.
        for kind in [ControlKind.button, .checkBox, .staticText, .groupBox] { #expect(view(kind).hasTextLayout) }
        for kind in [ControlKind.editText(isPassword: false), .scrollBar, .userPane] {
            let other = view(kind)
            #expect(!other.setTextFlush(1) && !other.setTextFlush(99) && !other.resetTextFont())
        }
    }

    @Test func textIsFlushed() {
        let text = view(.staticText)
        #expect(text.setTextFlush(2) && text.control.fontStyle.alignment == .flushRight)
        #expect(text.setTextFlush(99) && text.control.fontStyle.alignment == .flushRight)
        #expect(text.setTextFlush(1) && text.control.fontStyle.alignment == .center)
        #expect(text.setTextFlush(0) && text.control.fontStyle.alignment == .flushLeft)
        #expect(text.setTextFlush(3) && text.control.fontStyle.alignment == .flushDefault)
    }

    @Test func noFontIsTheViewsOwn() {
        let text = view(.staticText)
        text.control.fontStyle = ControlFontStyle(flags: [.font, .size, .justification], font: 4, size: 24, justification: 1)
        #expect(text.resetTextFont())
        #expect(text.control.fontStyle.flags == .justification && text.control.fontStyle.alignment == .center)
    }

    @Test func whichViewsHaveNoBestSize() {
        #expect(view(.userPane).hasNoOptimalSize && view(.groupBox).hasNoOptimalSize)
        #expect(!view(.button).hasNoOptimalSize && !view(.staticText).hasNoOptimalSize)
    }

    @Test func objectsInContent() throws {
        func content(_ type: Int16) throws -> ControlContent {
            try #require(ControlContent(bytes: withUnsafeBytes(of: type) { Array($0) } + withUnsafeBytes(of: UInt(4660)) { Array($0) }))
        }
        for type in [Int16(134), 135, 136] { #expect(try content(type).object == 4660) }
        for type in [Int16(0), 3, 131, 132, 137, 138] { #expect(try content(type).object == 0) }
        #expect(try !content(137).isWhole && content(132).isWhole)
    }
}
