import Testing
@testable import HIToolboxPrivate

// From the Carbon Help Manager reference: a help content record has a
// minimum and a maximum content, each a type and a value; help tags are on
// when a program starts.
@Suite struct HelpTagTests {

    private func record(types: [UInt32], values: [UInt]) -> [UInt8] {
        var bytes = HelpContentLayout.empty
        for index in 0 ..< 2 {
            let offset = HelpContentLayout.typeOffset(of: index)
            withUnsafeBytes(of: types[index]) { bytes.replaceSubrange(offset ..< offset + 4, with: $0) }
            withUnsafeBytes(of: values[index]) { bytes.replaceSubrange(offset + 4 ..< offset + 4 + $0.count, with: $0) }
        }
        return bytes
    }

    @Test func anEmptyRecordSaysNothing() {
        let empty = HelpContentLayout.empty
        #expect(empty.count == 534)
        #expect(HelpContentLayout.typeOffset(of: 0) == 14 && HelpContentLayout.typeOffset(of: 1) == 274)
        #expect(HelpContentLayout.type(of: 0, in: empty) == HelpContentLayout.noContent)
        #expect(HelpContentLayout.type(of: 1, in: empty) == HelpContentLayout.noContent)
        #expect(empty.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) } == 3)
        #expect(HelpContentLayout.strings(in: empty).isEmpty)
    }

    @Test func onlyStringContentsNameStrings() {
        let cfString: UInt32 = 0x6366_7374, localized: UInt32 = 0x6366_736C, pascal: UInt32 = 0x7073_7472
        #expect(HelpContentLayout.strings(in: record(types: [cfString, localized], values: [0x1000, 0x2000])) == [0x1000, 0x2000])
        #expect(HelpContentLayout.strings(in: record(types: [pascal, cfString], values: [0x1000, 0x2000])) == [0x2000])
        #expect(HelpContentLayout.strings(in: record(types: [cfString, cfString], values: [0, 0x2000])) == [0x2000])
        #expect(HelpContentLayout.strings(in: [1, 2, 3]).isEmpty)
        #expect(HelpContentLayout.type(of: 1, in: [1, 2, 3]) == 0)
    }

    @Test func settingsStartOnWithNoTagUp() {
        let settings = HelpTagSettings()
        #expect(settings.areDisplayed && settings.delay == 0 && settings.shown == nil)
        settings.display(HelpContentLayout.empty)
        #expect(settings.shown == HelpContentLayout.empty)
        settings.hide()
        #expect(settings.shown == nil)
        var tag = HelpTag()
        #expect(tag.content == nil && tag.callback == 0)
        tag.callback = 9
        #expect(tag != HelpTag())
    }
}
