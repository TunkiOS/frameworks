import Foundation
import MediaCore

/// A named way to export a movie: the kind of file, and the most its picture and sound may be.
///
/// The sizes, rates and profiles are those AV Foundation's presets of the same names make on
/// macOS 27, which its public API shows. No picture is made larger, or sound of more
/// channels, than the movie has.
public struct MovieExportPreset: Sendable, Equatable {
    public struct Video: Sendable, Equatable {
        /// What the picture is scaled down to fit in, and never up.
        public let width: Int, height: Int
        /// Pictures a second, where a movie with more has some left out.
        public let maximumRate: Int?
        /// Bits a second for a picture of that size.
        public let bitRate: Int
        /// H.264's name for the features used, or nil for all the encoder has.
        let profile: String?
    }

    public struct Sound: Sendable, Equatable {
        public let bitRatePerChannel: Int
        public let maximumChannels: Int
        public let maximumSampleRate: Double
    }

    public let identifier: String
    /// A short name to show people.
    public let name: String
    /// The uniform types a file of it may have.
    public let fileTypes: [String]
    public let video: Video?
    public let sound: Sound
    let format: MovieFileFormat

    /// In the order they are listed in.
    public static let all = [
        phone("AppleM4VCellular", "Cellular Phone", Video(width: 400, height: 300, maximumRate: 10, bitRate: 245_000, profile: nil), 16000, sampleRate: 16000),
        phone("AppleM4V480pSD", "Standard Definition", Video(width: 640, height: 480, maximumRate: 30, bitRate: 2_400_000, profile: "main"), 64000),
        phone("AppleM4ViPod", "iPod", Video(width: 640, height: 480, maximumRate: 30, bitRate: 1_200_000, profile: "baseline"), 64000),
        phone("AppleM4VAppleTV", "Apple TV", Video(width: 960, height: 540, maximumRate: 30, bitRate: 5_000_000, profile: "main"), 128_000),
        phone("AppleM4VWiFi", "Wi-Fi", Video(width: 480, height: 360, maximumRate: 30, bitRate: 560_000, profile: "baseline"), 64000),
        phone("AppleM4V720pHD", "High Definition 720p", Video(width: 1280, height: 720, maximumRate: 30, bitRate: 8_000_000, profile: "main"), 64000),
        movie("QuickTimeMovie480p", "QuickTime Movie 480p", Video(width: 640, height: 480, maximumRate: nil, bitRate: 2_500_000, profile: nil)),
        movie("QuickTimeMovie720p", "QuickTime Movie 720p", Video(width: 1280, height: 720, maximumRate: nil, bitRate: 8_000_000, profile: nil)),
        movie("QuickTimeMovie1080p", "QuickTime Movie 1080p", Video(width: 1920, height: 1080, maximumRate: nil, bitRate: 20_000_000, profile: nil)),
        MovieExportPreset(
            identifier: "QTExportOptionsAppleM4A", name: "Audio Only", fileTypes: ["com.apple.m4a-audio"], video: nil,
            sound: Sound(bitRatePerChannel: 128_000, maximumChannels: 2, maximumSampleRate: 48000), format: MovieFileFormat(type: "M4A ")!
        ),
    ]

    private static func phone(_ identifier: String, _ name: String, _ video: Video, _ bitRate: Int, sampleRate: Double = 48000) -> MovieExportPreset {
        MovieExportPreset(
            identifier: "QTExportOptions" + identifier, name: name, fileTypes: ["com.apple.m4v-video"], video: video,
            sound: Sound(bitRatePerChannel: bitRate, maximumChannels: 2, maximumSampleRate: sampleRate), format: MovieFileFormat(type: "M4V ")!
        )
    }

    private static func movie(_ identifier: String, _ name: String, _ video: Video) -> MovieExportPreset {
        MovieExportPreset(
            identifier: "QTExportOptions" + identifier, name: name, fileTypes: ["com.apple.quicktime-movie"], video: video,
            sound: Sound(bitRatePerChannel: 128_000, maximumChannels: 6, maximumSampleRate: 48000), format: .quickTime
        )
    }

    public static func named(_ identifier: String) -> MovieExportPreset? { all.first { $0.identifier == identifier } }

    /// Whether a movie has anything to export this way: sound, or a picture where the file
    /// can have one.
    public func fits(_ movie: Movie) -> Bool {
        movie.tracks.contains { $0.isEnabled && !$0.isEmpty && ($0.isAudible || $0.isVideo && video != nil) }
    }

    /// What it makes, for people to read.
    public var summary: String {
        var parts: [String] = []
        if let video {
            let size = String(format: NSLocalizedString("up to %@", comment: "The largest size of an exported picture"), ExportText.size(video.width, video.height))
            parts.append(["H.264", size, ExportText.bitRate(video.bitRate)].joined(separator: ", "))
        }
        let channels = min(sound.maximumChannels, 2)
        parts.append(["AAC", ExportText.channels(channels), ExportText.bitRate(sound.bitRatePerChannel * channels)].joined(separator: ", "))
        return parts.joined(separator: "; ")
    }
}

/// What a preset makes of one movie.
struct MovieExportPlan: Equatable {
    struct Picture: Equatable {
        var width: Int, height: Int, bitRate: Int
    }

    struct Sound: Equatable {
        var sampleRate: Double, channels: Int, bitRate: Int
    }

    var picture: Picture?
    var sound: Sound?

    init(_ preset: MovieExportPreset, for movie: Movie) {
        let used = movie.tracks.filter { $0.isEnabled && !$0.isEmpty }
        if let video = preset.video, used.contains(where: \.isVideo), !movie.naturalSize.isEmpty {
            let natural = movie.naturalSize
            let scale = min(1, Double(video.width) / natural.width, Double(video.height) / natural.height)
            // The nearest multiple of four, as AV Foundation has it, whose encoders need one.
            func whole(_ length: Double) -> Int { max(Int((length * scale / 4).rounded()) * 4, 16) }
            let (width, height) = (whole(natural.width), whole(natural.height))
            picture = Picture(width: width, height: height, bitRate: min(video.bitRate, max(width * height * 9, 64000)))
        }
        if let format = used.first(where: { $0.sound != nil })?.sound {
            let limits = preset.sound
            // One of the rates AAC has: the lowest that keeps all the movie's sound has.
            let rates: [Double] = [8000, 11025, 12000, 16000, 22050, 24000, 32000, 44100, 48000].filter { $0 <= limits.maximumSampleRate }
            let rate = rates.first { $0 >= format.sampleRate } ?? limits.maximumSampleRate
            let channels = min(max(format.channels, 1), limits.maximumChannels)
            sound = Sound(sampleRate: rate, channels: channels, bitRate: min(limits.bitRatePerChannel, Int(rate * 3)) * channels)
        }
    }

    /// What the file has, for people to read.
    var summary: String {
        var parts: [String] = []
        if let picture { parts.append(["H.264", ExportText.size(picture.width, picture.height), ExportText.bitRate(picture.bitRate)].joined(separator: ", ")) }
        if let sound {
            parts.append(["AAC", ExportText.channels(sound.channels), "\(ExportText.number(sound.sampleRate / 1000)) kHz", ExportText.bitRate(sound.bitRate)]
                .joined(separator: ", "))
        }
        return parts.joined(separator: "; ")
    }
}

/// How sizes and rates are written for people.
enum ExportText {
    static func size(_ width: Int, _ height: Int) -> String { "\(width) \u{D7} \(height)" }

    static func number(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 1
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    static func bitRate(_ rate: Int) -> String {
        rate >= 1_000_000 ? "\(number(Double(rate) / 1_000_000)) Mbit/s" : "\(number((Double(rate) / 1000).rounded())) kbit/s"
    }

    static func channels(_ count: Int) -> String {
        switch count {
        case 1: NSLocalizedString("mono", comment: "Sound with one channel")
        case 2: NSLocalizedString("stereo", comment: "Sound with two channels")
        default: String(format: NSLocalizedString("%d channels", comment: "The number of a sound's channels"), count)
        }
    }
}
