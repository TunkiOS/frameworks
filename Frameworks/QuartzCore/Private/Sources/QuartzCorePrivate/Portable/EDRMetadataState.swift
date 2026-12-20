/// The data supplied by a producer of extended dynamic range content.
@frozen public enum EDRMetadataState: Equatable, Sendable {
    /// HDR10 mastering display and content-light-level messages with optical scale.
    case hdr10(display: [UInt8]?, content: [UInt8]?, opticalScale: Float)
    /// HDR10 mastering display luminance limits with optical scale.
    case luminance(minimum: Float, maximum: Float, opticalScale: Float)
    /// Hybrid log gamma metadata with optional ambient viewing environment.
    case hlg(ambientViewingEnvironment: [UInt8]?)
}
