#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// One of the audio units that are always there.
public enum UnitKind: CaseIterable, Sendable {
    case converter, varispeed, spatialMixer, mixer3D, multichannelMixer, matrixMixer, stereoMixer, deviceOutput, defaultOutput, genericOutput, remoteOutput, systemOutput, voiceOutput, instrument

    /// Its type, its subtype and its name.
    public var identity: (type: String, subtype: String, name: String, version: UInt32) {
        switch self {
        case .converter: ("aufc", "conv", "AUConverter", 0x10600)
        case .varispeed: ("aufc", "vari", "AUVarispeed", 0x10600)
        case .instrument: ("aumu", "dls ", "DLSMusicDevice", 0x10600)
        case .spatialMixer: ("aumx", "3dem", "AUSpatialMixer", 0x10608)
        // Programs ask for more than 2.1 before they use the distances.
        case .mixer3D: ("aumx", "3dmx", "AUMixer3D", 0x20400)
        case .multichannelMixer: ("aumx", "mcmx", "AUMultiChannelMixer", 0x10600)
        case .matrixMixer: ("aumx", "mxmx", "AUMatrixMixer", 0x10600)
        case .stereoMixer: ("aumx", "smxr", "AUMixer", 0x10600)
        case .deviceOutput: ("auou", "ahal", "AudioDeviceOutput", 0x10600)
        case .defaultOutput: ("auou", "def ", "DefaultOutputUnit", 0x10600)
        case .genericOutput: ("auou", "genr", "GenericOutput", 0x10600)
        case .remoteOutput: ("auou", "rioc", "AUAudioIO", 0x10600)
        case .systemOutput: ("auou", "sys ", "SystemOutputUnit", 0x10600)
        case .voiceOutput: ("auou", "vpio", "AUVoiceProcessor", 0x10600)
        }
    }
    /// Whether it plays on a device.
    public var isDevice: Bool { [.deviceOutput, .defaultOutput, .remoteOutput, .systemOutput, .voiceOutput].contains(self) }
    public var isOutput: Bool { isDevice || self == .genericOutput }
    public var isMixer: Bool { [.spatialMixer, .mixer3D, .multichannelMixer, .matrixMixer, .stereoMixer].contains(self) }
    public var isSpatial: Bool { self == .spatialMixer || self == .mixer3D }
    /// How many inputs it starts with.
    public var inputCount: Int {
        switch self {
        case .multichannelMixer: 8
        case .stereoMixer, .matrixMixer, .mixer3D: 64
        case .spatialMixer: 32
        case .instrument: 0
        default: 1
        }
    }
    public var maximumFrames: UInt32 { self == .spatialMixer ? 4096 : 1156 }

    /// The parameters it has in a scope.
    public func parameters(_ scope: UnitScope) -> [ParameterInfo] {
        let decibels: ClosedRange<Float> = -120...20, distance: ClosedRange<Float> = -10000...10000
        switch (self, scope) {
        case (.multichannelMixer, .input):
            return [.init(0, "Gain", .linear, 0...1, Self.fullGain), .init(1, "Enable", .boolean, 0...1, 1), .init(2, "Pan", .pan, 0...1, 0)]
        case (.multichannelMixer, .output): return [.init(0, "Gain", .linear, 0...1, Self.fullGain), .init(2, "Pan", .pan, 0...1, 0)]
        case (.stereoMixer, .input): return [.init(0, "Gain", .mixerFader, 0...1, 1), .init(1, "Pan", .pan, 0...1, 0.5)]
        case (.stereoMixer, .output): return [.init(0, "Gain", .mixerFader, 0...1, 1)]
        case (.matrixMixer, .input), (.matrixMixer, .output): return [.init(0, "Gain", .linear, 0...1, 0), .init(1, "Enable", .boolean, 0...1, 1)]
        case (.matrixMixer, .global): return [.init(0, "Gain", .linear, 0...1, 0)]
        case (.spatialMixer, .input), (.mixer3D, .input):
            return [.init(0, "Azimuth", .degrees, -180...180, 0), .init(1, "Elevation", .degrees, -90...90, 0), .init(2, "Distance", .meters, 0...10000, 0),
                    .init(3, "Gain", .decibels, decibels, 0), .init(4, "Rate", .generic, 0.1...10, 1), .init(5, "Enable", .boolean, 0...1, 1),
                    .init(6, "Min Gain", .linear, 0...10, 0), .init(7, "Max Gain", .linear, 0...10, 10), .init(8, "Reverb Blend", .percent, 0...100, 30),
                    .init(10, "Occlusion Attenuation", .decibels, -100...0, 0), .init(11, "Obstruction Attenuation", .decibels, -100...0, 0)]
        case (.spatialMixer, .output), (.mixer3D, .output): return [.init(3, "Gain", .decibels, decibels, 0)]
        case (.spatialMixer, .global), (.mixer3D, .global):
            return [.init(9, "Global Reverb Gain", .decibels, -40...40, 0), .init(19, "head yaw", .degrees, -180...180, 0), .init(20, "head pitch", .degrees, -90...90, 0),
                    .init(21, "head roll", .degrees, -180...180, 0), .init(36, "listener position X", .meters, distance, 0),
                    .init(37, "listener position Y", .meters, distance, 0), .init(38, "listener position Z", .meters, distance, 0)]
        case (.varispeed, .global):
            return [.init(0, "Playback Rate", .rate, 0.25...4, 1, scale: .logarithmic), .init(1, "Playback Pitch", .cents, -2400...2400, 0)]
        case (.instrument, .global): return [.init(0, "Tuning", .cents, -1200...1200, 0), .init(1, "Gain", .decibels, decibels, 0)]
        case (_, .global) where isDevice: return [.init(14, "Volume", .linear, 0...1, 1)]
        default: return []
        }
    }
    // QUIRK: on a Mac the gains of the multichannel mixer start at 0, so that nothing is heard until a program sets them. Seen in what a
    // new unit answers and plays, on macOS 27.0. On iOS programs play through it without setting any. Pinned by testMixers in Tests/main.m.
#if os(iOS) && !targetEnvironment(macCatalyst)
    private static let fullGain: Float = 1
#else
    private static let fullGain: Float = 0
#endif
}

/// A part of a unit that has properties and parameters of its own.
public enum UnitScope: UInt32, Sendable { case global, input, output }

/// What a parameter is for, and which values it takes.
public struct ParameterInfo: Equatable, Sendable {
    /// The numbers of the units of measurement.
    public enum Unit: UInt32, Sendable {
        case generic, indexed, boolean, percent, seconds, sampleFrames, phase, rate, hertz, cents, relativeSemitones, midiNote, midiController
        case decibels, linear, degrees, equalPower, mixerFader, pan, meters
    }
    /// How the values lie on a slider.
    public enum Scale: UInt32, Sendable {
        case plain = 0, squareRoot = 0x10000, squared = 0x20000, cubed = 0x30000, cubeRoot = 0x40000, exponential = 0x50000, logarithmic = 0x400000
        private static let mask: UInt32 = 0x470000
        public init(flags: UInt32) { self = Scale(rawValue: flags & Self.mask) ?? .plain }
    }
    public var id: UInt32, name: String, unit: Unit, range: ClosedRange<Float>, initial: Float, scale: Scale
    public init(_ id: UInt32, _ name: String, _ unit: Unit, _ range: ClosedRange<Float>, _ initial: Float, scale: Scale = .plain) {
        (self.id, self.name, self.unit, self.range, self.initial, self.scale) = (id, name, unit, range, initial, scale)
    }
    /// It can be read and written, its name is a string of its own, and apart from a switch it may change at any moment.
    public var flags: UInt32 { 0xc8000000 | (unit == .boolean ? 0 : 0x2000000) | scale.rawValue }

    /// The value at a place between 0 and 1 of a slider.
    public func value(at place: Float) -> Float {
        let place = Double(min(max(place, 0), 1)), low = Double(range.lowerBound), high = Double(range.upperBound)
        if isLogarithmic, low > 0 { return Float(low * pow(high / low, place)) }
        let bent: Double = switch scale {
        case .squareRoot: place * place
        case .squared: place.squareRoot()
        case .cubed: cbrt(place)
        case .cubeRoot: place * place * place
        case .exponential: log(1 + place * (exp(1) - 1))
        default: place
        }
        return Float(low + (high - low) * bent)
    }
    /// The place between 0 and 1 of a value.
    public func place(of value: Float) -> Float {
        let low = Double(range.lowerBound), high = Double(range.upperBound), value = min(max(Double(value), low), high)
        guard high > low else { return 0 }
        if isLogarithmic, low > 0 { return Float(log(value / low) / log(high / low)) }
        let part = (value - low) / (high - low)
        let bent: Double = switch scale {
        case .squareRoot: part.squareRoot()
        case .squared: part * part
        case .cubed: part * part * part
        case .cubeRoot: cbrt(part)
        case .exponential: (exp(part) - 1) / (exp(1) - 1)
        default: part
        }
        return Float(bent)
    }
    private var isLogarithmic: Bool { scale == .logarithmic || unit == .hertz }

    /// A value as text with so many digits, counted from the first one of the largest value there can be.
    public func text(_ value: Double, digits: Int) -> String {
        let most = max(abs(Double(range.lowerBound)), abs(Double(range.upperBound)))
        let decimals = min(max(0, digits - 1 - (most > 0 ? Int(log10(most).rounded(.down)) : 0)), 15), power = pow(10, Double(decimals))
        let scaled = (abs(value) * power).rounded(.toNearestOrEven)
        guard scaled.isFinite, scaled < 9e18 else { return "\(value)" }
        let whole = UInt64(scaled), unit = UInt64(power), sign = value < 0 && whole > 0 ? "-" : ""
        guard decimals > 0 else { return sign + "\(whole)" }
        let rest = "\(whole % unit)"
        return sign + "\(whole / unit)." + String(repeating: "0", count: decimals - rest.count) + rest
    }
}
