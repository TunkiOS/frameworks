import Foundation
import MediaCore
import MediaPlayback
import Testing
@testable import QTKitPrivate

/// A clock that tells the time it is told.
final class SetClock: HostClock {
    var now = MediaTime.zero
    func advance(_ seconds: Double) { now += MediaTime(seconds: seconds, timescale: 90000) }
}

/// Plays sound by a clock, and remembers what it was told.
private final class HeardOutput: AudioOutput {
    let clock: SetClock
    var opened: AudioFormat?
    private(set) var queued = MediaTime.zero
    private var last = MediaTime.zero
    var gain = 1.0
    init(_ clock: SetClock) { self.clock = clock }
    func open(_ format: AudioFormat) { opened = format }
    private func settle() {
        if !isPaused { queued = max(.zero, queued - (clock.now - last)) }
        last = clock.now
    }
    func enqueue(_ pcm: SampleBuffer) {
        settle()
        queued += MediaTime(value: Int64(pcm.sampleCount), timescale: Int32(opened!.sampleRate))
    }
    var queuedDuration: MediaTime { settle(); return queued }
    var isPaused = true { willSet { settle() } }
    func flush() { settle(); queued = .zero }
}

@Suite struct MoviePlaybackTests {
    private let clock = SetClock()

    private func movie(sound: Bool = false) throws -> Movie {
        let movie = try sound ? Sample.both() : Sample.pictures()
        movie.clock = clock
        movie.makeOutput = { nil }
        return movie
    }

    /// Plays on for so long, a thirtieth of a second at a time.
    private func run(_ movie: Movie, _ seconds: Double) {
        for _ in 0..<Int((seconds * 30).rounded()) {
            clock.advance(1.0 / 30)
            movie.task()
        }
    }

    private func near(_ time: MovieTime, _ seconds: Double) -> Bool { abs((time.seconds ?? -99) - seconds) < 0.05 }

    @Test func playsToTheEnd() throws {
        let movie = try movie()
        var events: [Movie.Event] = []
        movie.addObserver { if $0 != .pictureChanged { events.append($0) } }
        movie.play()
        #expect(movie.rate == 1 && movie.isTasking && events == [.rateChanged])
        run(movie, 1.5)
        #expect(near(movie.currentTime, 1.5) && events == [.rateChanged])
        #expect(try movie.currentPicture().isNear(Sample.green))
        run(movie, 2)
        #expect(movie.rate == 0 && !movie.isTasking && movie.currentTime == movie.duration && events == [.rateChanged, .rateChanged, .ended])
        // From the end it starts over.
        movie.play()
        run(movie, 0.5)
        #expect(near(movie.currentTime, 0.5))
        movie.stop()
        let time = movie.currentTime
        run(movie, 1)
        #expect(movie.currentTime == time)
    }

    @Test func rates() throws {
        let movie = try movie()
        movie.preferredRate = 2
        movie.play()
        run(movie, 0.5)
        #expect(movie.rate == 2 && near(movie.currentTime, 1))
        movie.rate = 0.5
        run(movie, 1)
        #expect(near(movie.currentTime, 1.5))
        movie.rate = -1
        run(movie, 1)
        #expect(near(movie.currentTime, 0.5))
        run(movie, 1)
        #expect(movie.rate == 0 && movie.currentTime == .zero)
        movie.rate = 1000
        #expect(movie.rate == 32)
        movie.rate = .nan
        #expect(movie.rate == 32)
        movie.rate = 0
        let empty = Movie()
        empty.play()
        #expect(empty.rate == 0)
    }

    @Test func loops() throws {
        let movie = try movie()
        var ended = false
        movie.addObserver { if $0 == .ended { ended = true } }
        movie.looping = .loops
        movie.play()
        run(movie, 3.5)
        #expect(movie.rate == 1 && near(movie.currentTime, 0.5) && !ended)
        movie.looping = .loopsBackAndForth
        run(movie, 3)
        #expect(movie.rate == -1 && near(movie.currentTime, 2.5))
        run(movie, 3)
        #expect(movie.rate == 1 && near(movie.currentTime, 0.5) && !ended)
    }

    @Test func selectionOnly() throws {
        let movie = try movie()
        movie.selection = Sample.range(1, 1)
        movie.playsSelectionOnly = true
        movie.play()
        #expect(near(movie.currentTime, 1))
        run(movie, 0.5)
        #expect(near(movie.currentTime, 1.5) && movie.rate == 1)
        run(movie, 1)
        #expect(movie.rate == 0 && movie.currentTime == Sample.seconds(2))
        movie.selection = Sample.range(0, 0)
        movie.currentTime = Sample.seconds(2)
        movie.play()
        run(movie, 0.5)
        #expect(near(movie.currentTime, 2.5))
    }

    @Test func preview() throws {
        let movie = try movie()
        movie.previewRange = Sample.range(2, 0.5)
        movie.isInPreviewMode = true
        movie.play()
        run(movie, 0.25)
        #expect(near(movie.currentTime, 2.25))
        run(movie, 0.5)
        #expect(movie.currentTime == Sample.seconds(2.5) && movie.rate == 0)
    }

    @Test func places() throws {
        let movie = try movie()
        movie.selection = Sample.range(1, 1)
        movie.posterTime = Sample.seconds(1.5)
        var visited: [Double] = []
        for _ in 0..<4 { movie.goToSelectionPoint(forward: true); visited.append(movie.currentTime.seconds!) }
        #expect(visited == [1, 2, 3, 3])
        movie.goToSelectionPoint(forward: false)
        #expect(movie.currentTime == Sample.seconds(2))
        movie.goToPoster()
        #expect(movie.currentTime == Sample.seconds(1.5))
        movie.play()
        movie.goToStart()
        #expect(movie.rate == 1 && movie.currentTime == .zero)
        movie.goToEnd()
        #expect(movie.rate == 0 && movie.currentTime == movie.duration)
        movie.currentTime = Sample.seconds(-5)
        #expect(movie.currentTime == .zero)
        movie.currentTime = .indefinite
        #expect(movie.currentTime == movie.duration)
    }

    @Test func steps() throws {
        let movie = try movie()
        movie.play()
        movie.step(forward: true)
        #expect(movie.rate == 0 && movie.currentTime == Sample.seconds(1))
        movie.step(forward: true)
        movie.step(forward: true)
        #expect(movie.currentTime == Sample.seconds(2))
        movie.step(forward: false)
        #expect(movie.currentTime == Sample.seconds(1))
        movie.step(forward: false)
        movie.step(forward: false)
        #expect(movie.currentTime == .zero)
    }

    @Test func soundIsPlayed() throws {
        let movie = try movie(sound: true)
        let output = HeardOutput(clock)
        movie.makeOutput = { output }
        movie.volume = 0.5
        movie.play()
        run(movie, 1)
        #expect(output.opened?.sampleRate == 8000 && output.gain == 0.5 && near(movie.currentTime, 1))
        movie.isMuted = true
        #expect(output.gain == 0 && movie.volume == 0.5)
        movie.isMuted = false
        movie.volume = 7
        #expect(output.gain == 1 && movie.volume == 1)
        run(movie, 3)
        #expect(movie.rate == 0 && movie.currentTime == movie.duration)
    }

    /// The sound goes backward too, and its pitch with the rate unless it is to be kept.
    @Test func soundAtOtherRates() throws {
        let movie = try movie(sound: true)
        let output = HeardOutput(clock)
        movie.makeOutput = { output }
        #expect(!movie.preservesPitch)
        movie.rate = 2
        run(movie, 0.5)
        #expect(output.opened != nil && movie.player?.preservesPitch == false)
        // The output here has nothing to play for a thirtieth of a second at first.
        #expect(near(movie.currentTime, 1 - 2.0 / 30))
        movie.preservesPitch = true
        #expect(movie.player?.preservesPitch == true && movie.copy().preservesPitch && movie.rate == 2)
        run(movie, 0.5)
        #expect(near(movie.currentTime, 2 - 2.0 / 30))
        movie.currentTime = Sample.seconds(2)
        movie.rate = -1
        run(movie, 1)
        #expect(near(movie.currentTime, 1) && output.queuedDuration > .zero)
        run(movie, 1.5)
        #expect(movie.rate == 0 && movie.currentTime == .zero)
    }

    /// Without anything to play sound, a movie with sound still plays.
    @Test func noOutput() throws {
        struct Broken: Error {}
        final class BrokenOutput: AudioOutput {
            func open(_ format: AudioFormat) throws { throw Broken() }
            func enqueue(_ pcm: SampleBuffer) {}
            var queuedDuration: MediaTime { .zero }
            var isPaused = true
            var gain = 1.0
            func flush() {}
        }
        let movie = try movie(sound: true)
        movie.makeOutput = { BrokenOutput() }
        movie.play()
        run(movie, 1)
        #expect(near(movie.currentTime, 1))
    }

    /// An edit while it plays doesn't stop it.
    @Test func editsWhilePlaying() throws {
        let movie = try movie()
        movie.play()
        run(movie, 0.5)
        movie.delete(Sample.range(1, 1))
        #expect(movie.rate == 1)
        run(movie, 1)
        #expect(near(movie.currentTime, 1.5))
        #expect(try movie.currentPicture().isNear(Sample.blue))
        movie.delete(movie.whole)
        #expect(movie.rate == 0 && movie.duration == .zero)
    }

    /// However late it is asked to go on, each picture is shown, and then the movie is late.
    @Test(arguments: [1.0, 2, -1]) func everyPicture(_ rate: Double) throws {
        let movie = try movie(sound: true)
        let output = HeardOutput(clock)
        movie.makeOutput = { output }
        movie.playsEveryPicture = true
        movie.currentTime = rate > 0 ? .zero : movie.duration
        var shown = [rate > 0 ? "red" : "blue"]
        movie.addObserver { [unowned movie] event in
            guard event == .pictureChanged, movie.rate != 0, let picture = movie.shownPicture() else { return }
            let name = picture.isNear(Sample.red) ? "red" : picture.isNear(Sample.green) ? "green" : "blue"
            if shown.last != name { shown.append(name) }
        }
        movie.rate = rate
        for _ in 0..<10 where movie.rate != 0 {
            clock.advance(5)
            movie.task()
        }
        #expect(shown == (rate > 0 ? ["red", "green", "blue"] : ["blue", "green", "red"]))
        #expect(movie.rate == 0 && movie.currentTime == (rate > 0 ? movie.duration : .zero) && output.opened == nil)
        // In time, it takes as long as ever.
        movie.currentTime = .zero
        movie.rate = 1
        run(movie, 2.5)
        #expect(near(movie.currentTime, 2.5))
        movie.currentTime = Sample.seconds(0.5)
        run(movie, 1)
        #expect(near(movie.currentTime, 1.5))
        movie.playsEveryPicture = false
        run(movie, 0.5)
        #expect(movie.currentTime > Sample.seconds(1.8) && output.opened != nil)
    }

    @Test func inactive() throws {
        let movie = try movie()
        movie.play()
        run(movie, 0.5)
        #expect(movie.shownPicture() != nil)
        movie.isActive = false
        #expect(!movie.isTasking && movie.rate == 1 && movie.shownPicture() == nil)
        run(movie, 1)
        #expect(near(movie.currentTime, 0.5))
        // It can still be moved, asked for pictures, and told to play.
        movie.currentTime = Sample.seconds(1)
        #expect(try movie.picture(at: movie.currentTime).isNear(Sample.green))
        movie.stop()
        movie.rate = 2
        #expect(!movie.isTasking)
        movie.isActive = true
        #expect(movie.isTasking && movie.shownPicture() != nil)
        run(movie, 0.5)
        #expect(near(movie.currentTime, 2))
    }

    @Test func chapters() throws {
        let movie = try movie()
        movie.add([Chapter(title: "a", start: .zero), Chapter(title: "b", start: Sample.seconds(1))])
        var changes = 0
        movie.addObserver { if $0 == .chapterChanged { changes += 1 } }
        movie.play()
        run(movie, 0.5)
        #expect(changes == 0)
        run(movie, 1)
        #expect(changes == 1)
        movie.currentTime = .zero
        #expect(changes == 2)
    }

    #if canImport(AudioToolbox)
    /// The real output, or where there is no device what stands in for it, takes as long as
    /// the sound does.
    @Test func queueKeepsTime() throws {
        let output = try #require(SoundQueue.makeOutput())
        let format = AudioFormat.linearPCM(sampleRate: 44100, channelLayout: .stereo, layout: .float32)
        try output.open(format)
        output.gain = 0
        #expect(output.queuedDuration == .zero && output.isPaused)
        for _ in 0..<4 {
            try output.enqueue(SampleBuffer(content: .data(BlockBuffer(bytes: [UInt8](repeating: 0, count: 4410 * 8))), format: .audio(format),
                                            timing: SampleTiming(presentationTime: .zero), sampleCount: 4410))
        }
        #expect(abs(output.queuedDuration.seconds - 0.4) < 0.001)
        Thread.sleep(forTimeInterval: 0.1)
        #expect(abs(output.queuedDuration.seconds - 0.4) < 0.001)
        output.isPaused = false
        let start = Date()
        while output.queuedDuration.seconds > 0.1, Date().timeIntervalSince(start) < 10 { Thread.sleep(forTimeInterval: 0.01) }
        #expect(Date().timeIntervalSince(start) > 0.2)
        output.flush()
        #expect(output.queuedDuration == .zero)
    }
    #endif
}
