import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKVideoNode {
    /// The engine node that holds the video's state.
    @nonobjc final private var video: SpriteGraph.VideoNode { engineNode as! SpriteGraph.VideoNode }
    /// Makes the engine node for a video the output finds by this name.
    @nonobjc final private func install(video name: String) {
        let node = SpriteGraph.VideoNode(fileNamed: name)
        node.retainedOwner = self
        engineNode = node
    }
    /// Makes a node that shows what the player plays.
    @objc(initWithAVPlayer:) init(avPlayer player: AVPlayer) {
        super.init()
        install(video: SKMediaSources.shared.register(player: player))
    }
    /// Makes a node that plays a video file from the app's resources.
    @objc(initWithVideoFileNamed:) init(videoFileNamed videoFile: String) {
        super.init()
        install(video: videoFile)
    }
    /// Makes a node that plays a video file from the app's resources.
    @objc(initWithFileNamed:) init(fileNamed videoFile: String) {
        super.init()
        install(video: videoFile)
    }
    /// Makes a node that plays the video at the URL.
    @objc(initWithVideoURL:) init(videoURL url: URL) {
        super.init()
        install(video: SKMediaSources.shared.register(url: url))
    }
    /// Makes a node that plays the video at the URL.
    @objc(initWithURL:) init(url: URL) {
        super.init()
        install(video: SKMediaSources.shared.register(url: url))
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        install(video: "")
    }
    /// Starts the video, or plays it again from the start if it ended.
    @objc(play) func play() { video.play() }
    /// Pauses the video where it is.
    @objc(pause) func pause() { video.pause() }
    /// The size the video is drawn at; the video's own size until one is set.
    var size: CGSize { get { CGSize(video.size) } set { video.size = newValue.vector } }
    /// The point of the video that sits at the node's position, in unit coordinates.
    var anchorPoint: CGPoint { get { CGPoint(video.anchorPoint) } set { video.anchorPoint = newValue.vector } }
    @objc(init) public required override init() {
        super.init()
        install(video: "")
    }
}
