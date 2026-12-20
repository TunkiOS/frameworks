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

/// Plays the scene's audio nodes through AVAudioPlayer.
final class SKAVAudioOutput: SceneAudioOutput {
    private struct Voice { let player: AVAudioPlayer; var startCount: Int }
    private var voices: [ObjectIdentifier: Voice] = [:]
    private static var oneShots: [AVAudioPlayer] = []

    func update(_ list: [AudioVoice]) {
        let live = Set(list.map(\.id))
        for id in voices.keys where !live.contains(id) {
            voices[id]?.player.stop()
            voices[id] = nil
        }
        for voice in list {
            switch voice.state {
            case .stopped:
                voices[voice.id]?.player.stop()
                voices[voice.id] = nil
            case .paused:
                voices[voice.id]?.player.pause()
            case .playing:
                if let existing = voices[voice.id], existing.startCount != voice.startCount {
                    existing.player.stop()
                    voices[voice.id] = nil
                }
                if voices[voice.id] == nil {
                    guard let url = SKMediaSources.shared.url(for: voice.fileName), let player = try? AVAudioPlayer(contentsOf: url) else { continue }
                    player.enableRate = true
                    player.prepareToPlay()
                    voices[voice.id] = Voice(player: player, startCount: voice.startCount)
                }
                guard let player = voices[voice.id]?.player else { continue }
                player.numberOfLoops = voice.loops ? -1 : 0
                player.volume = voice.gain
                player.pan = voice.pan
                player.rate = max(voice.playbackRate, 0.5)
                if !player.isPlaying { player.play() }
            }
        }
    }

    func hasFinished(_ voice: AudioVoice) -> Bool {
        guard let existing = voices[voice.id], existing.startCount == voice.startCount else { return false }
        return !existing.player.isPlaying
    }

    /// Plays a sound file once, without a node.
    static func playOnce(_ fileName: String) {
        oneShots.removeAll { !$0.isPlaying }
        guard let url = SKMediaSources.shared.url(for: fileName), let player = try? AVAudioPlayer(contentsOf: url) else { return }
        oneShots.append(player)
        player.play()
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
