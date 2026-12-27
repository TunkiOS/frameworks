import AVFoundationPrivate
import Foundation
import MediaCore

/// Plays some tracks of an asset, on a queue of its own.
@objc(AVFXPlay) final class PlayCore: NSObject, @unchecked Sendable {
    private let work = DispatchQueue(label: "AVPlayer", qos: .userInitiated)
    private let playback: Playback, sound: SoundQueue?, shape: SoundShape?
    private var stream: SoundStream?, timer: DispatchSourceTimer?
    private let handler: (Int) -> Void

    private init(_ playback: Playback, _ sound: SoundQueue?, _ shape: SoundShape?, _ handler: @escaping (Int) -> Void) {
        (self.playback, self.sound, self.shape, self.handler) = (playback, sound, shape, handler)
    }
    /// The handler gets the number of what happened, on the queue: one for another picture, two for the end, three for a failure.
    @objc(play:tracks:hasSound:handler:) static func play(_ film: Film, tracks: [NSNumber], hasSound: Bool, handler: @escaping (Int) -> Void) -> PlayCore? {
        let active = Set(tracks.compactMap { film.numbers[$0.intValue] })
        var timeline = film.timeline
        for id in timeline.tracks.map(\.id) { timeline[track: id]?.isEnabled = active.contains(id) }
        let shape = hasSound ? Loudspeaker.shape : nil, sound = shape.map { SoundQueue(rate: $0.rate, channels: $0.channels) }
        guard let playback = try? Playback(timeline, to: sound) else { return nil }
        return PlayCore(playback, sound, shape, handler)
    }
    @objc var time: CMTime { playback.currentTime.cm }
    @objc var picture: MoviePicture? { playback.picture.flatMap { try? AVFoundationPrivate.Picture($0, as: .bgra) }.map(MoviePicture.init) }
    /// When the picture that is showing starts. Invalid where none is.
    @objc var pictureTime: CMTime { (playback.pictureTime ?? .invalid).cm }

    @objc(setVolume:ramps:) func setVolume(_ volume: Float, ramps: TrackRamps?) { playback.setVolume(volume, ramps: ramps?.ramps ?? VolumeRamps()) }
    @objc(setKeepsPitch:) func setKeepsPitch(_ keeps: Bool) { work.async { self.playback.setKeepsPitch(keeps) } }
    @objc(stopAt:orAt:) func stop(at end: CMTime, orAt start: CMTime) { playback.setStops(forward: MediaTime(end), backward: MediaTime(start)) }

    @objc(run:) func run(_ rate: Double) {
        if rate != 0, stream == nil, let shape, let sound { stream = SoundStream(shape) { sound.take($0) } }
        playback.play(rate: rate)
        work.async { [self] in
            timer?.cancel()
            timer = nil
            guard rate != 0 else { return }
            let timer = DispatchSource.makeTimerSource(queue: work)
            timer.schedule(deadline: .now(), repeating: .milliseconds(8), leeway: .milliseconds(1))
            timer.setEventHandler { [weak self] in self?.update() }
            self.timer = timer
            timer.resume()
        }
    }
    private func update() {
        switch playback.update() {
        case .none: break
        case .picture: handler(1)
        case .ended:
            timer?.cancel()
            timer = nil
            handler(2)
        case .failed:
            timer?.cancel()
            timer = nil
            handler(3)
        }
    }
    /// Goes to a time, and calls back on the queue when the picture there is known.
    @objc(seek:done:) func seek(_ time: CMTime, done: @escaping () -> Void) {
        work.async { [self] in
            playback.seek(to: MediaTime(time), toleranceBefore: .zero)
            // Where nothing runs, nobody else would look for the picture.
            if timer == nil {
                for _ in 0..<8 {
                    let event = playback.update()
                    if event == .picture { handler(1) } else if event == .failed { handler(3) }
                    if event != .none { break }
                }
            }
            done()
        }
    }
    @objc func close() {
        playback.play(rate: 0)
        work.async { [self] in
            timer?.cancel()
            timer = nil
        }
        stream?.stop()
        stream = nil
    }
}
