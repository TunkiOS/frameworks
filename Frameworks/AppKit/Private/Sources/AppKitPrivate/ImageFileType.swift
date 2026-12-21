/// The image file kinds a bitmap can be written as, by the raw value of
/// the file type enumeration of AppKit.
public enum ImageFileType: UInt, Sendable {
    /// TIFF.
    case tiff = 0
    /// Windows bitmap.
    case bmp = 1
    /// GIF.
    case gif = 2
    /// JPEG.
    case jpeg = 3
    /// PNG.
    case png = 4
    /// JPEG 2000.
    case jpeg2000 = 5

    /// The uniform type identifier of the kind.
    public var identifier: String {
        switch self {
        case .tiff: return "public.tiff"
        case .bmp: return "com.microsoft.bmp"
        case .gif: return "com.compuserve.gif"
        case .jpeg: return "public.jpeg"
        case .png: return "public.png"
        case .jpeg2000: return "public.jpeg-2000"
        }
    }

    /// Whether the kind is lossy, so that a compression factor applies.
    public var isLossy: Bool { self == .jpeg || self == .jpeg2000 }

    /// The factor for a lossy kind, held to 0 through 1.
    public static func clampedQuality(_ factor: Double) -> Double { min(max(factor, 0), 1) }
}
