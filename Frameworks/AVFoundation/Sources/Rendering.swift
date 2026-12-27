import AVFoundationPrivate
import Foundation
import MediaCore

/// The sound of an audio renderer, which a clock says when to play.
@objc(AVFXHeard) final class HeardSound: NSObject, @unchecked Sendable {
    private let sound: TimedSound, shape: SoundShape?
    private var stream: SoundStream?

    override init() {
        shape = Loudspeaker.shape
        sound = TimedSound(rate: shape?.rate ?? 48000, channels: shape?.channels ?? 2)
        super.init()
    }
    @objc(add:) func add(_ sample: MovieSample) -> Bool { (try? sound.enqueue(sample.value)) != nil }
    @objc func flush() { sound.flush() }
    @objc(flushFrom:) func flush(from time: CMTime) { sound.flush(from: MediaTime(time)) }
    @objc var volume: Float {
        get { sound.volume }
        set { sound.volume = newValue }
    }
    @objc(lengthAfter:) func length(after time: CMTime) -> Double { sound.length(after: MediaTime(time)) }

    /// Begins to play by a clock, which gives its time and its rate, or ends for nil.
    @objc(follow:) func follow(_ clock: ((UnsafeMutablePointer<Double>) -> CMTime)?) {
        stream?.stop()
        stream = nil
        guard let clock, let shape else { return }
        let sound = sound
        stream = SoundStream(shape) { frames in
            var rate = 0.0
            let time = clock(&rate)
            return sound.take(frames, at: MediaTime(time), speed: rate)
        }
    }
}

/// The pictures of a video renderer.
@objc(AVFXSeen) final class SeenPictures: NSObject {
    private let pictures = TimedPictures()
    @objc(add:atOnce:) func add(_ sample: MovieSample, atOnce: Bool) -> Bool {
        var value = sample.value
        if let picture = sample.picture { value.content = .image(picture.value.buffer) }
        return (try? pictures.enqueue(value, atOnce: atOnce)) != nil
    }
    @objc(show:at:) func show(_ picture: MoviePicture, at time: CMTime) {
        try? pictures.enqueue(SampleBuffer(content: .image(picture.value.buffer), format: nil, timing: SampleTiming(presentationTime: MediaTime(time)), sampleCount: 1, sampleSizes: [], flags: .sync),
                              atOnce: !time.isNumeric)
    }
    @objc func flush() { pictures.flush() }
    @objc var count: Int { pictures.count }
    @objc var total: Int { pictures.numbers.total }
    @objc var late: Int { pictures.numbers.late }
    @objc(pictureAt:) func picture(at time: CMTime) -> MoviePicture? {
        pictures.picture(at: MediaTime(time)).flatMap { try? AVFoundationPrivate.Picture($0, as: .bgra) }.map { MoviePicture($0) }
    }
}
