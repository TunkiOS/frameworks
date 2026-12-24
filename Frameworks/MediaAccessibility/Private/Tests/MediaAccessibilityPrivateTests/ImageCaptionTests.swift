import MediaAccessibilityPrivate
import Testing

@Suite struct ImageCaptionTests {
    @Test func tagIsTheArtworkDescription() {
        #expect(ImageCaption.tagPath == "Iptc4xmpExt:ArtworkContentDescription")
    }

    @Test func failuresSayWhatTheSystemSays() {
        #expect(ImageCaption.errorDomain == "com.apple.media.accessibility")
        #expect(ImageCaption.Failure.unreadable(address: "file:///none/x.jpg").description == "Invalid url: file:///none/x.jpg")
        #expect(ImageCaption.Failure.unwritable.description == "Could not create image destination")
        #expect(ImageCaption.Failure.unwritable.code == 0)
        #expect(ImageCaption.Failure.unreadable(address: "").code == 0)
    }
}
