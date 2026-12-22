#if !os(macOS)
import MediaPlayer
import UIKit

/// The movie and music players of iOS.
@available(iOS, deprecated: 9.0)
func movieTests() {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("missing.mov")
    let player = MPMoviePlayerController(contentURL: url)!
    check(player.playbackState == .stopped && player.shouldAutoplay && player.view != nil && player.duration == 0, "movies")
    var reasons: [Int] = [], states = 0
    let center = NotificationCenter.default
    let observers = [
        center.addObserver(forName: .MPMoviePlayerPlaybackDidFinish, object: player, queue: nil) {
            reasons.append($0.userInfo![MPMoviePlayerPlaybackDidFinishReasonUserInfoKey] as! Int)
        },
        center.addObserver(forName: .MPMoviePlayerPlaybackStateDidChange, object: player, queue: nil) { _ in states += 1 },
    ]
    defer { observers.forEach(center.removeObserver) }
    // A movie that isn't there finishes with an error.
    player.play()
    check(player.playbackState == .playing, "movies")
    check(wait(until: { reasons == [MPMovieFinishReason.playbackError.rawValue] }, 20) && states == 2 && player.playbackState == .stopped, "movies")
    player.stop()
    check(!wait(until: { reasons.count > 1 }, 0.2), "movies")

    let music = MPMusicPlayerController.systemMusicPlayer
    check(music.playbackState == .stopped && music.value(forKey: "nowPlayingItem") == nil && music === MPMusicPlayerController.systemMusicPlayer, "music")
}
#endif
