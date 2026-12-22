import MediaCore
import PixelBuffers

/// The kinds of media a device gives, by QuickTime's four characters for them.
public enum CaptureMedia: String, Sendable {
    case video = "vide"
    case sound = "soun"
}

/// What the samples of a stream look like.
public enum CaptureFormat: Hashable, Sendable {
    /// Pictures of a size, whose pixels are laid out as Core Video's four characters say.
    case pictures(width: Int, height: Int, pixels: String)
    /// Linear PCM. It is 32-bit floating point with the channels side by side, whatever the
    /// device has.
    case sound(rate: Int, channels: Int)

    public var media: CaptureMedia {
        switch self {
        case .pictures: .video
        case .sound: .sound
        }
    }
}

/// A picture a device took. Its pixels stay where the device has them until they are needed.
public struct CapturePicture: @unchecked Sendable {
    public var width: Int
    public var height: Int
    /// The four characters of its pixels' layout.
    public var pixels: String
    /// What its numbers mean.
    public var color: ColorInfo
    /// What the system has it as, a `CVPixelBuffer`; nil where there is none.
    public var native: AnyObject?
    let buffer: () throws -> PixelBuffer

    public init(width: Int, height: Int, pixels: String, color: ColorInfo = .sRGB, native: AnyObject? = nil, buffer: @escaping () throws -> PixelBuffer) {
        (self.width, self.height, self.pixels, self.color, self.native, self.buffer) = (width, height, pixels, color, native, buffer)
    }
}

/// Sound a device heard: 32-bit samples from -1 to 1, the channels side by side.
public struct CaptureSound: Sendable, Equatable {
    public var rate: Int
    public var channels: Int
    public var samples: [Float]

    public init(rate: Int, channels: Int, samples: [Float]) {
        (self.rate, self.channels, self.samples) = (rate, channels, samples)
    }

    public var frames: Int { channels > 0 ? samples.count / channels : 0 }
    public var duration: MediaTime { MediaTime(value: Int64(frames), timescale: Int32(clamping: rate)) }

    /// Some of its frames.
    func part(_ range: Range<Int>) -> CaptureSound {
        CaptureSound(rate: rate, channels: channels, samples: Array(samples[range.lowerBound * channels..<range.upperBound * channels]))
    }
}

/// One picture, or some sound, and when it was captured. All the devices of a session count
/// time by the same clock.
public struct CaptureSample: Sendable {
    public enum Content: Sendable {
        case picture(CapturePicture)
        case sound(CaptureSound)
    }

    public var content: Content
    public var time: MediaTime
    /// How long it lasts. A picture whose device doesn't say lasts a thirtieth of a second.
    public var duration: MediaTime
    /// Whether something was lost just before it.
    public var followsLoss: Bool

    public init(_ picture: CapturePicture, at time: MediaTime, for duration: MediaTime = .invalid, followsLoss: Bool = false) {
        (content, self.time, self.followsLoss) = (.picture(picture), time, followsLoss)
        self.duration = duration.isNumeric && duration > .zero ? duration : MediaTime(value: 1, timescale: 30)
    }

    public init(_ sound: CaptureSound, at time: MediaTime, followsLoss: Bool = false) {
        (content, self.time, duration, self.followsLoss) = (.sound(sound), time, sound.duration, followsLoss)
    }

    public var end: MediaTime { time + duration }

    public var format: CaptureFormat {
        switch content {
        case .picture(let picture): .pictures(width: picture.width, height: picture.height, pixels: picture.pixels)
        case .sound(let sound): .sound(rate: sound.rate, channels: sound.channels)
        }
    }
}
