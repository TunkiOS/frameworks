import AVFoundationPrivate
import Foundation
import MediaCore

@objc(AVFXMaker) final class FileMaker: NSObject {
    private let maker: MovieMaker, lock = MovieLock(), path: String
    private var plans: [TrackPlan] = []
    private init(_ maker: MovieMaker, _ path: String) { (self.maker, self.path) = (maker, path) }

    @objc(canWrite:) static func canWrite(_ type: String) -> Bool { FileKind.container(type) != nil }
    @objc static var types: [String] { FileKind.all }
    @objc(isSound:) static func isSound(_ type: String) -> Bool { FileKind.isSound(type) }

    @objc(open:type:metadata:inputs:) static func open(_ path: String, type: String, metadata: [AVMetadataItem], inputs: [AVAssetWriterInput]) -> FileMaker? {
        guard let container = FileKind.container(type), let maker = try? MovieMaker(path: path, container: container, metadata: metadata.compactMap(MetadataEntry.init)) else { return nil }
        let made = FileMaker(maker, path)
        for input in inputs {
            let plan = TrackPlan(input)
            made.plans.append(plan)
            _ = maker.add(plan)
        }
        return made
    }
    @objc(beginAt:) func begin(at time: CMTime) { lock.hold { maker.begin(at: MediaTime(time)) } }
    @objc(endAt:) func end(at time: CMTime) { lock.hold { maker.end(at: MediaTime(time)) } }
    @objc(isReady:) func isReady(_ track: Int) -> Bool { lock.hold { maker.isReady(track) } }
    @objc(picture:at:to:) func append(_ picture: MoviePicture, at time: CMTime, to track: Int) -> Bool {
        lock.hold { (try? maker.append(picture: picture.value.buffer, at: MediaTime(time), to: track)) != nil }
    }
    @objc(sample:to:) func append(_ sample: MovieSample, to track: Int) -> Bool {
        lock.hold {
            guard case .sound = plans[track].encoding else { return (try? maker.append(coded: sample.value, to: track)) != nil }
            guard case .audio(let format)? = sample.value.format, let layout = format.pcm, let data = sample.value.data else { return false }
            let samples = data.withUnsafeBytes { unpacked($0, channels: format.channelCount, as: layout) }
            return (try? maker.append(sound: samples, rate: format.sampleRate, channels: format.channelCount, at: sample.value.presentationTime, to: track)) != nil
        }
    }
    @objc(finish:) func finish(_ track: Int) { lock.hold { try? maker.finish(track) } }
    @objc func finish() -> Bool {
        lock.hold {
            guard (try? maker.finish()) != nil else { return false }
            // A file that got nothing is there all the same.
            return !maker.isEmpty || FileManager.default.fileExists(atPath: path) || FileManager.default.createFile(atPath: path, contents: nil)
        }
    }
}
extension TrackPlan {
    /// What an input of a writer asks for.
    init(_ input: AVAssetWriterInput) {
        let settings = input.outputSettings
        if input.mediaType == .video, let settings, let codec = settings[AVVideoCodecKey] as? String, let width = settings[AVVideoWidthKey] as? NSNumber,
           let height = settings[AVVideoHeightKey] as? NSNumber {
            let more = settings[AVVideoCompressionPropertiesKey] as? [String: Any] ?? [:]
            func number(_ key: String) -> NSNumber? { more[key] as? NSNumber }
            let level = (more[AVVideoProfileLevelKey] as? String)?.lowercased() ?? ""
            self.init(.pictures(codec: CodecType(rawValue: FourCharacterCode(codec)), width: width.intValue, height: height.intValue, bitRate: number(AVVideoAverageBitRateKey)?.intValue,
                                keyframeInterval: number(AVVideoMaxKeyFrameIntervalKey)?.intValue, frameRate: number(AVVideoExpectedSourceFrameRateKey)?.doubleValue,
                                profile: ["baseline", "main", "high"].first(where: level.contains)))
        } else if input.mediaType == .audio, let settings {
            let wanted = SoundSettings(settings), code = wanted.codec ?? 0
            var layout = wanted.layout
            // Files have the channels of a frame together.
            layout.isInterleaved = true
            self.init(.sound(codec: code == FourCharacterCode("aac ").rawValue ? .aac : CodecType(rawValue: FourCharacterCode(rawValue: code)),
                             rate: wanted.rate ?? 44100, channels: wanted.channels ?? 2, bitRate: wanted.bitRate, layout: layout))
        } else {
            self.init(.asGiven)
        }
        language = input.extendedLanguageTag.map { Languages.code($0) } ?? input.languageCode
        let turn = input.transform
        if !turn.isIdentity { matrix = DisplayMatrix(a: turn.a, b: turn.b, c: turn.c, d: turn.d, x: turn.tx, y: turn.ty) }
        if input.mediaType == .audio { volume = Double(input.preferredVolume) }
        (isEnabled, timescale) = (input.marksOutputTrackAsEnabled, input.mediaTimeScale)
        metadata = input.metadata.compactMap(MetadataEntry.init)
    }
}

@objc(AVFXExport) final class ExportRun: NSObject {
    private let plan: ExportPlan, export = Export()
    private init(_ plan: ExportPlan) { self.plan = plan }
    @objc static var presets: [String] { ExportPlan.names }
    @objc(preset:) static func preset(_ name: String) -> ExportRun? { ExportPlan(preset: name).map(ExportRun.init) }
    @objc var types: [String] { plan.types }
    @objc var hasPictures: Bool { plan.pictures != .none }
    @objc var needsAlpha: Bool { plan.needsAlpha }
    @objc var progress: Double { export.progress }
    @objc func cancel() { export.cancel() }
    @objc(run:range:tracks:ramps:metadata:to:type:)
    func run(_ film: Film, range: CMTimeRange, tracks: [NSNumber], ramps: [TrackRamps], metadata: [AVMetadataItem], to path: String, type: String) -> Bool {
        guard let container = FileKind.container(type) else { return false }
        var volumes: [Int: VolumeRamps] = [:]
        for (track, ramps) in zip(tracks, ramps) where !ramps.isEmpty { if let number = film.numbers[track.intValue] { volumes[number] = ramps.ramps } }
        return (try? export.run(film.timeline, range: MediaTimeRange(range), plan: plan, metadata: metadata.compactMap(MetadataEntry.init), volumes: volumes, to: path, container: container)) ?? false
    }
}
