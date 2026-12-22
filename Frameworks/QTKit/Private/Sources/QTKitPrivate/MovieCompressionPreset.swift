import Foundation

/// A named way to compress the pictures or the sound of a recording.
///
/// Apple's documentation of `QTCompressionOptions` and its Technical Q&A 1586 list the names
/// and say what each stands for: https://developer.apple.com/library/archive/qa/qa1586/
public struct MovieCompressionPreset: Sendable, Equatable {
    public let identifier: String
    /// The four characters of the media's type.
    public let mediaType: String
    public let name: String
    public let codec: String
    /// The largest picture, or nil for the source's size.
    public let width: Int?, height: Int?
    public let bitRatePerChannel: Int?

    private init(_ identifier: String, _ name: String, _ codec: String, size: (Int, Int)? = nil) {
        (self.identifier, mediaType, self.name, self.codec) = ("QTCompressionOptions" + identifier, "vide", name, codec)
        (width, height, bitRatePerChannel) = (size?.0, size?.1, nil)
    }

    private init(sound identifier: String, _ name: String, _ codec: String, bitRatePerChannel: Int? = nil) {
        (self.identifier, mediaType, self.name, self.codec) = ("QTCompressionOptions" + identifier, "soun", name, codec)
        (width, height, self.bitRatePerChannel) = (nil, nil, bitRatePerChannel)
    }

    /// Those there are for a 64-bit program. The documentation says the Apple Intermediate
    /// Codec and MPEG-4 ones aren't available to it.
    public static let all = [
        MovieCompressionPreset("LosslessAnimationVideo", "Animation", "Animation"),
        MovieCompressionPreset("JPEGVideo", "Photo - JPEG", "JPEG"),
        MovieCompressionPreset("120SizeH264Video", "H.264 (120 lines)", "H.264", size: (160, 120)),
        MovieCompressionPreset("240SizeH264Video", "H.264 (240 lines)", "H.264", size: (320, 240)),
        MovieCompressionPreset("SD480SizeH264Video", "H.264 (480 lines)", "H.264", size: (720, 480)),
        MovieCompressionPreset(sound: "LosslessALACAudio", "Apple Lossless", "Apple Lossless"),
        MovieCompressionPreset(sound: "HighQualityAACAudio", "AAC, High Quality", "AAC", bitRatePerChannel: 64000),
        MovieCompressionPreset(sound: "VoiceQualityAACAudio", "AAC, Voice Quality", "AAC", bitRatePerChannel: 32000),
    ]

    public static func named(_ identifier: String) -> MovieCompressionPreset? { all.first { $0.identifier == identifier } }

    public static func identifiers(for mediaType: String) -> [String] { all.filter { $0.mediaType == mediaType }.map(\.identifier) }

    /// What it does, for people to read.
    public var summary: String {
        if let width, let height {
            let size = String(format: NSLocalizedString("up to %@", comment: "The largest size of an exported picture"), ExportText.size(width, height))
            return "\(codec), \(size)"
        }
        guard let bitRatePerChannel else { return codec }
        return "\(codec), " + String(format: NSLocalizedString("%@ per channel", comment: "A sound's bit rate"), ExportText.bitRate(bitRatePerChannel))
    }
}
