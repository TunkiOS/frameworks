import AudioCodec
import Foundation
import MediaCore
import MediaFiles
import MediaPlayback
import PixelBuffers
import VideoCodec

/// Some of a file's tracks, written a little at a time so that they go in side by side.
protocol MovieWriterPart: AnyObject {
    /// How much of it is written, from 0 to 1.
    var progress: Double { get }
    /// Writes a little more. False once there is no more.
    func writeNext() throws -> Bool
}

extension TimelineExporter: MovieWriterPart {}

/// A track of pictures, each encoded anew at one size.
final class PictureEncoding: MovieWriterPart {
    struct Settings {
        var codec: CodecType
        var width: Int, height: Int
        var pixelFormat = PixelFormat.i420
        var color: ColorInfo
        var pixelAspect = (horizontal: 1, vertical: 1)
        var bitRate: Int?
        var profile: String?
        /// The most pictures a second.
        var maximumRate: Int?
    }

    /// Whole for the usual rates of pictures.
    private static let scale: Int32 = 90000

    private let writer: MediaWriter
    private let track: Int
    private let encoder: VideoEncoder
    private let converter: PixelConverter
    private let blank: PixelBuffer
    private let end: MediaTime
    private let step: MediaTime?
    private let picture: (MediaTime) throws -> PixelBuffer?
    private let change: (MediaTime) throws -> MediaTime?
    /// When the next picture shows; nil after the last.
    private var time: MediaTime? = .zero
    /// When each picture given to the encoder shows and for how long.
    private var shown: [(start: Int64, length: Int64)] = []
    private(set) var progress = 0.0

    /// Adds the track. `picture` gives what shows at a time, or nil where nothing does, and
    /// `change` when something else does after it.
    init(
        _ writer: MediaWriter, _ settings: Settings, language: String? = nil, until end: MediaTime,
        picture: @escaping (MediaTime) throws -> PixelBuffer?, change: @escaping (MediaTime) throws -> MediaTime?
    ) throws {
        (self.writer, self.end, self.picture, self.change) = (writer, end, picture, change)
        step = settings.maximumRate.map { MediaTime(value: 1, timescale: Int32($0)) }
        // The encoder takes one unit of its time scale to be how long a picture shows, and
        // shares its bits out and says what a player must be able to do by that. So it is
        // given the pictures by number, at about as many a second as the first have, and
        // `shown` keeps their real times.
        var count = 0, last = MediaTime.zero
        while count < 60, let next = try change(last), next < end { (count, last) = (count + 1, next) }
        var rate = last > .zero ? Double(count) / last.seconds : 1 / max(end.seconds, 1)
        if let most = settings.maximumRate { rate = min(rate, Double(most)) }
        encoder = try VideoEncoder(settings: .init(
            codec: settings.codec, width: settings.width, height: settings.height, pixelFormat: settings.pixelFormat,
            timescale: Int32(min(max(rate - 0.01, 1), 1000).rounded(.up)), color: settings.color, bitRate: settings.bitRate, profile: settings.profile
        ))
        converter = try PixelConverter(to: settings.pixelFormat)
        blank = PixelBuffer(width: settings.width, height: settings.height, format: .bgra8, color: .sRGB)
        blank.withMutablePlane(0) { _ = $0.initializeMemory(as: UInt8.self, repeating: 0) }
        var format = encoder.format
        format.pixelAspectRatio = settings.pixelAspect
        track = try writer.addTrack(.video(format), timescale: Self.scale, options: .init(language: language, disposition: .default))
    }

    func writeNext() throws -> Bool {
        guard let time else { return false }
        var next = try change(time)
        if let step, let change = next, change < time + step { next = time + step }
        if let found = next, found >= end { next = nil }
        self.time = next
        progress = next.map { min($0.seconds / end.seconds, 1) } ?? 1
        let (start, until) = (units(time), units(next ?? end))
        if start < until {
            shown.append((start, until - start))
            // In the color the track is said to have, whatever a source's range is.
            let pixels = PixelBuffer(width: blank.width, height: blank.height, format: converter.format, color: encoder.settings.color)
            try converter.convert(try picture(time) ?? blank, into: pixels)
            try write(try encoder.encode(pixels, presentationTime: MediaTime(value: Int64(shown.count - 1), timescale: encoder.settings.timescale)))
        }
        if next == nil { try write(try encoder.finish()) }
        return next != nil
    }

    private func units(_ time: MediaTime) -> Int64 { time.converted(to: Self.scale).value }

    private func write(_ samples: [SampleBuffer]) throws {
        for var sample in samples {
            // Not reordered, so each is decoded when it shows.
            let (start, length) = shown[Int(sample.presentationTime.value)]
            let time = MediaTime(value: start, timescale: Self.scale)
            sample.timing = SampleTiming(presentationTime: time, decodeTime: time, duration: MediaTime(value: length, timescale: Self.scale))
            try writer.write(sample, to: track)
        }
    }
}

/// A track of sound: all that a timeline has, mixed and encoded as AAC.
final class SoundEncoding: MovieWriterPart {
    private let writer: MediaWriter
    private let track: Int
    private let reader: TimelineReader
    private let encoder: AudioEncoder
    private let scale: Int32
    private let end: MediaTime
    private var frame: Int64 = 0
    private(set) var progress = 0.0

    init(_ writer: MediaWriter, _ timeline: MediaTimeline, sampleRate: Double, channels: Int, bitRate: Int) throws {
        self.writer = writer
        let layout = ChannelLayout.standard(channelCount: channels)
        reader = try TimelineReader(timeline, options: .init(sampleRate: sampleRate, channelLayout: layout))
        encoder = try AudioEncoder(settings: .init(codec: .aac, sampleRate: sampleRate, channelLayout: layout, bitRate: bitRate))
        (scale, end) = (Int32(sampleRate), timeline.duration)
        track = try writer.addTrack(.audio(encoder.format), timescale: scale, options: .init(disposition: .default))
    }

    func writeNext() throws -> Bool {
        guard let sound = try reader.sound(from: MediaTime(value: frame, timescale: scale), frameCount: 4096) else {
            guard progress < 1 || frame == 0 else { return false }
            progress = 1
            try write(try encoder.finish())
            return false
        }
        frame += Int64(sound.sampleCount)
        progress = min(Double(frame) / Double(scale) / end.seconds, 0.999)
        try write(try encoder.encode(sound))
        return true
    }

    /// Packets, without the silence that fills the last after the sound's end.
    private func write(_ packets: [SampleBuffer]) throws {
        for var packet in packets where packet.presentationTime < end {
            if packet.duration.isNumeric, packet.presentationTime + packet.duration > end {
                packet.timing.duration = (end - packet.presentationTime).converted(to: scale, rounding: .towardPositiveInfinity)
            }
            try writer.write(packet, to: track)
        }
    }
}
