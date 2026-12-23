import Foundation
import MediaPlayer
#if os(macOS)
import AppKit
#else
import UIKit
#endif

func check(_ condition: Bool, _ name: String, line: Int = #line) {
    precondition(condition, "\(name), line \(line)")
}
/// Runs what waits on the main queue, until something is so.
func wait(until condition: () -> Bool, _ seconds: Double = 5) -> Bool {
    let end = Date(timeIntervalSinceNow: seconds)
    while !condition() && Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.005)) }
    return condition()
}
/// Makes an object whose initializer isn't for Swift.
func make(_ name: String) -> NSObject { (NSClassFromString(name) as! NSObject.Type).init() }

/// The functions of the mock platform.
let library = dlopen(ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"]!, RTLD_NOW)
let press = unsafeBitCast(dlsym(library, "mockPress"), to: (@convention(c) (Int32) -> Void).self)
func shown() -> String {
    var text = [CChar](repeating: 0, count: 256)
    unsafeBitCast(dlsym(library, "mockShown"), to: (@convention(c) (UnsafeMutablePointer<CChar>, Int) -> Void).self)(&text, text.count)
    return String(cString: text)
}

func nowPlayingTests() {
    let center = MPNowPlayingInfoCenter.default()
    check(center === MPNowPlayingInfoCenter.default() && center.nowPlayingInfo == nil && center.playbackState == .unknown, "now playing")
    center.nowPlayingInfo = [MPMediaItemPropertyTitle: "Song", MPMediaItemPropertyArtist: "Band", MPMediaItemPropertyPlaybackDuration: 180,
                             MPNowPlayingInfoPropertyElapsedPlaybackTime: 12.5]
    check(shown() == "Song|Band|180|12.5|playing" && center.nowPlayingInfo?.count == 4, "now playing")
    center.playbackState = .paused
    check(shown() == "Song|Band|180|12.5|paused", "now playing")
    center.nowPlayingInfo = nil
    check(shown() == "nothing", "now playing")
    center.playbackState = .unknown
}

final class Listener: NSObject {
    var events: [MPRemoteCommandEvent] = []
    @objc func heard(_ event: MPRemoteCommandEvent) -> MPRemoteCommandHandlerStatus {
        events.append(event)
        return .success
    }
    @objc func plain() { events = [] }
}

func commandTests() {
    let center = MPRemoteCommandCenter.shared()
    check(center === MPRemoteCommandCenter.shared() && center.playCommand === center.playCommand && center.playCommand.isEnabled, "commands")
    check(center.skipForwardCommand.preferredIntervals == [10] && center.ratingCommand.maximumRating == 0 && !center.likeCommand.isActive, "commands")
    let own = make("MPRemoteCommand") as! MPRemoteCommand
    check(!own.isEnabled, "commands")

    let listener = Listener()
    var log: [String] = []
    center.playCommand.addTarget(listener, action: #selector(Listener.heard(_:)))
    let token = center.pauseCommand.addTarget { log.append("pause \($0.command === center.pauseCommand)"); return .success }
    // Nothing plays, so that the key means play.
    press(0)
    check(wait(until: { listener.events.count == 1 }) && listener.events[0].command === center.playCommand && log.isEmpty, "keys")
    MPNowPlayingInfoCenter.default().playbackState = .playing
    MPNowPlayingInfoCenter.default().nowPlayingInfo = [MPMediaItemPropertyTitle: "Song"]
    press(0)
    check(wait(until: { log == ["pause true"] }), "keys")
    // A program that listens to the toggle gets that one, unless it is disabled.
    center.togglePlayPauseCommand.addTarget { _ in log.append("toggle"); return .success }
    press(0)
    check(wait(until: { log.last == "toggle" }), "keys")
    center.togglePlayPauseCommand.isEnabled = false
    center.pauseCommand.removeTarget(token)
    press(0)
    check(!wait(until: { log.count > 2 }, 0.3), "keys")
    center.nextTrackCommand.addTarget(listener, action: #selector(Listener.plain))
    press(1)
    check(wait(until: { listener.events.isEmpty }), "keys")
    center.nextTrackCommand.removeTarget(nil)
    center.playCommand.removeTarget(listener, action: #selector(Listener.heard(_:)))
    MPNowPlayingInfoCenter.default().playbackState = .stopped
    press(0)
    press(1)
    check(!wait(until: { !listener.events.isEmpty }, 0.3), "keys")
}

func valueTests() {
    let item = MPContentItem(identifier: "id")
    check(item.identifier == "id" && !item.isPlayable && item.playbackProgress == 0, "content items")
    item.playbackProgress = 3
    item.title = "Title"
    check(item.playbackProgress == 3 && item.description.hasSuffix("id=id title=\"Title\">"), "content items")
    check(UUID(uuidString: (make("MPContentItem") as! MPContentItem).identifier) != nil, "content items")
    let option = MPNowPlayingInfoLanguageOption(type: .legible, languageTag: "fr", characteristics: nil, displayName: "French", identifier: "f")
    check(option.languageOptionType == .legible && option.languageTag == "fr" && option.languageOptionCharacteristics == nil, "language options")
    check(!option.isAutomaticLegibleLanguageOption(), "language options")
    let group = MPNowPlayingInfoLanguageOptionGroup(languageOptions: [option], defaultLanguageOption: option, allowEmptySelection: true)
    check(group.languageOptions == [option] && group.defaultLanguageOption === option && group.allowEmptySelection, "language options")
    check(MPError(.notFound).errorCode == 4, "errors")
}

func artworkTests() {
    var asked: [CGSize] = []
#if os(macOS)
    let artwork = MPMediaItemArtwork(boundsSize: CGSize(width: 100, height: 50)) { asked.append($0); return NSImage(size: $0) }
#else
    let artwork = MPMediaItemArtwork(boundsSize: CGSize(width: 100, height: 50)) { asked.append($0); return UIImage() }
#endif
    check(artwork.bounds == CGRect(x: 0, y: 0, width: 100, height: 50) && asked.isEmpty, "artwork")
    check(artwork.image(at: CGSize(width: 10, height: 10)) != nil && artwork.image(at: CGSize(width: 10, height: 200)) != nil, "artwork")
    check(asked == [CGSize(width: 10, height: 10), CGSize(width: 100, height: 50)], "artwork")
}

#if !os(macOS)
@MainActor func volumeTests() {
    let view = MPVolumeView(frame: CGRect(x: 0, y: 0, width: 200, height: 40)), image = UIImage()
    check(view.showsVolumeSlider && !view.areWirelessRoutesAvailable && !view.isWirelessRouteActive && view.volumeWarningSliderImage == nil, "a volume")
    check(view.volumeThumbImage(for: .normal) == nil && view.minimumVolumeSliderImage(for: .normal) == nil && view.routeButtonImage(for: .normal) == nil, "no images")
    view.setVolumeThumbImage(image, for: .normal)
    view.setRouteButtonImage(image, for: .normal)
    check(view.volumeThumbImage(for: .normal) === image && view.routeButtonImage(for: .normal) === image, "images")
    check(view.sizeThatFits(CGSize(width: 300, height: 300)) == CGSize(width: 300, height: 34), "the size of a volume")
    check(view.subviews.contains { $0 is UISlider }, "a slider")
}
#endif

nowPlayingTests()
commandTests()
valueTests()
artworkTests()
#if !os(macOS)
movieTests()
MainActor.assumeIsolated { volumeTests() }
#endif
print("MediaPlayer tests passed")
