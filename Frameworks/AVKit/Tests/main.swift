import AVFoundation
import AVKit
import Foundation
#if os(macOS)
import AppKit
#else
import UIKit
import UniformTypeIdentifiers
#endif

// AVKit's views and controllers, against a build of this framework. The values were recorded from Apple's AVKit on macOS 27.0. Nothing is
// shown and nothing plays.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }

/// Apple's has picture in picture, and lists other devices.
let isApples = Bundle(for: AVPictureInPictureController.self).bundlePath.hasPrefix("/System/")

/// An element of a list of speeds. UIKit loads Apple's AVKit too, whose class Swift would look for in the list.
func speed(_ index: Int, of speeds: [AVPlaybackSpeed]) -> AVPlaybackSpeed {
    unsafeDowncast((speeds as NSArray).object(at: index) as AnyObject, to: AVPlaybackSpeed.self)
}

@MainActor func speeds() {
    let list = AVPlaybackSpeed.systemDefaultSpeeds
    let speeds = (0..<(list as NSArray).count).map { speed($0, of: list) }
    check(speeds.map(\.rate) == [2, 1.5, 1.25, 1, 0.5], "the usual speeds")
    check(speeds.map(\.localizedName) == ["Double", "Faster", "Fast", "Normal", "Half"], "their names")
    check(speeds.map(\.localizedNumericName) == ["2×", "1.5×", "1.25×", "1×", "0.5×"], "their rates as text")
    for (rate, name) in [(Float(0), "0.01×"), (-1, "0.01×"), (1.234, "1.23×"), (10, "10×")] {
        let speed = AVPlaybackSpeed(rate: rate, localizedName: "Own")
        check(speed.rate == rate && speed.localizedName == "Own" && speed.localizedNumericName == name, "a speed of \(rate)")
    }
}

final class Listener: NSObject, AVPictureInPictureControllerDelegate {
    var error: NSError?
    func pictureInPictureController(_ controller: AVPictureInPictureController, failedToStartPictureInPictureWithError error: Error) {
        self.error = error as NSError
    }
}

@MainActor func pictureInPicture() {
    let layer = AVPlayerLayer(player: AVPlayer())
    let controller = AVPictureInPictureController(playerLayer: layer)!
    check(controller.playerLayer === layer && controller.contentSource?.playerLayer === layer, "the layer")
    check(!controller.isPictureInPicturePossible && !controller.isPictureInPictureActive && !controller.isPictureInPictureSuspended, "not there")
    check(!controller.requiresLinearPlayback && controller.delegate == nil, "a new controller")
    controller.contentSource = nil
    check(controller.contentSource == nil && controller.playerLayer === layer, "without a source")
    guard !isApples else { return }
    check(!AVPictureInPictureController.isPictureInPictureSupported(), "no picture in picture")
    let listener = Listener()
    controller.delegate = listener
    controller.startPictureInPicture()
    for _ in 0..<100 where listener.error == nil { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    check(listener.error?.domain == "AVKitErrorDomain" && listener.error?.code == -1001, "it can't start")
}

#if os(macOS)
@MainActor func playerView() {
    let view = AVPlayerView(frame: NSRect(x: 0, y: 0, width: 320, height: 180))
    check(view.player == nil && view.controlsStyle == .inline && view.videoGravity == .resizeAspect, "a new view")
    check(!view.isReadyForDisplay && view.videoBounds == .zero && view.contentOverlayView != nil, "nothing to show")
    check(view.updatesNowPlayingInfoCenter && view.allowsVideoFrameAnalysis && !view.allowsMagnification, "what is on")
    check(!view.showsFrameSteppingButtons && !view.showsSharingServiceButton && !view.showsFullScreenToggleButton, "what the controls have")
    check(!view.showsTimecodes && !view.canBeginTrimming && !view.allowsPictureInPicturePlayback && view.actionPopUpButtonMenu == nil, "what is off")
    check(view.magnification == 1, "not zoomed")
    for (given, kept) in [(CGFloat(3), CGFloat(3)), (0.2, 1), (100, 64)] {
        view.magnification = given
        check(view.magnification == kept, "zoomed \(given) times")
    }
    let player = AVPlayer()
    view.player = player
    check(view.player === player && view.selectedSpeed?.rate == 1, "a player")
    view.selectSpeed(speed(4, of: view.speeds))
    check(view.selectedSpeed?.rate == 0.5 && player.defaultRate == 0.5 && player.rate == 0, "half as fast")
    let own = AVPlaybackSpeed(rate: 3, localizedName: "Three")
    view.selectSpeed(own)
    check(view.selectedSpeed?.rate == 0.5, "a speed that isn't one of them")
    view.speeds = [own]
    check(view.selectedSpeed === own, "the only one")
    view.selectSpeed(own)
    check(player.defaultRate == 3, "three times as fast")
    view.speeds = []
    check(view.selectedSpeed == nil, "no speeds")
}

/// The view's own parts, in a window that is never shown.
@MainActor func controls() {
    guard !isApples else { return }
    let view = AVPlayerView(frame: NSRect(x: 0, y: 0, width: 320, height: 180))
    let player = AVPlayer(playerItem: AVPlayerItem(asset: AVMutableComposition()))
    view.player = player
    view.showsFrameSteppingButtons = true
    let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: true)
    window.isReleasedWhenClosed = false
    window.contentView = view
    view.layoutSubtreeIfNeeded()
    let bar = view.subviews.last!
    bar.layoutSubtreeIfNeeded()
    let buttons = bar.subviews.compactMap { $0 as? NSButton }
    check(bar.frame == NSRect(x: 0, y: 0, width: 320, height: 32) && buttons.count == 3 && buttons.allSatisfy { !$0.isHidden && $0.isEnabled }, "the bar")
    check(bar.subviews.contains { $0 is NSSlider } && bar.subviews.contains { ($0 as? NSTextField)?.stringValue == "0:00" }, "the time")
    let overlay = view.contentOverlayView!
    check(view.subviews.firstIndex(of: overlay)! == view.subviews.count - 2, "between the video and the controls")
    view.controlsStyle = .none
    check(bar.isHidden, "no controls")
    let video = view.subviews[0].layer!.sublayers![0]
    view.setMagnification(2, centeredAt: CGPoint(x: 320, y: 0))
    view.needsLayout = true
    view.layoutSubtreeIfNeeded()
    check(video.frame == CGRect(x: -320, y: 0, width: 640, height: 360), "zoomed in on a corner")
    window.contentView = nil
}

@MainActor func routePicker() {
    let view = AVRoutePickerView(frame: NSRect(x: 0, y: 0, width: 30, height: 30))
    check(view.player == nil && view.isRoutePickerButtonBordered, "a new button")
    check(view.routePickerButtonColor(for: .normal) == .controlTextColor && view.routePickerButtonColor(for: .normalHighlighted) == .controlTextColor, "its colors")
    view.setRoutePickerButtonColor(.red, for: .normalHighlighted)
    check(view.routePickerButtonColor(for: .normalHighlighted) == .red && view.routePickerButtonColor(for: .normal) == .controlTextColor, "one color")
    view.setRoutePickerButtonColor(nil, for: .normalHighlighted)
    check(view.routePickerButtonColor(for: .normalHighlighted) == .controlTextColor, "its own color again")
    view.isRoutePickerButtonBordered = false
    check(!view.isRoutePickerButtonBordered, "no border")
}

@MainActor func captureView() {
    let view = AVCaptureView(frame: NSRect(x: 0, y: 0, width: 100, height: 100))
    check(view.controlsStyle == .inline && view.videoGravity == .resizeAspect && view.delegate == nil, "a new view")
    let session = AVCaptureSession()
    view.setSession(session, showVideoPreview: true, showAudioPreview: false)
    check(view.session === session && view.fileOutput == nil, "a session")
}

@MainActor func subtitles() {
    guard #available(macOS 26.4, *) else { return }
    let controller = AVLegibleMediaOptionsMenuController(player: AVPlayer())
    check(!controller.menuState.enabled.boolValue && controller.menuState.reason == .none && controller.delegate == nil, "nothing to choose")
    let menu = controller.menu(contents: .legible)
    check(menu?.title == "Subtitles" && menu?.items.contains { $0.title == "Off" } == true, "a menu")
}

MainActor.assumeIsolated {
    speeds()
    pictureInPicture()
    playerView()
    controls()
    routePicker()
    captureView()
    subtitles()
}
#else
@MainActor func playerController() {
    let controller = AVPlayerViewController()
    check(controller.player == nil && controller.showsPlaybackControls && controller.videoGravity == .resizeAspect, "a new controller")
    check(controller.allowsPictureInPicturePlayback && controller.updatesNowPlayingInfoCenter && !controller.requiresLinearPlayback, "what is on")
    check(!controller.entersFullScreenWhenPlaybackBegins && !controller.exitsFullScreenWhenPlaybackEnds && !controller.showsTimecodes, "what is off")
    check(controller.pixelBufferAttributes == nil && controller.delegate == nil && !controller.isReadyForDisplay, "nothing to show")
    let player = AVPlayer()
    controller.player = player
    controller.selectSpeed(speed(0, of: controller.speeds))
    check(controller.player === player && controller.selectedSpeed?.rate == 2 && player.defaultRate == 2, "twice as fast")
    guard !isApples else { return }
    check(controller.contentOverlayView?.superview === controller.view && controller.videoBounds == .zero, "its views")
}

@MainActor func routePicker() {
    let view = AVRoutePickerView(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
    check(!view.prioritizesVideoDevices && view.customRoutingController == nil && view.delegate == nil, "a new button")
    let own = view.activeTintColor
    view.activeTintColor = .red
    check(view.activeTintColor == .red, "a color")
    view.activeTintColor = nil
    check(view.activeTintColor == own, "its own color again")
}

/// An archive of an object, read again. UIKit loads Apple's AVKit too, whose classes the archive's names would find.
@available(iOS 27.0, *)
func archived<Object: NSObject & NSSecureCoding>(_ object: Object) throws -> Object? {
    let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    let reader = try NSKeyedUnarchiver(forReadingFrom: data)
    for type: AnyClass in [Object.self, AVPlaybackUserInterfaceContentURLArtwork.self, __AVPlaybackUserInterfaceContentVideoProperties.self] {
        reader.setClass(type, forClassName: NSStringFromClass(type))
    }
    return reader.decodeObject(of: Object.self, forKey: NSKeyedArchiveRootObjectKey)
}

/// Checks that a value equals one made the same way and an archive of it, is its own copy, and doesn't equal others.
@available(iOS 27.0, *)
func values<Object: NSObject & NSSecureCoding>(_ what: String, _ value: Object, _ same: Object, others: [Object]) throws {
    check(value.isEqual(same) && value.hash == same.hash, "\(what): the same")
    check((value.copy() as AnyObject) === value, "\(what): its own copy")
    let read = try archived(value)
    check(read != nil && value.isEqual(read), "\(what): an archive")
    for (index, other) in others.enumerated() { check(!value.isEqual(other), "\(what): other \(index)") }
}

func playbackValues() throws {
    guard #available(iOS 27.0, *) else { return }
    let half = CMTime(value: 1, timescale: 2), halfToo = CMTime(value: 2, timescale: 4), long = CMTime(value: 5, timescale: 1)
    func segment(_ start: CMTime, _ type: AVPlaybackUserInterfaceTimelineSegmentType = .intro, marked: Bool = true, linear: Bool = false,
                 name: String? = "a") -> AVPlaybackUserInterfaceTimelineSegment {
        .init(timeRange: CMTimeRange(start: start, duration: long), segmentType: type, marked: marked, requiresLinearPlayback: linear, identifier: name)
    }
    check(segment(half).isEqual(segment(halfToo)), "a segment: the same time in another scale")
    try values("a segment", segment(half), segment(half),
               others: [segment(long), segment(half, .recap), segment(half, marked: false), segment(half, linear: true), segment(half, name: "b"), segment(half, name: nil)])
    func position(_ time: CMTime, rate: Float = 1) -> AVPlaybackUserInterfacePlaybackPosition { .init(position: time, hostTime: long, rate: rate) }
    check(position(half).isEqual(position(halfToo)), "a position: the same time in another scale")
    try values("a position", position(half), position(half), others: [position(long), position(half, rate: 2)])
    func option(_ name: String = "n", _ identifier: String = "i", _ language: String? = "en",
                _ characteristics: [AVMediaCharacteristic] = [.audible]) -> AVPlaybackUserInterfaceMediaSelectionOption {
        .init(__displayName: name, identifier: identifier, extendedLanguageTag: language, mediaCharacteristics: characteristics)
    }
    try values("an option", option(), option(), others: [option("m"), option("n", "j"), option("n", "i", nil), option("n", "i", "en", [])])
    let url = URL(string: "https://example.com/a.png")!
    func artwork(_ type: UTType = .png, height: CGFloat = 4) -> AVPlaybackUserInterfaceContentURLArtwork {
        AVPlaybackUserInterfaceContentArtwork.artwork(url: url, contentType: type, size: CGSize(width: 3, height: height))
    }
    check(artwork().url == url && artwork().contentType == .png && artwork().size == CGSize(width: 3, height: 4), "artwork")
    try values("artwork", artwork(), artwork(), others: [artwork(.jpeg), artwork(height: 5)])
    func video(_ width: CGFloat) -> __AVPlaybackUserInterfaceContentVideoProperties { .init(presentationSize: CGSize(width: width, height: 1)) }
    try values("video", video(1), video(1), others: [video(2)])
    func metadata(_ width: CGFloat = 1, _ title: String? = "t", _ subtitle: String? = "s", height: CGFloat = 4) -> __AVPlaybackUserInterfaceContentMetadata {
        .init(videoProperties: video(width), title: title, subtitle: subtitle, artworkRepresentations: [artwork(height: height)])
    }
    try values("metadata", metadata(), metadata(), others: [metadata(2), metadata(1, "u"), metadata(1, "t", nil), metadata(height: 5)])
    let template = __AVPlaybackUserInterfaceContentMetadataTemplate()
    check(template.videoProperties == nil && template.title == nil && template.subtitle == nil && template.artworkRepresentations.isEmpty, "a new template")
    template.title = "t"
    template.videoProperties = video(1)
    template.artworkRepresentations = [artwork()]
    let copy = template.copy() as! NSObject
    let read = try archived(template)
    check(copy !== template && copy.isEqual(template) && template.isEqual(read), "a copy of a template")
    let made = __AVPlaybackUserInterfaceContentMetadata(template: template)
    check(made.isEqual(metadata(1, "t", nil)), "metadata from a template")
    template.title = "u"
    check(!copy.isEqual(template) && made.title == "t", "a template that changed")
    let empty = __AVPlaybackUserInterfaceContentMetadata(template: nil)
    check(empty.title == nil && empty.videoProperties == nil && empty.artworkRepresentations.isEmpty, "metadata from no template")
}

@MainActor func subtitles() {
    guard #available(iOS 26.4, *) else { return }
    let controller = AVLegibleMediaOptionsMenuController(player: AVPlayer())
    check(!controller.menuState.enabled.boolValue && controller.menuState.reason == .none && controller.delegate == nil, "nothing to choose")
    let menu = controller.menu(contents: .legible)
    check(menu != nil, "a menu")
    guard !isApples else { return }
    check(menu?.title == "Subtitles" && menu?.children.first?.title == "Off", "what is in it")
}

MainActor.assumeIsolated {
    speeds()
    pictureInPicture()
    playerController()
    routePicker()
    subtitles()
}
try playbackValues()
#endif

print("AVKit tests passed")
