import Foundation
import AVFoundation
import CoreVideo
import SpriteCore
import SpriteGraph
import SpriteKitPrivate

/// Where the media of audio and video nodes comes from. Engine nodes name their media by a
/// string; this table turns that string back into a file or a player the app supplied.
final class SKMediaSources: @unchecked Sendable {
    static let shared = SKMediaSources()
    private let lock = NSLock()
    private var urls: [String: URL] = [:]
    private var players: [String: AVPlayer] = [:]

    /// Makes the name stand for the file at the URL.
    func register(url: URL) -> String {
        let key = url.absoluteString
        lock.lock(); urls[key] = url; lock.unlock()
        return key
    }

    /// The URL registered under the name, if it stands for one.
    func givenURL(for name: String) -> URL? {
        lock.lock(); defer { lock.unlock() }
        return urls[name]
    }

    /// Makes the name stand for a player the app made.
    func register(player: AVPlayer) -> String {
        let key = "player:" + String(UInt(bitPattern: ObjectIdentifier(player).hashValue))
        lock.lock(); players[key] = player; lock.unlock()
        return key
    }

    func url(for name: String) -> URL? {
        lock.lock(); defer { lock.unlock() }
        if let url = urls[name] { return url }
        return Self.locate(name)
    }

    /// Whether the name stands for a player the app made.
    func isPlayer(_ name: String) -> Bool { player(for: name) != nil }

    func player(for name: String) -> AVPlayer? {
        lock.lock(); defer { lock.unlock() }
        return players[name]
    }

    /// Finds the resource `name.ext` (or the file called `name` when `ext` is empty) in the app's bundles. The
    /// folders are looked in directly, so files that appear after the app starts are found too.
    static func find(_ name: String, extension ext: String) -> URL? {
        let file = ext.isEmpty ? name : name + "." + ext
        for bundle in [Bundle.main] + Bundle.allBundles + Bundle.allFrameworks {
            for directory in [bundle.resourceURL, bundle.bundleURL] {
                guard let candidate = directory?.appendingPathComponent(file), FileManager.default.fileExists(atPath: candidate.path) else { continue }
                return candidate
            }
            if let url = bundle.url(forResource: name, withExtension: ext.isEmpty ? nil : ext) { return url }
        }
        return nil
    }

    /// Finds a resource by file name, with or without its extension, in the app's bundles.
    static func locate(_ fileName: String) -> URL? {
        if fileName.hasPrefix("/") { return FileManager.default.fileExists(atPath: fileName) ? URL(fileURLWithPath: fileName) : nil }
        let ns = fileName as NSString
        let base = ns.deletingPathExtension, ext = ns.pathExtension
        if !ext.isEmpty, let url = find(base, extension: ext) { return url }
        return find(fileName, extension: "")
    }
}

/// Plays sound files that belong to no audio node, such as a scene file's sound actions.
enum SKAVAudioOutput {
    private static var oneShots: [AVAudioPlayer] = []

    /// Plays a sound file once, without a node.
    static func playOnce(_ fileName: String) {
        oneShots.removeAll { !$0.isPlaying }
        guard let url = SKMediaSources.shared.url(for: fileName), let player = try? AVAudioPlayer(contentsOf: url) else { return }
        oneShots.append(player)
        player.play()
    }
}

/// Plays a scene's audio nodes through the scene's `audioEngine`.
///
/// Each audio node's `avAudioNode` is attached to the engine while the node is in the scene and
/// connected to an input of the engine's environment node; a node that leaves the scene is
/// detached. The node's volume, stereo pan and playback rate become the engine node's mixing
/// volume, pan and rate, and a positional node's place in the scene its mixing position, with
/// the scene's listener as the environment's listener. A player node made for a sound file is fed
/// from that file; a player node the app gave is started, paused and stopped with the audio node.
///
/// QUIRK: the system attaches a node's player when the node joins the scene, connects it to an
/// `AVAudioEnvironmentNode` that feeds the main mixer, starts the engine when the scene is
/// presented (even with no audio nodes) and stops it when the scene leaves its view, starts an
/// app's own `AVAudioPlayerNode` with autoplay, detaches a removed node's player, and copies the
/// volume, pan and rate actions into the player's mixing properties (rate held to 0.5...2) and
/// the node's scene position into its `position`; observed by inspecting the engine's attached
/// nodes and connections with a scene in a window on macOS 27.0.1, pinned by the audio checks
/// in `Frameworks/SpriteKit/Tests/main.swift`.
final class SKAudioEngineOutput: SceneAudioOutput {
    /// What the output knows of one audio node it plays.
    private final class Source {
        let node: AVAudioNode
        /// The decoded sound file, for a node that plays one.
        var buffer: AVAudioPCMBuffer?
        var startCount = 0
        var playing = false
        /// Set from the audio thread when a sound that does not loop has played to its end.
        private let lock = NSLock()
        private var finishedStart = -1
        init(node: AVAudioNode) { self.node = node }
        func finish(_ start: Int) { lock.lock(); finishedStart = start; lock.unlock() }
        func hasFinished(_ start: Int) -> Bool { lock.lock(); defer { lock.unlock() }; return finishedStart == start }
    }

    private weak var scene: SpriteGraph.Scene?
    private var sources: [ObjectIdentifier: Source] = [:]

    init(scene: SpriteGraph.Scene) {
        self.scene = scene
    }

    func hasFinished(_ voice: AudioVoice) -> Bool {
        sources[voice.id]?.hasFinished(voice.startCount) ?? false
    }

    func update(_ voices: [AudioVoice]) {
        guard let scene, let host = scene.owner as? SKScene else { return }
        var nodes: [ObjectIdentifier: SKAudioNode] = [:]
        scene.enumerateDescendants { node, _ in
            if let audio = node.owner as? SKAudioNode { nodes[ObjectIdentifier(node)] = audio }
        }
        let engine = host.audioEngine
        let environment = host.audioEnvironment
        let live = Set(voices.map(\.id))
        for (id, source) in sources where !live.contains(id) {
            release(source, from: engine)
            sources[id] = nil
        }
        if let listener = scene.listener {
            let place = listener.parent.map { $0.convert(listener.position, to: scene) } ?? .zero
            environment.listenerPosition = AVAudio3DPoint(x: place.x, y: place.y, z: 0)
        }
        for voice in voices {
            guard let audio = nodes[voice.id], let node = audio.avAudioNode else {
                if let old = sources.removeValue(forKey: voice.id) { release(old, from: engine) }
                continue
            }
            if let old = sources[voice.id], old.node !== node {
                release(old, from: engine)
                sources[voice.id] = nil
            }
            let source: Source
            if let known = sources[voice.id] {
                source = known
            } else {
                guard let made = attach(node, playing: voice.fileName, ownsFile: audio.filePlayer === node, to: engine, environment: environment) else { continue }
                source = made
                sources[voice.id] = made
            }
            mix(source.node, audio: audio.engineAudio, in: scene)
            play(source, voice: voice, ownsFile: audio.filePlayer === node, engine: engine)
        }
    }

    /// Attaches the engine node of every audio node in the scene to the scene's engine without
    /// playing anything, as presenting the scene finds them already attached.
    func attachSources() {
        guard let scene, let host = scene.owner as? SKScene else { return }
        let engine = host.audioEngine, environment = host.audioEnvironment
        scene.enumerateDescendants { node, _ in
            guard let audio = node.owner as? SKAudioNode, let avNode = audio.avAudioNode else { return }
            let id = ObjectIdentifier(node)
            if let known = sources[id], known.node === avNode { return }
            if let old = sources.removeValue(forKey: id) { release(old, from: engine) }
            sources[id] = attach(avNode, playing: audio.engineAudio.fileName, ownsFile: audio.filePlayer === avNode,
                                 to: engine, environment: environment)
        }
    }

    /// Attaches the node to the engine and connects it to the environment, decoding its sound
    /// file first when it plays one. Nil for a node already in another engine.
    private func attach(_ node: AVAudioNode, playing fileName: String, ownsFile: Bool, to engine: AVAudioEngine,
                        environment: AVAudioEnvironmentNode) -> Source? {
        if let other = node.engine, other !== engine { return nil }
        let source = Source(node: node)
        var format: AVAudioFormat?
        if ownsFile, let url = SKMediaSources.shared.url(for: fileName), let file = try? AVAudioFile(forReading: url),
           let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(max(file.length, 1))),
           (try? file.read(into: buffer)) != nil, buffer.frameLength > 0 {
            source.buffer = buffer
            format = file.processingFormat
        }
        if node.engine == nil { engine.attach(node) }
        // The environment mixes mono and stereo inputs; wider sounds go straight to the main mixer.
        if engine.outputConnectionPoints(for: node, outputBus: 0).isEmpty {
            if (format?.channelCount ?? 2) <= 2 {
                engine.connect(node, to: [AVAudioConnectionPoint(node: environment, bus: environment.nextAvailableInputBus)],
                               fromBus: 0, format: format)
            } else {
                engine.connect(node, to: engine.mainMixerNode, format: format)
            }
        }
        return source
    }

    /// Stops the node and takes it out of the engine.
    private func release(_ source: Source, from engine: AVAudioEngine) {
        if let player = source.node as? AVAudioPlayerNode, source.node.engine === engine, engine.isRunning { player.stop() }
        if source.node.engine === engine { engine.detach(source.node) }
    }

    /// Gives the engine node the audio node's volume, pan, rate and place.
    private func mix(_ node: AVAudioNode, audio: SpriteGraph.AudioNode, in scene: SpriteGraph.Scene) {
        guard let mixing = node as? AVAudioMixing else { return }
        mixing.volume = audio.volume
        mixing.pan = max(-1, min(1, audio.stereoPan))
        mixing.rate = max(0.5, min(2, audio.playbackRate))
        if audio.isPositional, let parent = audio.parent {
            let place = parent.convert(audio.position, to: scene)
            mixing.position = AVAudio3DPoint(x: place.x, y: place.y, z: 0)
        }
    }

    /// Starts, pauses or stops a player node as the voice asks. Players only run while the
    /// engine does, so a voice waits until it is started.
    private func play(_ source: Source, voice: AudioVoice, ownsFile: Bool, engine: AVAudioEngine) {
        guard let player = source.node as? AVAudioPlayerNode, engine.isRunning else { return }
        switch voice.state {
        case .stopped:
            if source.playing || player.isPlaying { player.stop() }
            source.playing = false
        case .paused:
            if player.isPlaying { player.pause() }
        case .playing:
            if ownsFile {
                guard let buffer = source.buffer else { return }
                if source.startCount != voice.startCount || !source.playing {
                    player.stop()
                    let start = voice.startCount
                    if voice.loops {
                        player.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
                    } else {
                        player.scheduleBuffer(buffer, at: nil, options: [], completionCallbackType: .dataPlayedBack) { [weak source] _ in
                            source?.finish(start)
                        }
                    }
                    source.startCount = start
                }
            }
            source.playing = true
            if !player.isPlaying { player.play() }
        }
    }
}

/// Gives the scene's video nodes their frames from AVPlayer.
final class SKAVVideoOutput: SceneVideoOutput {
    private final class Item {
        let player: AVPlayer
        let output: AVPlayerItemVideoOutput
        var texture: Texture?
        let ownsPlayer: Bool
        init(player: AVPlayer, output: AVPlayerItemVideoOutput, ownsPlayer: Bool) { self.player = player; self.output = output; self.ownsPlayer = ownsPlayer }
    }
    private var items: [ObjectIdentifier: Item] = [:]

    func update(_ videos: [VideoPlayback]) -> [ObjectIdentifier: VideoFrame] {
        let live = Set(videos.map(\.id))
        for (id, item) in items where !live.contains(id) {
            if item.ownsPlayer { item.player.pause() }
            items[id] = nil
        }
        var frames: [ObjectIdentifier: VideoFrame] = [:]
        for video in videos {
            guard let item = item(for: video) else { continue }
            let player = item.player
            if video.isPlaying {
                if player.rate != video.rate { player.rate = video.rate }
            } else if player.rate != 0 {
                player.pause()
            }
            let now = player.currentTime().seconds
            if now.isFinite, abs(now - video.time) > 0.3, item.ownsPlayer {
                player.seek(to: CMTime(seconds: video.time, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero)
            }
            let itemTime = player.currentTime()
            let fresh = item.output.hasNewPixelBuffer(forItemTime: itemTime)
            guard fresh || item.texture == nil, let buffer = item.output.copyPixelBuffer(forItemTime: itemTime, itemTimeForDisplay: nil),
                  let pixels = Self.pixels(of: buffer) else { continue }
            if let existing = item.texture, existing.textureSize == pixels.size {
                TextureStore.shared.replace(existing, with: pixels)
            } else {
                if let old = item.texture { TextureStore.shared.remove(old) }
                item.texture = TextureStore.shared.register(pixels)
            }
            let seconds = player.currentItem?.duration.seconds ?? 0
            let presentation = player.currentItem?.presentationSize ?? .zero
            let size = presentation.width > 0 ? Vector2(Float(presentation.width), Float(presentation.height)) : pixels.size
            frames[video.id] = VideoFrame(texture: item.texture!, size: size, duration: seconds.isFinite ? seconds : 0)
        }
        return frames
    }

    private func item(for video: VideoPlayback) -> Item? {
        if let existing = items[video.id] { return existing }
        let player: AVPlayer, owns: Bool
        if let supplied = SKMediaSources.shared.player(for: video.fileName) {
            player = supplied; owns = false
        } else if let url = SKMediaSources.shared.url(for: video.fileName) {
            player = AVPlayer(url: url); owns = true
        } else { return nil }
        let output = AVPlayerItemVideoOutput(pixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
        player.currentItem?.add(output)
        let item = Item(player: player, output: output, ownsPlayer: owns)
        items[video.id] = item
        return item
    }

    /// Converts a BGRA pixel buffer to premultiplied RGBA pixels.
    static func pixels(of buffer: CVPixelBuffer) -> PixelBuffer? {
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(buffer) else { return nil }
        let width = CVPixelBufferGetWidth(buffer), height = CVPixelBufferGetHeight(buffer), stride = CVPixelBufferGetBytesPerRow(buffer)
        guard width > 0, height > 0 else { return nil }
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        for y in 0..<height {
            let row = base.advanced(by: y * stride).assumingMemoryBound(to: UInt8.self)
            for x in 0..<width {
                let o = (y * width + x) * 4
                bytes[o] = row[x * 4 + 2]; bytes[o + 1] = row[x * 4 + 1]; bytes[o + 2] = row[x * 4]
            }
        }
        return PixelBuffer(width: width, height: height, pixels: bytes)
    }
}
