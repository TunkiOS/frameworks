import Foundation
import MobileTimerPrivate

/// The text of a length of time, which the caller releases, for `FormatTime`.
@_cdecl("MobileTimerLengthText")
func lengthText(_ seconds: Double, _ hasHours: UnsafeMutablePointer<ObjCBool>?, _ showsHundredths: ObjCBool) -> Unmanaged<NSString> {
    let length = LengthText(seconds)
    hasHours?.pointee = ObjCBool(length.hasHours)
    return .passRetained(length.text(showsHundredths: showsHundredths.boolValue) as NSString)
}
