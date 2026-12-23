import Foundation
import MobileTimerPrivate
import ToneLibrary

private func key(_ category: MTSoundCategory) -> String { "MobileTimerDefaultSound-\(category.rawValue)" }

@objc @implementation
extension MTSound {
    let soundType: MTSoundType
    let toneIdentifier: String?
    let mediaItemIdentifier: NSNumber?
    let vibrationIdentifier: String?
    let soundVolume: NSNumber?

    @objc(privateInitWithType:tone:song:vibration:volume:)
    fileprivate init(type: MTSoundType, tone: String?, song: NSNumber?, vibration: String?, volume: NSNumber?) {
        (soundType, toneIdentifier, mediaItemIdentifier, vibrationIdentifier, soundVolume) = (type, tone, song, vibration, volume)
        super.init()
    }
    public override convenience init() { self.init(type: .tone, tone: nil, song: nil, vibration: nil, volume: nil) }

    @objc(toneSoundWithIdentifier:vibrationIdentifer:volume:)
    class func toneSound(withIdentifier identifier: String?, vibrationIdentifer vibrationIdentifier: String?, volume: NSNumber?) -> Self {
        unsafeDowncast(MTSound(type: .tone, tone: identifier, song: nil, vibration: vibrationIdentifier, volume: volume), to: self)
    }
    @objc(songSoundWithIdentifier:vibrationIdentifier:volume:)
    class func songSound(withIdentifier identifier: NSNumber?, vibrationIdentifier: String?, volume: NSNumber?) -> Self {
        unsafeDowncast(MTSound(type: .song, tone: nil, song: identifier, vibration: vibrationIdentifier, volume: volume), to: self)
    }

    @objc(defaultSoundForCategory:)
    class func defaultSound(for category: MTSoundCategory) -> MTSound {
        if let saved = UserDefaults.standard.data(forKey: key(category)), let record = try? PropertyListDecoder().decode(SoundRecord.self, from: saved) {
            return MTSound(record)
        }
        let type: TLAlertType? = switch category {
        case .alarm: .alarm
        case .timer: .timer
        default: nil
        }
        return MTSound(SoundRecord(tone: type.flatMap { TLToneManager.shared().defaultToneIdentifier(for: $0) }))
    }
    @objc(setDefaultSound:forCategory:)
    class func setDefault(_ sound: MTSound?, for category: MTSoundCategory) {
        UserDefaults.standard.set(sound.flatMap { try? PropertyListEncoder().encode($0.record) }, forKey: key(category))
    }
    @objc(descriptionForCategory:)
    class func description(for category: MTSoundCategory) -> String {
        switch category {
        case .alarm: "Alarm"
        case .timer: "Timer"
        case .goToSleep: "GoToSleep"
        case .wakeUp: "WakeUp"
        @unknown default: "Unknown"
        }
    }

    func isSilent() -> Bool { soundType == .tone && toneIdentifier == "<none>" }
    @objc(soundByUpdatingVolume:)
    func updatingVolume(_ volume: NSNumber?) -> MTSound {
        MTSound(type: soundType, tone: toneIdentifier, song: mediaItemIdentifier, vibration: vibrationIdentifier, volume: volume)
    }
    @objc(soundByUpdatingVibrationIdentifier:)
    func updatingVibrationIdentifier(_ vibrationIdentifier: String?) -> MTSound {
        MTSound(type: soundType, tone: toneIdentifier, song: mediaItemIdentifier, vibration: vibrationIdentifier, volume: soundVolume)
    }

    @objc(isEqualToSound:)
    func isEqual(to sound: MTSound?) -> Bool { sound?.record == record }
    public override func isEqual(_ object: Any?) -> Bool { isEqual(to: object as? MTSound) }
    public override var hash: Int { toneIdentifier.hashValue ^ mediaItemIdentifier.hashValue }
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any { self }
    public override var description: String { "<MTSound: \(toneIdentifier ?? mediaItemIdentifier?.stringValue ?? "usual"), volume \(soundVolume?.stringValue ?? "usual")>" }
}

extension MTSound {
    var record: SoundRecord {
        SoundRecord(tone: toneIdentifier, song: mediaItemIdentifier?.uint64Value, vibration: vibrationIdentifier, volume: soundVolume?.doubleValue)
    }
    convenience init(_ record: SoundRecord) {
        self.init(type: record.song == nil ? .tone : .song, tone: record.tone, song: record.song.map { NSNumber(value: $0) }, vibration: record.vibration,
                  volume: record.volume.map { NSNumber(value: $0) })
    }
}
