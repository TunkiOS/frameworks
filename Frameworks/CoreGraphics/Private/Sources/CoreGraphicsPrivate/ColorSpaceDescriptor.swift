/// Metadata for a CoreGraphics color space independent of its object runtime.
public struct ColorSpaceDescriptor: Equatable, Hashable, Sendable {
    /// The CoreGraphics color model.
    public let model: Int32
    /// Its public name, when it has one.
    public let name: String?
    /// The number of color components.
    public let components: Int
    /// ICC data when the space was created from a profile.
    public let profile: [UInt8]?

    private let flags: Flags

    private struct Flags: OptionSet, Hashable, Sendable {
        let rawValue: UInt8
        static let wide = Self(rawValue: 1 << 0)
        static let extended = Self(rawValue: 1 << 1)
        static let pq = Self(rawValue: 1 << 2)
        static let hlg = Self(rawValue: 1 << 3)
    }

    /// Creates a space with the specified C color model.
    public init(model: Int32, name: String? = nil, components: Int? = nil, profile: [UInt8]? = nil) {
        self.model = model
        self.name = name
        self.profile = profile
        self.components = components ?? Self.defaultComponents(model)
        flags = []
    }

    private init(model: Int32, name: String?, components: Int? = nil, flags: Flags, profile: [UInt8]? = nil) {
        self.model = model
        self.name = name
        self.profile = profile
        self.components = components ?? Self.defaultComponents(model)
        self.flags = flags
    }

    private static func defaultComponents(_ model: Int32) -> Int {
        switch model {
        case 0, 5: return 1
        case 2: return 4
        case 6: return 0
        default: return 3
        }
    }

    /// Resolves a documented standard color-space name.
    public init?(named name: String) {
        guard let descriptor = Self.named[name] else { return nil }
        self = descriptor
    }

    /// Creates a device-dependent space, whose public name identifies its model.
    public static func device(model: Int32) -> Self? {
        switch model {
        case 0: return Self(model: 0, name: "kCGColorSpaceDeviceGray")
        case 1: return Self(model: 1, name: "kCGColorSpaceDeviceRGB")
        case 2: return Self(model: 2, name: "kCGColorSpaceDeviceCMYK")
        default: return nil
        }
    }

    /// Creates a profile-backed space from the ICC header's color model.
    public init?(iccData: [UInt8]) {
        guard let model = ICCProfiles.model(of: iccData) else { return nil }
        self.init(model: model, profile: iccData)
    }

    /// Whether this color space uses a wider RGB gamut.
    public var isWideGamutRGB: Bool { flags.contains(.wide) }
    /// Whether its components can extend past the standard range.
    public var usesExtendedRange: Bool { flags.contains(.extended) }
    /// Whether its transfer function is PQ.
    public var isPQBased: Bool { flags.contains(.pq) }
    /// Whether its transfer function is HLG.
    public var isHLGBased: Bool { flags.contains(.hlg) }
    /// Whether its transfer function supports high dynamic range.
    public var isHDR: Bool { isPQBased || isHLGBased }
    /// Whether it uses an ITU-R BT.2100 transfer function.
    public var usesITUR2100TransferFunction: Bool { isHDR }
    /// Whether the model is usable as an output color space.
    public var supportsOutput: Bool { [0, 1, 2, 3, 7].contains(model) }

    /// Returns the available ICC display profile for the descriptor.
    public var iccData: [UInt8]? {
        if let profile { return profile }
        guard let name else { return nil }
        return ICCProfiles.profile(for: name)
    }

    /// The property-list name used for a standard or device space.
    public var propertyListName: String? {
        switch name {
        case "kCGColorSpaceDeviceGray": return "kCGColorSpaceGenericGrayGamma2_2"
        case "kCGColorSpaceDeviceRGB": return "kCGColorSpaceSRGB"
        case "kCGColorSpaceDeviceCMYK": return "kCGColorSpaceGenericCMYK"
        default: return name
        }
    }

    /// A color space with a linear transfer curve, when a standard counterpart is available.
    public var linearized: Self? { transformed(linear: true, extended: usesExtendedRange) }
    /// A color space whose components use an extended range.
    public var extended: Self? { transformed(linear: isLinear, extended: true) }
    /// A space with linear, extended components.
    public var extendedLinearized: Self? { transformed(linear: true, extended: true) }
    /// The standard-range counterpart, or the original if its range is already standard.
    public var standardRange: Self {
        guard usesExtendedRange, let result = transformed(linear: isLinear, extended: false) else { return self }
        return result
    }

    private var isLinear: Bool { name?.contains("Linear") == true }

    private func transformed(linear: Bool, extended: Bool) -> Self? {
        guard let name, !name.contains("Device") else { return nil }
        let base: String
        if name.contains("SRGB") { base = "SRGB" }
        else if name.contains("DisplayP3") { base = "DisplayP3" }
        else if name.contains("ITUR_2020") { base = "ITUR_2020" }
        else if model == 0 { base = "Gray" }
        else { return nil }
        if isHDR && !linear { return nil }
        if base == "Gray" && !linear && !extended { return Self(named: "kCGColorSpaceGenericGrayGamma2_2") }
        return Self(named: "kCGColorSpace" + (extended ? "Extended" : "") + (linear ? "Linear" : "") + base)
    }

    /// Named colorspace metadata observed through the SDK's public accessors.
    private static let named: [String: Self] = {
        let groups: [(Int32, Flags, [String])] = [
            (0, [], ["GenericGray", "GenericGrayGamma2_2", "LinearGray"]),
            (0, [.extended], ["ExtendedGray", "ExtendedLinearGray"]),
            (1, [], ["GenericRGB", "GenericRGBLinear", "SRGB", "LinearSRGB", "ITUR_709", "CoreMedia709"]),
            (1, [.wide], ["DisplayP3", "LinearDisplayP3", "AdobeRGB1998", "ACESCGLinear", "ITUR_2020",
                          "ITUR_2020_sRGBGamma", "LinearITUR_2020", "ROMMRGB", "DCIP3"]),
            (1, [.wide, .extended], ["ExtendedSRGB", "ExtendedLinearSRGB", "ExtendedDisplayP3",
                                     "ExtendedLinearDisplayP3", "ExtendedITUR_2020", "ExtendedLinearITUR_2020"]),
            (1, [.pq], ["ITUR_709_PQ"]),
            (1, [.hlg], ["ITUR_709_HLG"]),
            (1, [.wide, .pq], ["ITUR_2100_PQ", "DisplayP3_PQ"]),
            (1, [.wide, .hlg], ["ITUR_2100_HLG", "DisplayP3_HLG"]),
            (2, [], ["GenericCMYK"]),
            (3, [], ["GenericLab"]),
            (7, [.extended], ["GenericXYZ"]),
        ]
        var result: [String: Self] = [:]
        for (model, flags, names) in groups {
            for suffix in names {
                let name = "kCGColorSpace" + suffix
                result[name] = Self(model: model, name: name, flags: flags)
            }
        }
        result["kCGColorSpaceDeviceGray"] = Self.device(model: 0)
        result["kCGColorSpaceDeviceRGB"] = Self.device(model: 1)
        result["kCGColorSpaceDeviceCMYK"] = Self.device(model: 2)
        result["kCGColorSpaceColoredPattern"] = Self(model: 6, name: "kCGColorSpaceColoredPattern")
        result["kCGColorSpaceITUR_2020_PQ"] = result["kCGColorSpaceITUR_2100_PQ"]
        result["kCGColorSpaceITUR_2020_HLG"] = result["kCGColorSpaceITUR_2100_HLG"]
        result["kCGColorSpaceDisplayP3_PQ_EOTF"] = result["kCGColorSpaceDisplayP3_PQ"]
        result["kCGColorSpaceITUR_2020_PQ_EOTF"] = result["kCGColorSpaceITUR_2100_PQ"]
        return result
    }()
}
