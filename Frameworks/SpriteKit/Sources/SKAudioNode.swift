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
extension SKAudioNode {
    /// The engine node that holds the sound's state.
    @nonobjc final private var audio: SpriteGraph.AudioNode { engineNode as! SpriteGraph.AudioNode }
    /// Makes the engine node for a sound the output finds by this name.
    @nonobjc final private func install(sound name: String) {
        let node = SpriteGraph.AudioNode(fileNamed: name)
        // A sound is heard from the whole scene until the app asks for positional audio.
        node.isPositional = false
        node.retainedOwner = self
        engineNode = node
    }
    /// Makes a node around an audio engine node; the engine node is kept but not yet played.
    @objc(initWithAVAudioNode:) init(avAudioNode node: AVAudioNode?) {
        super.init()
        install(sound: "")
        avAudioNode = node
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        install(sound: "")
    }
    /// Makes a node that plays a sound file from the app's resources.
    @objc(initWithFileNamed:) convenience init(fileNamed name: String) {
        self.init()
        install(sound: name)
    }
    /// Makes a node that plays the sound file at the URL.
    @objc(initWithURL:) convenience init(url: URL) {
        self.init()
        install(sound: SKMediaSources.shared.register(url: url))
    }
    /// The audio engine node the node was made with, if any.
    var avAudioNode: AVAudioNode? = nil
    /// Whether the sound starts on its own and repeats once the node is in a scene.
    var autoplayLooped: Bool { get { audio.autoplayLooped } set { audio.autoplayLooped = newValue } }
    /// Whether the sound gets quieter and pans with its place relative to the scene's listener.
    @objc(positional) var isPositional: Bool { @objc(isPositional) get { audio.isPositional } @objc(setPositional:) set { audio.isPositional = newValue } }
    @objc(init) public required override init() {
        super.init()
        install(sound: "")
    }
}
