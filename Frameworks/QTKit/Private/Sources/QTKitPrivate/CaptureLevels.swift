import Foundation

/// How loud the channels of some sound are, in decibels: 0 is the loudest there is, and
/// silence is -160.
public struct CaptureLevels: Sendable, Equatable {
    public static let silence = -160.0
    /// How long a peak is held before it falls.
    static let hold = 1.0

    public private(set) var average: [Double] = []
    public private(set) var peak: [Double] = []
    /// When each peak was reached, in seconds.
    private var reached: [Double] = []

    init(channels: Int = 0) {
        average = Array(repeating: Self.silence, count: channels)
        (peak, reached) = (average, Array(repeating: -.infinity, count: channels))
    }

    static func decibels(_ amplitude: Double) -> Double { amplitude > 0 ? max(20 * log10(amplitude), silence) : silence }

    /// Listens to the sound that is heard at a time in seconds.
    mutating func listen(to sound: CaptureSound, at time: Double) {
        guard sound.frames > 0 else { return }
        if peak.count != sound.channels { self = CaptureLevels(channels: sound.channels) }
        for channel in 0..<sound.channels {
            var loudest = 0.0, power = 0.0
            for index in stride(from: channel, to: sound.samples.count, by: sound.channels) {
                let sample = Double(sound.samples[index])
                loudest = max(loudest, abs(sample))
                power += sample * sample
            }
            average[channel] = Self.decibels((power / Double(sound.frames)).squareRoot())
            let level = Self.decibels(loudest)
            if level >= peak[channel] || time >= reached[channel] + Self.hold || time < reached[channel] {
                (peak[channel], reached[channel]) = (level, time)
            }
        }
    }
}

/// How the sound that goes through a connection is changed.
public struct CaptureMix: Sendable, Equatable {
    /// 1 leaves it as it is, and more makes it louder.
    public var masterVolume = 1.0
    /// The same for each channel.
    public var volumes: [Double]
    /// The channels that are heard. The others stay, silent.
    public var enabled: Set<Int>

    init(channels: Int) { (volumes, enabled) = (Array(repeating: 1, count: channels), Set(0..<channels)) }

    /// Fits it to sound with other channels. What was set for those that stay is kept.
    mutating func fit(_ channels: Int) {
        let known = volumes.count
        guard channels != known else { return }
        volumes = (0..<channels).map { $0 < known ? volumes[$0] : 1 }
        enabled = enabled.filter { $0 < channels }.union(min(known, channels)..<channels)
    }

    func apply(to sound: CaptureSound) -> CaptureSound {
        let gains = (0..<sound.channels).map { enabled.contains($0) ? Float(masterVolume * ($0 < volumes.count ? volumes[$0] : 1)) : 0 }
        guard gains.contains(where: { $0 != 1 }) else { return sound }
        var changed = sound
        for index in changed.samples.indices { changed.samples[index] *= gains[index % sound.channels] }
        return changed
    }
}
