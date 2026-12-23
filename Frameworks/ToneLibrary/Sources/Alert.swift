import AVFAudio
import Foundation
import ToneLibraryPrivate

/// A sound file that AVFAudio plays.
private final class FilePlayer: NSObject, TonePlayer, AVAudioPlayerDelegate {
    private let file: URL
    private var player: AVAudioPlayer?, ended: (@Sendable () -> Void)?

    init(_ file: URL) { self.file = file }

    func start(repeats: Bool, volume: Float, ended: @escaping @Sendable () -> Void) -> Bool {
        guard let player = try? AVAudioPlayer(contentsOf: file) else { return false }
        (self.player, self.ended) = (player, ended)
        player.delegate = self
        player.numberOfLoops = repeats ? -1 : 0
        player.volume = volume
        return player.play()
    }
    func stop() {
        player?.delegate = nil
        player?.stop()
        player = nil
    }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) { ended?() }
}

@objc @implementation
extension TLAlert {
    let configuration: TLAlertConfiguration
    private final let playback = AlertPlayback()

    @objc(alertWithConfiguration:)
    class func alert(with configuration: TLAlertConfiguration) -> Self? { TLAlert(playing: configuration).map { unsafeDowncast($0, to: self) } }

    @objc(initPlayingConfiguration:) fileprivate init?(playing configuration: TLAlertConfiguration) {
        self.configuration = configuration
        super.init()
        configuration.isInUse = true
        // QUIRK: there are no silent alerts. Observed on macOS 27.0; testAlerts in Tests/main.swift pins it.
        if configuration.externalToneFileURL == nil && toneIdentifier == nil { return nil }
    }
    @objc(initWithType:)
    convenience init?(type: TLAlertType) { self.init(playing: TLAlertConfiguration(type: type)) }

    var type: TLAlertType { configuration.type }
    // QUIRK: a tone that doesn't exist gives way to the type's, and silence has none. Observed on macOS 27.0; testAlerts in
    // Tests/main.swift pins it.
    var toneIdentifier: String? {
        let own = configuration.toneIdentifier
        let tone = tones.tone(own).isValid ? own : AlertKinds.currentTone(type.rawValue)
        return tone == TLToneIdentifierNone ? nil : tone
    }

    func play() { play(completionHandler: nil) }
    @objc(playWithCompletionHandler:)
    func play(completionHandler: ((TLAlertPlaybackCompletionType, (any Error)?) -> Void)?) {
        let file = configuration.externalToneFileURL ?? toneIdentifier.flatMap { tones.tone($0).path }.map { URL(fileURLWithPath: $0) }
        playback.play(file.map(FilePlayer.init), repeats: configuration.shouldRepeat, volume: configuration.audioVolume, maximumDuration: configuration.maximumDuration,
                      handler: completionHandler.map { handler in { ending in handler(TLAlertPlaybackCompletionType(rawValue: ending.rawValue)!, nil) } })
    }
    func stop() { playback.stop() }
}
