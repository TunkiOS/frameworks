#if os(macOS)
import AVFAudio
import Foundation
import ObjectiveC

/// Sounds registered by name. Held strongly, as a registered sound stays
/// findable until it is given another name.
nonisolated(unsafe) private var registeredSounds: [String: NSSound] = [:]

/// The extensions of the sound files looked for by name.
private let soundExtensions = ["aiff", "aif", "aifc", "wav", "caf", "mp3", "m4a"]

/// The pasteboard type a sound is written under.
private let soundPasteboardType = "com.apple.cocoa.pasteboard.sound"

/// Hears the audio player finish and tells the sound.
private final class SoundPlayerObserver: NSObject, AVAudioPlayerDelegate {
    weak var sound: NSSound?

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        sound?.playerFinished(successfully: flag)
    }
}

/// Where a sound came from, which is what an archive keeps.
private enum SoundSource {
    case url(URL)
    case data(Data)
}

private final class SoundState {
    var player: AVAudioPlayer?
    var source = SoundSource.data(Data())
    var name: String?
    weak var delegate: NSSoundDelegate?
    var playing = false
    var paused = false
    var volume: Float = 1
    var loops = false
    var deviceIdentifier: String?
    var decodedName: String?
    let observer = SoundPlayerObserver()
}

@objc @implementation
extension NSSound {
    @nonobjc private var sound = SoundState()

    /// The registered sound of the name, else a sound file of that name in
    /// the application's bundle, the user's sounds or the system's,
    /// registered under the name once found.
    @nonobjc static func registeredOrFound(named name: String) -> NSSound? {
        if let registered = registeredSounds[name] { return registered }
        guard let url = Self.soundFile(named: name), let found = NSSound(contentsOf: url, byReference: true) else { return nil }
        _ = found.setName(name)
        return found
    }

    /// The first sound file of the name, by any of the audio extensions.
    @nonobjc private static func soundFile(named name: String) -> URL? {
        if let path = Bundle.main.path(forSoundResource: name) { return URL(fileURLWithPath: path) }
        let home = FileManager.default.homeDirectoryForCurrentUser
        let folders = [home.appendingPathComponent("Library/Sounds"), URL(fileURLWithPath: "/Library/Sounds"),
                       URL(fileURLWithPath: "/Network/Library/Sounds"), URL(fileURLWithPath: "/System/Library/Sounds")]
        for folder in folders {
            for pathExtension in soundExtensions {
                let candidate = folder.appendingPathComponent(name).appendingPathExtension(pathExtension)
                if FileManager.default.fileExists(atPath: candidate.path) { return candidate }
            }
        }
        return nil
    }

    /// A sound from the file, nil when it is not audio the player reads.
    @objc(initWithContentsOfURL:byReference:) convenience init?(contentsOf url: URL, byReference byRef: Bool) {
        guard let player = try? AVAudioPlayer(contentsOf: url) else { return nil }
        self.init()
        sound.source = .url(url)
        adopt(player)
    }

    /// A sound from the file at the path.
    @objc(initWithContentsOfFile:byReference:) convenience init?(contentsOfFile path: String, byReference byRef: Bool) {
        self.init(contentsOf: URL(fileURLWithPath: path), byReference: byRef)
    }

    /// A sound from audio data, nil when the player cannot read it.
    @objc(initWithData:) convenience init?(data: Data) {
        guard let player = try? AVAudioPlayer(data: data) else { return nil }
        self.init()
        sound.source = .data(data)
        adopt(player)
    }

    /// The sound archived on the pasteboard.
    @objc(initWithPasteboard:) convenience init?(pasteboard: NSPasteboard) {
        guard let data = pasteboard.data(forType: NSPasteboard.PasteboardType(soundPasteboardType)),
              let archived = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSSound.self, from: data) else { return nil }
        self.init()
        sound.source = archived.sound.source
        sound.volume = archived.sound.volume
        sound.loops = archived.sound.loops
        if let player = archived.sound.player { adopt(player) }
    }

    @nonobjc private final func adopt(_ player: AVAudioPlayer) {
        sound.player = player
        sound.observer.sound = self
        player.delegate = sound.observer
        player.volume = sound.volume
        player.numberOfLoops = sound.loops ? -1 : 0
        player.prepareToPlay()
    }

    /// Registers the sound under the name, taking it from any name it had;
    /// NO when another sound has the name. Nil unregisters it.
    @objc(setName:) func setName(_ string: NSSound.Name?) -> Bool {
        if let string, let holder = registeredSounds[string], holder !== self { return false }
        if let old = sound.name, registeredSounds[old] === self { registeredSounds[old] = nil }
        sound.name = string
        if let string { registeredSounds[string] = self }
        return true
    }

    /// The registered name.
    @objc var name: NSSound.Name? { sound.name }

    /// Whether the pasteboard holds a sound.
    @objc(canInitWithPasteboard:) class func canInit(with pasteboard: NSPasteboard) -> Bool {
        pasteboard.availableType(from: [NSPasteboard.PasteboardType(soundPasteboardType)]) != nil
    }

    /// The audio types the player reads, as the system lists them.
    @objc class var soundUnfilteredTypes: [String] {
        ["public.aiff-audio", "public.aifc-audio", "com.microsoft.waveform-audio", "public.ulaw-audio", "public.mp3",
         "com.apple.protected-mpeg-4-audio", "public.mpeg-4-audio", "com.apple.coreaudio-format", soundPasteboardType]
    }

    /// Archives the sound onto the pasteboard.
    @objc(writeToPasteboard:) func write(to pasteboard: NSPasteboard) {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: self, requiringSecureCoding: true) else { return }
        let type = NSPasteboard.PasteboardType(soundPasteboardType)
        pasteboard.addTypes([type], owner: nil)
        pasteboard.setData(data, forType: type)
    }

    // MARK: Playing

    /// Starts from where it is; NO when it is playing or cannot.
    @objc func play() -> Bool {
        guard !sound.playing, let player = sound.player, player.play() else { return false }
        sound.playing = true
        sound.paused = false
        return true
    }

    /// Pauses a playing sound.
    /// QUIRK: a paused sound still answers that it is playing, and pausing
    /// twice answers YES, as the system did on macOS 27.0.1; pinned by SoundTests.
    @objc func pause() -> Bool {
        guard sound.playing, let player = sound.player else { return false }
        player.pause()
        sound.paused = true
        return true
    }

    /// Goes on with a paused sound.
    @objc func resume() -> Bool {
        guard sound.playing, let player = sound.player else { return false }
        sound.paused = false
        return player.play()
    }

    /// Stops and goes back to the start; the delegate hears it did not finish.
    @objc func stop() -> Bool {
        guard let player = sound.player else { return false }
        let wasPlaying = sound.playing
        player.stop()
        player.currentTime = 0
        sound.playing = false
        sound.paused = false
        if wasPlaying { tellDelegate(finished: false) }
        return true
    }

    /// Called by the player's observer at the end.
    @nonobjc final func playerFinished(successfully flag: Bool) {
        sound.playing = false
        sound.paused = false
        tellDelegate(finished: flag)
    }

    @nonobjc private final func tellDelegate(finished: Bool) {
        guard let delegate = sound.delegate as? NSObject else { return }
        let selector = NSSelectorFromString("sound:didFinishPlaying:")
        guard delegate.responds(to: selector), let method = class_getMethodImplementation(type(of: delegate), selector) else { return }
        typealias Finished = @convention(c) (AnyObject, Selector, NSSound, Bool) -> Void
        let send = { unsafeBitCast(method, to: Finished.self)(delegate, selector, self, finished) }
        if Thread.isMainThread { send() } else { DispatchQueue.main.async(execute: send) }
    }

    /// Whether the sound is playing; paused counts.
    @objc(playing) var isPlaying: Bool {
        @objc(isPlaying) get { sound.playing }
    }

    /// Told when the sound finishes.
    @objc weak var delegate: NSSoundDelegate? {
        get { sound.delegate }
        set { sound.delegate = newValue }
    }

    /// The length in seconds.
    @objc var duration: TimeInterval { sound.player?.duration ?? 0 }

    /// How loud, from 0 to 1.
    @objc var volume: Float {
        get { sound.volume }
        set {
            sound.volume = newValue
            sound.player?.volume = newValue
        }
    }

    /// Where playing is.
    @objc var currentTime: TimeInterval {
        get { sound.player?.currentTime ?? 0 }
        set { sound.player?.currentTime = newValue }
    }

    /// Whether the sound starts again at the end.
    @objc var loops: Bool {
        get { sound.loops }
        set {
            sound.loops = newValue
            sound.player?.numberOfLoops = newValue ? -1 : 0
        }
    }

    /// The output device's identifier; nil plays on the default device.
    @objc var playbackDeviceIdentifier: NSSound.PlaybackDeviceIdentifier? {
        get { sound.deviceIdentifier }
        set { sound.deviceIdentifier = newValue }
    }

    // MARK: Copying and coding

    /// An unnamed sound of the same audio and settings.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy: NSSound?
        switch sound.source {
        case let .url(url): copy = NSSound(contentsOf: url, byReference: true)
        case let .data(data): copy = NSSound(data: data)
        }
        let made = copy ?? NSSound()
        made.volume = volume
        made.loops = loops
        return made
    }

    /// Archives are secure.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the name, or else the file's URL or the data, with the volume and looping.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let name = sound.name {
            coder.encode(name as NSString, forKey: "NSName")
        } else {
            switch sound.source {
            case let .url(url): coder.encode(url.absoluteString as NSString, forKey: "NSUrl")
            case let .data(data): coder.encode(data as NSData, forKey: "NSData")
            }
        }
        coder.encode(sound.loops, forKey: "NSSoundShouldLoop")
        coder.encode(sound.volume, forKey: "NSSoundVolume")
    }

    /// Reads a sound by name, URL or data.
    @objc(initWithCoder:) public required convenience init?(coder: NSCoder) {
        let found: NSSound?
        if let name = coder.decodeObject(of: NSString.self, forKey: "NSName") as String? {
            found = NSSound.registeredOrFound(named: name)
        } else if let text = coder.decodeObject(of: NSString.self, forKey: "NSUrl") as String?, let url = URL(string: text) {
            found = NSSound(contentsOf: url, byReference: true)
        } else if let data = coder.decodeObject(of: NSData.self, forKey: "NSData") as Data? {
            found = NSSound(data: data)
        } else {
            found = nil
        }
        guard let found else { return nil }
        self.init()
        sound.decodedName = found.sound.name
        sound.source = found.sound.source
        sound.volume = coder.containsValue(forKey: "NSSoundVolume") ? coder.decodeFloat(forKey: "NSSoundVolume") : 1
        sound.loops = coder.decodeBool(forKey: "NSSoundShouldLoop")
        if let player = found.sound.player { adopt(player) }
    }

    /// A sound archived by name decodes as the sound registered under it.
    /// QUIRK: unarchiving a named sound gives the very object registered
    /// under the name, as the system did on macOS 27.0.1; pinned by SoundTests.
    @objc(awakeAfterUsingCoder:) public override func awakeAfter(using coder: NSCoder) -> Any? {
        guard let name = sound.decodedName, let registered = registeredSounds[name] else { return self }
        return registered
    }

    // MARK: Pasteboards

    /// The type a sound is written under.
    @objc(writableTypesForPasteboard:) func writableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] {
        [NSPasteboard.PasteboardType(soundPasteboardType)]
    }

    /// The archived sound.
    @objc(pasteboardPropertyListForType:) func pasteboardPropertyList(forType type: NSPasteboard.PasteboardType) -> Any? {
        try? NSKeyedArchiver.archivedData(withRootObject: self, requiringSecureCoding: true)
    }

    /// The type a sound is read from.
    @objc(readableTypesForPasteboard:) class func readableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] {
        [NSPasteboard.PasteboardType(soundPasteboardType)]
    }
}

/// The entry NSSoundFactory.m uses.
extension NSSound {
    @objc(_appKitSoundNamed:) class func _appKitSound(named name: String) -> NSSound? { registeredOrFound(named: name) }
}

@objc(NSBundleSoundExtensions) @implementation
extension Bundle {
    /// The bundle's resource of the name with the first audio extension found.
    @objc(pathForSoundResource:) func path(forSoundResource name: NSSound.Name) -> String? {
        if !(name as NSString).pathExtension.isEmpty, let path = path(forResource: name, ofType: nil) { return path }
        for pathExtension in soundExtensions {
            if let path = path(forResource: name, ofType: pathExtension) { return path }
        }
        return nil
    }
}
#endif
