// SwiftUI's video player: AVKit's player UI, with the app's overlay above
// the video. The camera capture event modifiers are not here.

public import AVFoundation
@_exported public import AVKit
public import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// A view that shows a player's video with playback controls, and lays an
/// overlay of the app's own over the video.
@available(iOS 14.0, macOS 11.0, watchOS 7.0, tvOS 14.0, *)
@MainActor @preconcurrency
public struct VideoPlayer<VideoOverlay>: View where VideoOverlay: View {
    var player: AVPlayer?
    var videoOverlay: VideoOverlay

    /// Creates a player view showing `player`, with the view built by
    /// `videoOverlay` over the video.
    @MainActor @preconcurrency
    public init(player: AVPlayer?, @ViewBuilder videoOverlay: () -> VideoOverlay) {
        self.player = player
        self.videoOverlay = videoOverlay()
    }

    /// The player's view with the overlay centered over it.
    @MainActor @preconcurrency
    public var body: some View {
        PlayerSurface(player: player).overlay(videoOverlay, alignment: .center)
    }
}

@available(iOS 14.0, macOS 11.0, watchOS 7.0, tvOS 14.0, *)
extension VideoPlayer where VideoOverlay == EmptyView {
    /// Creates a player view showing `player`, with nothing over the video.
    @MainActor @preconcurrency
    public init(player: AVPlayer?) {
        self.init(player: player) { EmptyView() }
    }
}

@available(iOS 14.0, macOS 11.0, watchOS 7.0, tvOS 14.0, *)
extension VideoPlayer: Sendable {}

#if os(macOS)
/// Hosts AVKit's player view, handing it the current player on each update.
@available(macOS 11.0, *)
struct PlayerSurface: NSViewRepresentable {
    var player: AVPlayer?

    func makeNSView(context: Context) -> AVPlayerView {
        let view = AVPlayerView()
        view.player = player
        return view
    }

    func updateNSView(_ view: AVPlayerView, context: Context) {
        if view.player !== player { view.player = player }
    }
}
#elseif os(iOS) || os(tvOS)
/// Hosts AVKit's player view controller, handing it the current player on
/// each update.
@available(iOS 14.0, tvOS 14.0, *)
struct PlayerSurface: UIViewControllerRepresentable {
    var player: AVPlayer?

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        return controller
    }

    func updateUIViewController(_ controller: AVPlayerViewController, context: Context) {
        if controller.player !== player { controller.player = player }
    }
}
#endif
