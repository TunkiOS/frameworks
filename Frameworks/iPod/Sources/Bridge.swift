import Foundation
import iPodPrivate

@_cdecl("PodIsPod") func isPod(_ vendor: NSString?, _ model: NSString?) -> ObjCBool {
    ObjCBool(DeviceIdentity.isPod(vendor: vendor as String?, model: model as String?))
}
@_cdecl("PodNumberOfSerial") func number(ofSerial serial: NSString) -> UInt64 { DeviceIdentity.number(serial: serial as String) }

private final class PreferencesBox: NSObject {
    var preferences: PodPreferences
    init(_ preferences: PodPreferences) { self.preferences = preferences }
}
private func box(_ object: AnyObject) -> PreferencesBox { unsafeDowncast(object, to: PreferencesBox.self) }
private let lock = NSLock()
nonisolated(unsafe) private var store = PreferenceStore()

@_cdecl("PodPreferencesCreate") func preferencesCreate(_ identifier: UInt64) -> Unmanaged<AnyObject> { .passRetained(PreferencesBox(lock.withLock { store[identifier] })) }
@_cdecl("PodPreferencesKeep") func preferencesKeep(_ object: AnyObject, _ identifier: UInt64) {
    let preferences = box(object).preferences
    lock.withLock { store[identifier] = preferences }
}
@_cdecl("PodPreferencesGet") func preferencesGet(_ object: AnyObject, _ key: Int) -> Int32 { box(object).preferences[key].map { Int32($0) } ?? -1 }
@_cdecl("PodPreferencesSet") func preferencesSet(_ object: AnyObject, _ key: Int, _ value: UInt8) { box(object).preferences[key] = value }
