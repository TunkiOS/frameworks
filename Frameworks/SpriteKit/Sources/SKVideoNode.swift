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
    /// The name the output finds the video by.
    @nonobjc final fileprivate var videoName: String = ""
    /// Makes the engine node for a video the output finds by this name.
    @nonobjc final private func install(video name: String) {
        videoName = name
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
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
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

extension SKVideoNode {
    @objc(sk_installEngineNode) override func installEngineNode() { install(video: "") }
}

extension SKVideoNode {
    /// The archive holds the size, the anchor and the video's file. A player the app made is not kept.
    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        coder.archiveValue(CGRect(x: 0 - anchorPoint.x * size.width, y: 0 - anchorPoint.y * size.height, width: size.width, height: size.height), forKey: "_bounds")
        let url = SKMediaSources.shared.givenURL(for: videoName)
        let isFile = url == nil && !videoName.isEmpty && !SKMediaSources.shared.isPlayer(videoName)
        coder.encode(isFile ? videoName : nil, forKey: "_videoFileName")
        coder.encode(url as NSURL?, forKey: "_videoFileURL")
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        // The engine's node is made for its video, so it comes before what the node holds.
        if let url = coder.decodeObject(of: NSURL.self, forKey: "_videoFileURL") as URL? {
            install(video: SKMediaSources.shared.register(url: url))
        } else if let name = coder.string("_videoFileName") {
            install(video: name)
        }
        super.readArchive(coder)
        let bounds = coder.rectValue("_bounds")
        guard bounds.width > 0, bounds.height > 0 else { return }
        size = bounds.size
        anchorPoint = CGPoint(x: -bounds.minX / bounds.width, y: -bounds.minY / bounds.height)
    }
}
