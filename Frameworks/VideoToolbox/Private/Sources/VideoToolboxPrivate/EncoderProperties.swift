import Foundation

/// A property's value, as far as an encoder reads it.
public enum PropertyValue: Equatable, Sendable {
    case boolean(Bool)
    case number(Double)
    case text(String)
    case numbers([Double])
    /// A dictionary's numbers.
    case dictionary([String: Double])
    /// Data of a number of bytes.
    case data(Int)
    case multiPassStorage
    case other
}

/// The properties of a compression session, and the encoder settings they make.
public struct EncoderProperties: Sendable {
    public let codec: EncoderCodec

    private var values: [String: PropertyValue] = [:]

    public init(codec: EncoderCodec) { self.codec = codec }

    private static let commonProperties: [String: PropertyDescription] = [
        "NumberOfPendingFrames": PropertyDescription(.number, isReadOnly: true),
        "PixelBufferPoolIsShared": PropertyDescription(.boolean, isReadOnly: true),
        "VideoEncoderPixelBufferAttributes": PropertyDescription(isReadOnly: true),
        "EncoderID": PropertyDescription(isReadOnly: true),
        "RealTime": PropertyDescription(.boolean),
        "MaximizePowerEfficiency": PropertyDescription(.boolean),
        "PrioritizeEncodingSpeedOverQuality": PropertyDescription(.boolean),
        "ExpectedFrameRate": PropertyDescription(.number),
        "ExpectedDuration": PropertyDescription(.number),
        "SourceFrameCount": PropertyDescription(.number),
        "YCbCrMatrix": PropertyDescription(.enumeration(["ITU_R_709_2", "ITU_R_601_4", "ITU_R_2020"])),
        "ColorPrimaries": PropertyDescription(.enumeration(["ITU_R_709_2", "EBU_3213", "SMPTE_C", "ITU_R_2020", "P3_D65"])),
        "TransferFunction": PropertyDescription(.enumeration([
            "ITU_R_709_2", "Linear", "IEC_sRGB", "ITU_R_2020", "SMPTE_ST_2084_PQ", "ITU_R_2100_HLG",
        ])),
        "CleanAperture": PropertyDescription(),
        "PixelAspectRatio": PropertyDescription(),
        "MasteringDisplayColorVolume": PropertyDescription(),
        "ContentLightLevelInfo": PropertyDescription(),
    ]

    private static let temporalProperties: [String: PropertyDescription] = [
        "AllowFrameReordering": PropertyDescription(.boolean),
        "AllowTemporalCompression": PropertyDescription(.boolean),
        "MaxKeyFrameInterval": PropertyDescription(.number),
        "MaxKeyFrameIntervalDuration": PropertyDescription(.number),
        "AverageBitRate": PropertyDescription(.number),
        "DataRateLimits": PropertyDescription(),
        "Quality": PropertyDescription(.number),
    ]

    private static let h264Profiles: [String] = {
        let levels = ["3_0", "3_1", "3_2", "4_0", "4_1", "4_2", "5_0", "5_1", "5_2", "AutoLevel"]
        return ["H264_Baseline_1_3"] + ["Baseline", "Main", "High"].flatMap { profile in levels.map { "H264_\(profile)_\($0)" } }
            + ["H264_ConstrainedBaseline_AutoLevel", "H264_ConstrainedHigh_AutoLevel"]
    }()

    /// The properties an encoder of a codec has.
    public static func supported(by codec: EncoderCodec) -> [String: PropertyDescription] {
        var properties = commonProperties
        if codec.isTemporal { properties.merge(temporalProperties) { $1 } }
        switch codec {
        case .h264:
            properties["ProfileLevel"] = PropertyDescription(.enumeration(h264Profiles))
            properties["H264EntropyMode"] = PropertyDescription(.enumeration(["CAVLC", "CABAC"]))
        case .hevc: properties["ProfileLevel"] = PropertyDescription(.enumeration(["HEVC_Main_AutoLevel", "HEVC_Main10_AutoLevel"]))
        case .jpeg: properties["Quality"] = PropertyDescription(.number)
        default: break
        }
        if codec.supportsMultiplePasses { properties["MultiPassStorage"] = PropertyDescription() }
        return properties
    }

    /// Sets a property, or with nil returns it to its default.
    public mutating func set(_ key: String, to value: PropertyValue?) throws(Status) {
        guard let description = Self.supported(by: codec)[key] else { throw .propertyNotSupported }
        guard !description.isReadOnly else { throw .propertyReadOnly }
        if let value, !Self.accepts(value, for: key, description) { throw .parameter }
        values[key] = value
    }

    private static func accepts(_ value: PropertyValue, for key: String, _ description: PropertyDescription) -> Bool {
        switch (description.kind, value) {
        case (.boolean, .boolean): return true
        case (.number, .number(let number)):
            guard number.isFinite else { return false }
            return key == "Quality" ? (0...1).contains(number) : number >= 0
        case (.enumeration(let names), .text(let name)): return names.contains(name)
        case (nil, .numbers(let limits)):
            // Pairs of a number of bytes and of seconds.
            return key == "DataRateLimits" && limits.count % 2 == 0 && limits.allSatisfy { $0 >= 0 }
        case (nil, .dictionary(let numbers)):
            let needed: [String] = switch key {
            case "CleanAperture": ["Width", "Height", "HorizontalOffset", "VerticalOffset"]
            case "PixelAspectRatio": ["HorizontalSpacing", "VerticalSpacing"]
            default: []
            }
            return !needed.isEmpty && needed.allSatisfy { numbers[$0] != nil }
        case (nil, .data(let count)):
            // The sizes of the HEVC messages with the same content.
            return key == "MasteringDisplayColorVolume" && count == 24 || key == "ContentLightLevelInfo" && count == 4
        case (nil, .multiPassStorage): return key == "MultiPassStorage"
        default: return false
        }
    }

    /// A property's value, or its default; nil for one that has none.
    public func value(_ key: String) -> PropertyValue? {
        if let value = values[key] { return value }
        guard Self.supported(by: codec)[key] != nil else { return nil }
        switch key {
        case "AllowFrameReordering", "AllowTemporalCompression": return .boolean(true)
        case "MaximizePowerEfficiency", "PrioritizeEncodingSpeedOverQuality", "PixelBufferPoolIsShared": return .boolean(false)
        case "MaxKeyFrameInterval", "MaxKeyFrameIntervalDuration", "AverageBitRate", "SourceFrameCount", "ExpectedDuration": return .number(0)
        case "ExpectedFrameRate": return .number(30)
        case "DataRateLimits": return .numbers([])
        case "Quality": return .number(codec == .jpeg ? 0.5 : -1)
        case "EncoderID": return .text(codec.encoderIdentifier)
        default: return nil
        }
    }

    private func number(_ key: String) -> Double {
        if case .number(let number) = value(key) { number } else { 0 }
    }

    private func isOn(_ key: String) -> Bool { value(key) == .boolean(true) }

    private func text(_ key: String) -> String? {
        if case .text(let text) = value(key) { text } else { nil }
    }

    /// The most seconds between keyframes; 0 for any number.
    public var maximumKeyframeDuration: Double { number("MaxKeyFrameIntervalDuration") }

    /// Whether samples may come in another order than their pictures.
    public var allowsReordering: Bool { codec.isTemporal && isOn("AllowFrameReordering") && isOn("AllowTemporalCompression") && profile != "baseline" }

    /// The encoder's name for the profile.
    private var profile: String? {
        let name = text("ProfileLevel") ?? ""
        switch codec {
        case .h264:
            // The encoder's only profile without arithmetic coding, which all the others' decoders take.
            if text("H264EntropyMode") == "CAVLC" || name.contains("Baseline") { return "baseline" }
            return name.contains("Main") ? "main" : name.contains("High") ? "high" : nil
        case .hevc: return name.contains("Main10") ? "main10" : name.contains("Main") ? "main" : nil
        default: return nil
        }
    }

    /// The settings for an encoder of pictures like the first, shown for `duration` seconds.
    public func settings(width: Int, height: Int, color: PictureColor, isTenBit: Bool, duration: Double?) -> PictureEncoder.Settings {
        var settings = PictureEncoder.Settings(codec: codec, width: width, height: height)
        settings.color = color
        settings.profile = profile
        settings.isTenBit = codec == .hevc && (profile == "main10" || profile == nil && isTenBit)
        settings.allowsReordering = allowsReordering
        // The rate the program expects, or else that of the first picture.
        var rate = values["ExpectedFrameRate"].map { _ in number("ExpectedFrameRate") } ?? 0
        if rate <= 0 { rate = duration.map { $0 > 0 ? 1 / $0 : 0 } ?? 0 }
        settings.framesPerSecond = rate > 0 ? Int(min(max(rate, 1), 1000).rounded()) : 30
        if codec.isTemporal {
            let interval = isOn("AllowTemporalCompression") ? number("MaxKeyFrameInterval") : 1
            settings.keyframeInterval = interval >= 1 ? Int(min(interval, 1e9)) : nil
        }
        settings.bitRate = bitRate(pixelsPerSecond: Double(width * height * settings.framesPerSecond))
        return settings
    }

    private func bitRate(pixelsPerSecond: Double) -> Int? {
        var rate: Double?
        if number("AverageBitRate") > 0 {
            rate = number("AverageBitRate")
        } else if case .number(let quality) = value("Quality"), quality >= 0 {
            // The encoder takes a rate only: bits for each pixel that grow with the quality.
            let (lowest, growth): (Double, Double) = codec == .jpeg ? (0.3, 40) : codec == .hevc ? (0.006, 100) : (0.01, 100)
            rate = lowest * pow(growth, quality) * pixelsPerSecond
        }
        if case .numbers(let limits) = value("DataRateLimits") {
            for index in stride(from: 0, to: limits.count, by: 2) where limits[index] > 0 && limits[index + 1] > 0 {
                rate = min(rate ?? .infinity, limits[index] * 8 / limits[index + 1])
            }
        }
        return rate.map { Int(min(max($0, 1000), 2e9)) }
    }
}
