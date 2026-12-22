import Testing
@testable import VideoToolboxPrivate

@Test func statusesHaveTheHeadersNumbers() {
    #expect(Status.propertyNotSupported.rawValue == -12900)
    #expect(Status.couldNotFindVideoDecoder.rawValue == -12906)
    #expect(Status.couldNotFindExtension.rawValue == -19510)
}
