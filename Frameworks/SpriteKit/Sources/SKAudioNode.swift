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
    @nonobjc final var engineAudio: SpriteGraph.AudioNode { engineNode as! SpriteGraph.AudioNode }
    /// The player node made for a sound file, which the scene's output feeds from that file.
    @nonobjc final var filePlayer: AVAudioPlayerNode?
    /// The name the output finds the sound by, if the node plays a file.
    @nonobjc final fileprivate var soundName: String?
    /// Makes the engine node for a sound the output finds by this name and, when there is a
    /// name, the player node the sound plays through.
    @nonobjc final private func install(sound name: String?) {
        let node = SpriteGraph.AudioNode(fileNamed: name ?? "")
        node.retainedOwner = self
        engineNode = node
        soundName = name
        if name != nil {
            let player = AVAudioPlayerNode()
            filePlayer = player
            avAudioNode = player
        }
    }
    /// Makes a node that plays through an audio engine node; an `AVAudioPlayerNode` is started and
    /// paused with the node, and any node takes the node's volume, pan, rate and place.
    @objc(initWithAVAudioNode:) init(avAudioNode node: AVAudioNode?) {
        super.init()
        install(sound: nil)
        avAudioNode = node
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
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
    /// The audio engine node the sound plays through: a player node for a sound file, or the
    /// node the app gave. The scene attaches it to its audio engine while the node is in it.
    var avAudioNode: AVAudioNode? = nil
    /// Whether the sound starts on its own and repeats once the node is in a scene.
    var autoplayLooped: Bool { get { engineAudio.autoplayLooped } set { engineAudio.autoplayLooped = newValue } }
    /// Whether the sound is placed at the node's position in the scene, heard from the scene's listener.
    @objc(positional) var isPositional: Bool { @objc(isPositional) get { engineAudio.isPositional } @objc(setPositional:) set { engineAudio.isPositional = newValue } }
    @objc(init) public required override init() {
        super.init()
        install(sound: nil)
    }
}

extension SKAudioNode {
    @objc(sk_installEngineNode) override func installEngineNode() { install(sound: nil) }
}

extension SKAudioNode {
    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        // A sound given by its URL goes by the URL's text.
        let url = soundName.flatMap { SKMediaSources.shared.givenURL(for: $0) }
        coder.encode(url == nil ? soundName : nil, forKey: "_audioName")
        coder.encode(url as NSURL?, forKey: "_audioURL")
        coder.encode(autoplayLooped, forKey: "_autoplayLooped")
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        // The engine's node is made for its sound, so it comes before what the node holds.
        if let url = coder.decodeObject(of: NSURL.self, forKey: "_audioURL") as URL? {
            install(sound: SKMediaSources.shared.register(url: url))
        } else if let name = coder.string("_audioName") {
            install(sound: name)
        }
        super.readArchive(coder)
        autoplayLooped = coder.flag("_autoplayLooped", true)
    }
}
