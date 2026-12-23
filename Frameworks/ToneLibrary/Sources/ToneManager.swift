import Foundation
import ToneLibraryPrivate

private nonisolated(unsafe) let manager = TLToneManager()

/// The tones beside this library, or else where the system keeps its own.
let tones: ToneCatalog = {
    let system = "/System/Library/PrivateFrameworks/ToneLibrary.framework/Resources"
    let own = Bundle(for: TLToneManager.self).resourcePath ?? system
    return ToneCatalog(folder: FileManager.default.fileExists(atPath: own + "/Ringtones") ? own : system)
}()

@objc @implementation
extension TLToneManager {
    @objc(sharedToneManager)
    class func shared() -> Self { unsafeDowncast(manager, to: self) }

    var defaultRingtoneIdentifier: String { "<default>" }

    @objc(defaultToneIdentifierForAlertType:)
    func defaultToneIdentifier(for type: TLAlertType) -> String? { AlertKinds.usualTone(type.rawValue) }
    @objc(currentToneIdentifierForAlertType:)
    func currentToneIdentifier(for type: TLAlertType) -> String? { AlertKinds.currentTone(type.rawValue) }

    @objc(toneWithIdentifierIsValid:)
    func tone(withIdentifierIsValid identifier: String?) -> Bool { tones.tone(identifier).isValid }
    @objc(nameForToneIdentifier:)
    func name(forToneIdentifier identifier: String?) -> String? { tones.tone(identifier).name }
    @objc(filePathForToneIdentifier:)
    func filePath(forToneIdentifier identifier: String?) -> String? { tones.tone(identifier).path }
}
