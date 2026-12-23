import Testing
import MediaPlayerPrivate

@Test func mediaKeys() {
    let all = Set(RemoteCommand.allCases)
    #expect(MediaKey.playPause.command(isPlaying: true, from: all) == .togglePlayPause)
    #expect(MediaKey.playPause.command(isPlaying: true, from: [.play, .pause]) == .pause)
    #expect(MediaKey.playPause.command(isPlaying: false, from: [.play, .pause]) == .play)
    #expect(MediaKey.playPause.command(isPlaying: true, from: [.play]) == nil)
    #expect(MediaKey.next.command(isPlaying: true, from: all) == .nextTrack && MediaKey.previous.command(isPlaying: false, from: all) == .previousTrack)
    #expect(MediaKey.stop.command(isPlaying: true, from: [.nextTrack]) == nil)
}

@Test func nowPlaying() {
    let song = NowPlaying(title: "Song", artist: nil, duration: 100, elapsed: 120, rate: nil, state: .unknown)
    #expect(song.title == "Song" && song.artist == "" && song.position == 100 && song.isPlaying)
    #expect(!NowPlaying(title: nil, artist: nil, duration: nil, elapsed: nil, rate: 0, state: .unknown).isPlaying)
    #expect(!NowPlaying(title: nil, artist: nil, duration: nil, elapsed: nil, rate: 1, state: .paused).isPlaying)
    #expect(NowPlaying(title: nil, artist: nil, duration: nil, elapsed: nil, rate: 0, state: .playing).isPlaying)
    let stream = NowPlaying(title: nil, artist: nil, duration: .infinity, elapsed: 7, rate: 1, state: .unknown)
    #expect(stream.duration == 0 && stream.position == 7)
}

@Test func artworkSizes() {
    #expect(ArtworkSize.fitting(width: 10, height: 10, in: (100, 50)) == (10, 10))
    #expect(ArtworkSize.fitting(width: 10, height: 200, in: (100, 50)) == (100, 50))
}

@Test func movies() {
    var movie = MoviePlayback()
    let start = movie.prepare(), again = movie.play()
    #expect(start == [.load, .run, .tellState] && again.isEmpty && movie.state == .playing)
    let paused = movie.pause(), twice = movie.pause(), on = movie.play()
    #expect(paused == [.halt, .tellState] && twice.isEmpty && on == [.run, .tellState])
    let end = movie.reachedEnd()
    #expect(end == [.rewind, .tellState, .tellFinished(.ended)] && movie.state == .stopped)
    let stopped = movie.stop(), idle = movie.stop(), late = movie.reachedEnd()
    #expect(stopped == [.halt] && idle.isEmpty && late.isEmpty)
}

@Test func moviesThatRepeatOrFail() {
    var movie = MoviePlayback()
    movie.autoplays = false
    movie.repeats = true
    let prepared = movie.prepare()
    #expect(prepared == [.load] && movie.state == .stopped)
    _ = movie.play()
    let end = movie.reachedEnd()
    #expect(end == [.rewind, .run] && movie.state == .playing)
    let failure = movie.failed()
    #expect(failure == [.tellState, .tellFinished(.error)])
}
