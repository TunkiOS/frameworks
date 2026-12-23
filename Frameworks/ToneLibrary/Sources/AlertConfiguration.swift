import Foundation
import ToneLibraryPrivate

@objc @implementation
extension TLAlertConfiguration {
    let type: TLAlertType
    var topic: String? { willSet { requireChangeable() } }
    var toneIdentifier: String? { willSet { requireChangeable() } }
    var externalToneFileURL: URL? {
        get { file as URL? }
        set { requireChangeable(); file = newValue as NSURL? }
    }
    var audioVolume: Float {
        get { volume ?? 1 }
        set { requireChangeable(); volume = newValue }
    }
    var _hasCustomAudioVolume: Bool { volume != nil }
    @objc(forPreview) var isForPreview: Bool { @objc(isForPreview) get { preview } @objc(setForPreview:) set { requireChangeable(); preview = newValue } }
    var maximumDuration: TimeInterval = 0 { willSet { requireChangeable() } }
    var shouldRepeat: Bool { willSet { requireChangeable() } }
    var shouldIgnoreRingerSwitch = false { willSet { requireChangeable() } }

    private final var file: NSURL?
    private final var volume: Float?
    private final var preview = false
    /// Whether an alert was made of it.
    @nonobjc final var isInUse = false

    // QUIRK: a configuration that an alert was made of raises when it is changed. Observed on macOS 27.0; testInUse in Tests/main.swift
    // pins it.
    private final func requireChangeable() {
        guard isInUse else { return }
        NSException(name: .internalInconsistencyException, reason: "An alert uses this configuration. Change a copy of it.").raise()
    }

    @objc(initWithType:)
    init(type: TLAlertType) {
        self.type = type
        shouldRepeat = AlertKinds.repeats(type.rawValue)
        super.init()
    }
    public override convenience init() { self.init(type: .none) }

    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = TLAlertConfiguration(type: type)
        (copy.topic, copy.toneIdentifier, copy.file, copy.volume, copy.preview) = (topic, toneIdentifier, file, volume, preview)
        (copy.maximumDuration, copy.shouldRepeat, copy.shouldIgnoreRingerSwitch) = (maximumDuration, shouldRepeat, shouldIgnoreRingerSwitch)
        return copy
    }
    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? TLAlertConfiguration else { return false }
        return type == other.type && topic == other.topic && toneIdentifier == other.toneIdentifier && file == other.file && volume == other.volume
            && preview == other.preview && maximumDuration == other.maximumDuration && shouldRepeat == other.shouldRepeat
            && shouldIgnoreRingerSwitch == other.shouldIgnoreRingerSwitch
    }
    public override var hash: Int { type.rawValue ^ toneIdentifier.hashValue }
}
