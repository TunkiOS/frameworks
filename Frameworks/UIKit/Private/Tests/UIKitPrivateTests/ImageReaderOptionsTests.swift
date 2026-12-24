import Testing
@testable import UIKitPrivate

// The decoding options of an image reader. The expected options were read with Mirror from
// readers made by the system's UIKit on Mac Catalyst 27.0, one for each configuration here.

private let highDynamicRange: [String: ImageReaderOption] = [
    "kCGComputeHDRStats": .flag(true),
    "kCGImageSourceDecodeRequest": .name("kCGImageSourceDecodeToHDR"),
    "kCGImageSourceDecodeRequestOptions": .flags(["kCGGenerateFlexGTC": true]),
]

private func thumbnail(_ limit: UInt64) -> [String: ImageReaderOption] {
    ["kCGImageSourceCreateThumbnailFromImageAlways": .flag(true), "kCGImageSourceCreateThumbnailFromImageIfAbsent": .flag(true),
     "kCGImageSourceCreateThumbnailWithTransform": .flag(false), "kCGImageSourceThumbnailMaxPixelSize": .pixels(limit)]
}

private func options(hdr: Bool = true, prepares: Bool = false, _ width: Double = 0, _ height: Double = 0) -> [String: ImageReaderOption] {
    ImageReaderOptions.options(prefersHighDynamicRange: hdr, preparesImagesForDisplay: prepares, thumbnailWidth: width, thumbnailHeight: height)
}

@Test func imageReaderOptionsOfTheDefaultConfiguration() {
    #expect(options() == highDynamicRange)
}

@Test func imageReaderOptionsWithoutHighDynamicRange() {
    #expect(options(hdr: false) == ["kCGComputeHDRStats": .flag(true), "kCGImageSourceSkipMetadata": .flag(true)])
    #expect(options(hdr: false, prepares: true) == ["kCGComputeHDRStats": .flag(true), "kCGImageSourceSkipMetadata": .flag(true),
                                                    "kCGImageSourceShouldCache": .flag(true), "kCGImageSourceShouldCacheImmediately": .flag(true)])
    // A thumbnail's metadata is read.
    #expect(options(hdr: false, 10, 12) == thumbnail(12).merging(["kCGComputeHDRStats": .flag(true)]) { a, _ in a })
}

@Test func imageReaderOptionsForDisplay() {
    let caching: [String: ImageReaderOption] = ["kCGImageSourceShouldCache": .flag(true), "kCGImageSourceShouldCacheImmediately": .flag(true)]
    #expect(options(prepares: true) == highDynamicRange.merging(caching) { a, _ in a })
    #expect(options(prepares: true, 10, 12) == highDynamicRange.merging(caching) { a, _ in a }.merging(thumbnail(12)) { a, _ in a })
    #expect(options(hdr: false, prepares: true, 10.5, 12) == caching.merging(thumbnail(12)) { a, _ in a }.merging(["kCGComputeHDRStats": .flag(true)]) { a, _ in a })
}

@Test func imageReaderThumbnailOptions() {
    #expect(options(10, 12) == highDynamicRange.merging(thumbnail(12)) { a, _ in a })
    #expect(options(300, 7) == highDynamicRange.merging(thumbnail(300)) { a, _ in a })
    // The longer side loses its fraction, down to nothing.
    #expect(options(10.5, 3.25) == highDynamicRange.merging(thumbnail(10)) { a, _ in a })
    #expect(options(0.25, 0.5) == highDynamicRange.merging(thumbnail(0)) { a, _ in a })
    // Both sides must be above zero.
    #expect(options(10, 0) == highDynamicRange)
    #expect(options(-3, 5) == highDynamicRange)
    #expect(options(5, -5) == highDynamicRange)
}

@Test func imageReaderThumbnailLimitOfASize() {
    #expect(ImageReaderOptions.thumbnailLimit(width: 10, height: 10) == 10)
    #expect(ImageReaderOptions.thumbnailLimit(width: 4, height: 30) == 30)
    #expect(ImageReaderOptions.thumbnailLimit(width: 10.5, height: 3.25) == 10)
    #expect(ImageReaderOptions.thumbnailLimit(width: 0.25, height: 0.5) == 0)
    #expect(ImageReaderOptions.thumbnailLimit(width: 0, height: 0) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(width: 5, height: 0) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(width: 0, height: 5) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(width: -5, height: -5) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(width: -.infinity, height: 5) == nil)
}

@Test func imageReaderThumbnailLimitOfASizeThatIsNotANumber() {
    // Such a length is not zero or below, so the size still asks for a thumbnail. As the width
    // it is the limit, which then counts as zero; as the height it leaves the width the limit.
    #expect(ImageReaderOptions.thumbnailLimit(width: .nan, height: 5) == 0)
    #expect(ImageReaderOptions.thumbnailLimit(width: 5, height: .nan) == 5)
    #expect(ImageReaderOptions.thumbnailLimit(width: .nan, height: .nan) == 0)
    #expect(ImageReaderOptions.thumbnailLimit(width: .nan, height: 0.5) == 0)
    #expect(ImageReaderOptions.thumbnailLimit(width: 0.5, height: .nan) == 0)
    #expect(ImageReaderOptions.thumbnailLimit(width: .nan, height: .infinity) == 0)
    #expect(ImageReaderOptions.thumbnailLimit(width: .infinity, height: .nan) == UInt64.max)
    // The other length still decides whether there is a thumbnail at all.
    #expect(ImageReaderOptions.thumbnailLimit(width: .nan, height: 0) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(width: 0, height: .nan) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(width: .nan, height: -1) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(width: -1, height: .nan) == nil)
    #expect(options(.nan, 5) == highDynamicRange.merging(thumbnail(0)) { a, _ in a })
    #expect(options(5, .nan) == highDynamicRange.merging(thumbnail(5)) { a, _ in a })
    #expect(options(.nan, 0) == highDynamicRange)
    // The metadata is read whenever the thumbnail keys are there.
    #expect(options(hdr: false, .nan, .nan) == thumbnail(0).merging(["kCGComputeHDRStats": .flag(true)]) { a, _ in a })
}

@Test func imageReaderThumbnailLimitOfAVeryLongSize() {
    // The limit is an unsigned count, and a length past the largest one is the largest.
    #expect(ImageReaderOptions.thumbnailLimit(width: .infinity, height: 5) == UInt64.max)
    #expect(ImageReaderOptions.thumbnailLimit(width: 5, height: .infinity) == UInt64.max)
    #expect(ImageReaderOptions.thumbnailLimit(width: 1e300, height: 5) == UInt64.max)
    #expect(ImageReaderOptions.thumbnailLimit(width: 5, height: 1e300) == UInt64.max)
    #expect(ImageReaderOptions.thumbnailLimit(width: 9.3e18, height: 5) == 9_300_000_000_000_000_000)
    #expect(ImageReaderOptions.thumbnailLimit(width: 1e19, height: 5) == 10_000_000_000_000_000_000)
}

@Test func imageReaderThumbnailLimitAfterWrites() {
    let made = options(10, 10)
    // The limit stays the one the reader was made with, whatever size is written later.
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: 10, currentHeight: 10) == 10)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: 20, currentHeight: 20) == 10)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: 5, currentHeight: 5) == 10)
    // A size written later that asks for no thumbnail gives the full image.
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: 0, currentHeight: 0) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: 5, currentHeight: 0) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: 0, currentHeight: 5) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: -5, currentHeight: -5) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: 5, currentHeight: -5) == nil)
    // A length written later that is not a number still asks for one, unless the other asks for none.
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: .nan, currentHeight: 5) == 10)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: 5, currentHeight: .nan) == 10)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: .nan, currentHeight: .nan) == 10)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: .infinity, currentHeight: 5) == 10)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: .nan, currentHeight: 0) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(in: made, currentWidth: -1, currentHeight: .nan) == nil)
    // A reader made without a thumbnail size never makes one.
    #expect(ImageReaderOptions.thumbnailLimit(in: options(), currentWidth: 10, currentHeight: 10) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(in: options(5, 0), currentWidth: 10, currentHeight: 10) == nil)
    // Nor does one whose limit came to nothing.
    #expect(ImageReaderOptions.thumbnailLimit(in: options(0.25, 0.5), currentWidth: 0.25, currentHeight: 0.5) == nil)
    #expect(ImageReaderOptions.thumbnailLimit(in: options(.nan, 5), currentWidth: 10, currentHeight: 10) == nil)
}
