import AVFoundationPrivate
import Foundation
import MediaCore
import PixelBuffers

/// What a program asks for sound to be.
struct SoundSettings {
    var codec: UInt32?, rate: Double?, channels: Int?, bitRate: Int?, layout = PCMLayout.float32
    init(_ settings: [String: Any]) {
        func number(_ key: String) -> NSNumber? { settings[key] as? NSNumber }
        codec = number(AVFormatIDKey)?.uint32Value
        rate = number(AVSampleRateKey)?.doubleValue
        channels = number(AVNumberOfChannelsKey)?.intValue
        bitRate = number(AVEncoderBitRateKey)?.intValue ?? number(AVEncoderBitRatePerChannelKey).map { $0.intValue * (number(AVNumberOfChannelsKey)?.intValue ?? 1) }
        let isFloat = number(AVLinearPCMIsFloatKey)?.boolValue
        guard isFloat != nil || number(AVLinearPCMBitDepthKey) != nil else { return }
        layout = PCMLayout(sampleType: isFloat ?? false ? .float : .signedInteger, bitsPerSample: number(AVLinearPCMBitDepthKey)?.intValue ?? (isFloat! ? 32 : 16),
                           isInterleaved: !(number(AVLinearPCMIsNonInterleaved)?.boolValue ?? false), isBigEndian: number(AVLinearPCMIsBigEndianKey)?.boolValue ?? false)
    }
}

@objc(AVFXReading) final class Reading: NSObject {
    private let source: any SampleSource, kind: PictureKind?
    @objc private(set) var failed = false
    private init(_ source: any SampleSource, _ kind: PictureKind? = nil) { (self.source, self.kind) = (source, kind) }

    @objc(samplesOf:track:range:) static func samples(of film: Film, track: Int32, range: CMTimeRange) -> Reading? {
        switch film.origins[Int(track)] {
        case .movie(let movie): (try? CodedSamples(movie, track: Int(track), range: MediaTimeRange(range))).map { Reading($0) }
        case .edits(let track): Reading(track.samples(in: MediaTimeRange(range)))
        case nil: nil
        }
    }
    @objc(picturesOf:track:range:kind:width:height:) static func pictures(of film: Film, track: Int32, range: CMTimeRange, kind: UInt32, width: Int, height: Int) -> Reading? {
        guard let number = film.numbers[Int(track)], let wanted = PictureKind(kind) else { return nil }
        let size = width > 0 && height > 0 ? (width: width, height: height) : nil
        let format = size == nil ? nil : wanted.format
        return (try? Pictures(film.timeline, track: number, range: MediaTimeRange(range), format: format, size: size)).map { Reading($0, wanted) }
    }
    @objc(soundOf:tracks:ramps:range:settings:) static func sound(of film: Film, tracks: [NSNumber], ramps: [TrackRamps], range: CMTimeRange, settings: [String: Any]?) -> Reading? {
        let settings = SoundSettings(settings ?? [:])
        let chosen = zip(tracks, ramps).compactMap { track, ramps in film.numbers[track.intValue].map { (id: $0, volume: ramps.ramps) } }
        return (try? Sounds(film.timeline, tracks: chosen, range: MediaTimeRange(range), rate: settings.rate, channels: settings.channels, layout: settings.layout)).map { Reading($0) }
    }
    @objc func next() -> MovieSample? {
        do {
            guard var sample = try source.next() else { return nil }
            guard let kind, let picture = sample.image as? PixelBuffer else { return MovieSample(sample) }
            sample.timing.duration = .invalid
            return MovieSample(sample, picture: MoviePicture(try AVFoundationPrivate.Picture(picture, as: kind)))
        } catch {
            failed = true
            return nil
        }
    }
}

@objc(AVFXPictures) final class PictureSource: NSObject {
    private let finder: PictureFinder
    private init(_ finder: PictureFinder) { self.finder = finder }
    @objc(picturesOf:) static func pictures(of film: Film) -> PictureSource? { (try? PictureFinder(film.timeline)).map(PictureSource.init) }
    @objc var isEmpty: Bool { !finder.hasPictures }
    @objc var duration: CMTime { finder.duration.cm }
    @objc(pictureAt:kind:width:height:start:) func picture(at time: CMTime, kind: UInt32, width: Int, height: Int, start: UnsafeMutablePointer<CMTime>?) -> MoviePicture? {
        let wanted = kind == 0 ? .bgra : PictureKind(kind)
        guard let wanted, let found = try? finder.picture(at: MediaTime(time), format: wanted.format, size: width > 0 && height > 0 ? (width, height) : nil) else { return nil }
        start?.pointee = found.start.cm
        return (try? AVFoundationPrivate.Picture(found.picture, as: wanted)).map(MoviePicture.init)
    }
    /// When the last picture starts.
    @objc var end: CMTime { finder.time(-1, picturesFrom: finder.duration).cm }
    @objc(step:from:) func step(_ count: Int, from time: CMTime) -> CMTime { finder.time(count, picturesFrom: MediaTime(time)).cm }
    @objc(timeAfter:) func time(after time: CMTime) -> CMTime { (finder.nextTime(after: MediaTime(time)) ?? .invalid).cm }
}
