/// Built-in color-space descriptors shared by the AppKit implementations.
public enum StandardColorSpace: String, CaseIterable, Sendable {
    /// Standard sRGB.
    case sRGB = "kCGColorSpaceSRGB"
    /// Extended sRGB.
    case extendedSRGB = "kCGColorSpaceExtendedSRGB"
    /// Display P3.
    case displayP3 = "kCGColorSpaceDisplayP3"
    /// Adobe RGB (1998).
    case adobeRGB1998 = "kCGColorSpaceAdobeRGB1998"
    /// Generic RGB.
    case genericRGB = "kCGColorSpaceGenericRGB"
    /// Device RGB.
    case deviceRGB = "kCGColorSpaceDeviceRGB"
    /// Generic grayscale.
    case genericGray = "kCGColorSpaceGenericGray"
    /// Generic grayscale with gamma 2.2.
    case genericGamma22Gray = "kCGColorSpaceGenericGrayGamma2_2"
    /// Extended grayscale with gamma 2.2.
    case extendedGenericGamma22Gray = "kCGColorSpaceExtendedGray"
    /// Device grayscale.
    case deviceGray = "kCGColorSpaceDeviceGray"
    /// Generic CMYK.
    case genericCMYK = "kCGColorSpaceGenericCMYK"
    /// Device CMYK.
    case deviceCMYK = "kCGColorSpaceDeviceCMYK"

    /// The number archives give the space, and whether it is one of the
    /// newer ones, which are under a key of their own.
    /// QUIRK: observed on macOS 27.0 by archiving the standard color spaces,
    /// pinned by PrivateClassTests.
    public var archiveNumber: (value: Int, isNewer: Bool) {
        switch self {
        case .genericRGB: (1, false)
        case .genericGray: (2, false)
        case .genericCMYK: (3, false)
        case .deviceRGB: (4, false)
        case .deviceGray: (5, false)
        case .deviceCMYK: (6, false)
        case .sRGB: (7, false)
        case .adobeRGB1998: (8, false)
        case .genericGamma22Gray: (9, false)
        case .displayP3: (12, true)
        case .extendedSRGB: (14, true)
        case .extendedGenericGamma22Gray: (15, true)
        }
    }

    /// The space of an archive's number.
    public init?(archiveNumber: Int) {
        guard let space = Self.allCases.first(where: { $0.archiveNumber.value == archiveNumber }) else { return nil }
        self = space
    }

    /// The color-space model's public integer value.
    public var model: Int {
        switch self {
        case .genericGray, .genericGamma22Gray, .extendedGenericGamma22Gray, .deviceGray: 0
        case .genericCMYK, .deviceCMYK: 2
        default: 1
        }
    }

    /// The built-in English display name.
    public var name: String {
        switch self {
        case .sRGB, .extendedSRGB: "sRGB IEC61966-2.1"
        case .displayP3: "Display P3"
        case .adobeRGB1998: "Adobe RGB (1998)"
        case .genericRGB: "Generic RGB"
        case .deviceRGB: "Device RGB"
        case .genericGray: "Generic Gray"
        case .genericGamma22Gray, .extendedGenericGamma22Gray: "Generic Gray Gamma 2.2 Profile"
        case .deviceGray: "Device Gray"
        case .genericCMYK: "Generic CMYK"
        case .deviceCMYK: "Device CMYK"
        }
    }

    /// Number of non-alpha components.
    public var components: Int {
        switch model {
        case 0: 1
        case 2: 4
        default: 3
        }
    }
}
