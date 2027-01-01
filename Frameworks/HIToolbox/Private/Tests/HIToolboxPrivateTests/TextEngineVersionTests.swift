import HIToolboxPrivate
import Testing

@Suite struct TextEngineVersionTests {

    @Test func theValueIsTheFourBytesMajorFirst() {
        #expect(TextEngineVersion(major: 1, minor: 3).value == 0x0130_8000)
        #expect(TextEngineVersion(major: 2, minor: 1, bugFix: 4, stage: 0x60, nonRelease: 7).value == 0x0214_6007)
    }

    @Test func minorAndBugFixKeepOneDigitEach() {
        #expect(TextEngineVersion(major: 1, minor: 0x12, bugFix: 0x34).minorAndBugFix == 0x24)
    }

    @Test func theCurrentVersionAndItsFeatures() {
        #expect(TextEngineVersion.current.value == 0x0130_8000)
        #expect(TextEngineVersion.features == 3)
        #expect(TextEngineVersion.unicodeByDefault == 1 && TextEngineVersion.carbonEventsByDefault == 2)
    }
}
