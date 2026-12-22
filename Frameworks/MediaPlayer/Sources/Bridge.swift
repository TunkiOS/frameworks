import CoreGraphics
import Foundation
import MediaPlayerPrivate

@_cdecl("MPArtworkSize") func artworkSize(_ wanted: CGSize, _ bounds: CGSize) -> CGSize {
    let size = ArtworkSize.fitting(width: wanted.width, height: wanted.height, in: (bounds.width, bounds.height))
    return CGSize(width: size.width, height: size.height)
}

/// What is playing, for the keys that mean play or pause.
@MainActor private var current: NowPlaying?

/// Does something on the main thread, at once if this is it.
private func onMain(_ body: @escaping @MainActor () -> Void) {
    if Thread.isMainThread { MainActor.assumeIsolated(body) } else { DispatchQueue.main.async { MainActor.assumeIsolated(body) } }
}

@_cdecl("MPShowPlaying") func showPlaying(_ info: NSDictionary?, _ state: Int) {
    // The keys are the values of the constants, whose names are fixed.
    let number = { (key: String) in (info?[key] as? NSNumber)?.doubleValue }
    let playing = info.map { info in
        NowPlaying(title: info["title"] as? String, artist: info["artist"] as? String, duration: number("playbackDuration"),
                   elapsed: number("MPNowPlayingInfoPropertyElapsedPlaybackTime"), rate: number("MPNowPlayingInfoPropertyPlaybackRate"),
                   state: .init(rawValue: state) ?? .unknown)
    }
    onMain {
        current = playing
        PlatformMedia.shared.show(playing)
    }
}

@_cdecl("MPListenForKeys") func listenForKeys(_ keys: @escaping @convention(block) () -> UInt, _ press: @escaping @convention(block) (Int) -> Void) {
    nonisolated(unsafe) let keys = keys, press = press
    onMain {
        PlatformMedia.shared.listen { key in
            let bits = keys(), commands = Set(RemoteCommand.allCases.filter { bits & 1 << UInt($0.rawValue) != 0 })
            if let command = key.command(isPlaying: current?.isPlaying ?? false, from: commands) { press(command.rawValue) }
        }
    }
}

/// A movie's course, for the movie player.
private final class MovieBox: NSObject {
    var playback = MoviePlayback()
}
private func numbers(_ actions: [MoviePlayback.Action]) -> Unmanaged<AnyObject> {
    .passRetained(actions.map { action -> Int in
        switch action {
        case .load: 0
        case .run: 1
        case .halt: 2
        case .rewind: 3
        case .tellState: 4
        case .tellFinished(let reason): 10 + reason.rawValue
        }
    } as NSArray)
}
private func movie(_ box: AnyObject) -> MovieBox { unsafeDowncast(box, to: MovieBox.self) }

@_cdecl("MPMovieCreate") func movieCreate() -> Unmanaged<AnyObject> { .passRetained(MovieBox()) }
@_cdecl("MPMovieState") func movieState(_ box: AnyObject) -> Int { movie(box).playback.state.rawValue }
@_cdecl("MPMovieIsLoaded") func movieIsLoaded(_ box: AnyObject) -> ObjCBool { ObjCBool(movie(box).playback.isLoaded) }
@_cdecl("MPMovieSetRepeats") func movieSetRepeats(_ box: AnyObject, _ repeats: ObjCBool) { movie(box).playback.repeats = repeats.boolValue }
@_cdecl("MPMovieSetAutoplays") func movieSetAutoplays(_ box: AnyObject, _ autoplays: ObjCBool) { movie(box).playback.autoplays = autoplays.boolValue }
@_cdecl("MPMovieTell") func movieTell(_ box: AnyObject, _ event: Int) -> Unmanaged<AnyObject> {
    let movie = movie(box)
    return switch event {
    case 0: numbers(movie.playback.prepare())
    case 1: numbers(movie.playback.play())
    case 2: numbers(movie.playback.pause())
    case 3: numbers(movie.playback.stop())
    case 4: numbers(movie.playback.reachedEnd())
    default: numbers(movie.playback.failed())
    }
}
