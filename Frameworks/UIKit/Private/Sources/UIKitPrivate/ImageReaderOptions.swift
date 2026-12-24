/// One value among the decoding options an image reader keeps.
public enum ImageReaderOption: Equatable, Sendable {
    /// A switch.
    case flag(Bool)
    /// A named choice.
    case name(String)
    /// A length in pixels.
    case pixels(UInt64)
    /// Switches of their own, by name.
    case flags([String: Bool])
}

/// The decoding options an image reader works out from its configuration when it is made, and
/// what they and the configuration as it is later say about thumbnails.
public enum ImageReaderOptions {
    /// Asks for statistics about the image's dynamic range; always on.
    public static let computesDynamicRangeStatistics = "kCGComputeHDRStats"
    /// How the image is decoded; set when high dynamic range is preferred.
    public static let decodeRequest = "kCGImageSourceDecodeRequest"
    /// The decode request that keeps high dynamic range.
    public static let decodeToHighDynamicRange = "kCGImageSourceDecodeToHDR"
    /// Switches for the decode request; set with it.
    public static let decodeRequestOptions = "kCGImageSourceDecodeRequestOptions"
    /// The one switch among the decode request's options.
    public static let generatesToneCurve = "kCGGenerateFlexGTC"
    /// Leaves the image's metadata unread; set for a full-size image without high dynamic range.
    public static let skipsMetadata = "kCGImageSourceSkipMetadata"
    /// Keeps the decoded pixels; set when images are prepared for display.
    public static let caches = "kCGImageSourceShouldCache"
    /// Decodes when the image is made; set when images are prepared for display.
    public static let cachesImmediately = "kCGImageSourceShouldCacheImmediately"
    /// Makes a thumbnail from the full image even if the file has one; set with a thumbnail size.
    public static let thumbnailFromImageAlways = "kCGImageSourceCreateThumbnailFromImageAlways"
    /// Makes a thumbnail from the full image if the file has none; set with a thumbnail size.
    public static let thumbnailFromImageIfAbsent = "kCGImageSourceCreateThumbnailFromImageIfAbsent"
    /// Whether the thumbnail is turned as the file's orientation says; off, set with a thumbnail size.
    public static let thumbnailWithTransform = "kCGImageSourceCreateThumbnailWithTransform"
    /// The longest side a thumbnail may have, in pixels; set with a thumbnail size.
    public static let thumbnailMaxPixelSize = "kCGImageSourceThumbnailMaxPixelSize"

    /// The longest side, in whole pixels, of the thumbnails a preferred size asks for, or nil when
    /// the size asks for no thumbnail, which it does when either length is zero or below.
    ///
    /// The limit is the height when the height is at least the width, else the width, without
    /// its fraction. A length that is not a number is neither zero nor below, and is at least
    /// nothing: so a width that is not a number is the limit whatever the height, and a height
    /// that is not a number leaves the width as the limit. A limit that is not a number counts
    /// as zero, and one too large to count is the largest count there is.
    public static func thumbnailLimit(width: Double, height: Double) -> UInt64? {
        if width <= 0 || height <= 0 { return nil }
        let longest = height >= width ? height : width
        if longest.isNaN { return 0 }
        return longest >= 0x1p64 ? UInt64.max : UInt64(longest)
    }

    /// The options for a configuration's settings.
    public static func options(prefersHighDynamicRange: Bool, preparesImagesForDisplay: Bool,
                               thumbnailWidth: Double, thumbnailHeight: Double) -> [String: ImageReaderOption] {
        var options: [String: ImageReaderOption] = [computesDynamicRangeStatistics: .flag(true)]
        let limit = thumbnailLimit(width: thumbnailWidth, height: thumbnailHeight)
        if prefersHighDynamicRange {
            options[decodeRequest] = .name(decodeToHighDynamicRange)
            options[decodeRequestOptions] = .flags([generatesToneCurve: true])
        } else if limit == nil {
            options[skipsMetadata] = .flag(true)
        }
        if preparesImagesForDisplay {
            options[caches] = .flag(true)
            options[cachesImmediately] = .flag(true)
        }
        if let limit {
            options[thumbnailFromImageAlways] = .flag(true)
            options[thumbnailFromImageIfAbsent] = .flag(true)
            options[thumbnailWithTransform] = .flag(false)
            options[thumbnailMaxPixelSize] = .pixels(limit)
        }
        return options
    }

    /// The longest side of the thumbnail a reader makes now, or nil for the image at full size.
    /// A reader makes thumbnails only while its options have a limit above zero and its
    /// configuration, which may have been written to since, still asks for one, as any size does
    /// that has no length of zero or below; the limit stays the one in the options.
    public static func thumbnailLimit(in options: [String: ImageReaderOption], currentWidth: Double, currentHeight: Double) -> UInt64? {
        guard case .pixels(let limit)? = options[thumbnailMaxPixelSize], limit > 0,
              thumbnailLimit(width: currentWidth, height: currentHeight) != nil else { return nil }
        return limit
    }
}
