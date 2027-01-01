// Navigation Services' alerts in the 32-bit NavigationServices on Linux:
// Save Changes, Discard Changes and Review Changes. What each asks and its
// buttons are Graphite's; the Dialog Manager's standard alert, HIToolbox's,
// shows it and runs it.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import Foundation
import GraphiteCore
import GraphiteNavigation

// HIToolbox's.
@_silgen_name("StandardAlert")
private func standardAlert(_ type: Int16, _ error: UnsafeRawPointer?, _ explanation: UnsafeRawPointer?,
                           _ parameters: UnsafeRawPointer?, _ itemHit: UnsafeMutableRawPointer?) -> Int16

/// kAlertCautionAlert.
private let cautionAlert: Int16 = 2

/// A Pascal string in Mac OS Roman, its length byte first, with a question mark for what the encoding lacks.
func pascalBytes(_ text: String) -> [UInt8] {
    let characters = text.map { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }.joined().prefix(PascalString.maximumLength)
    return [UInt8(characters.count)] + characters
}

/// The text of a Str255, a length byte and that many characters of Mac OS Roman.
func pascalText(_ string: UnsafeRawPointer) -> String {
    let length = Int(string.load(as: UInt8.self))
    return MacRoman.decode(UnsafeRawBufferPointer(start: string + 1, count: length))
}

/// The text of a CFString, empty for none and for an object of another type.
func stringText(_ reference: UnsafeRawPointer?) -> String {
    guard let reference else { return "" }
    let value = Unmanaged<CFTypeRef>.fromOpaque(reference).takeUnretainedValue()
    guard CFGetTypeID(value) == CFStringGetTypeID() else { return "" }
    // A bit cast, not a downcast: the portable Core Foundation's strings are instances of a bridged class.
    let text = unsafeBitCast(value, to: CFString.self)
    let length = CFStringGetLength(text)
    var characters = [UniChar](repeating: 0, count: length)
    CFStringGetCharacters(text, CFRangeMake(0, length), &characters)
    return String(utf16CodeUnits: characters, count: length)
}

/// Shows an alert and runs it until a button ends it; the action of that button. An alert that can't be shown
/// is a cancel, which loses nothing.
func ask(_ alert: NavAlert) -> NavUserAction {
    let message = pascalBytes(alert.message), explanation = pascalBytes(alert.explanation)
    let defaultTitle = pascalBytes(alert.defaultButton.title), cancelTitle = pascalBytes(alert.cancelButton.title)
    let otherTitle = alert.otherButton.map { pascalBytes($0.title) }
    var hit: Int16 = 0
    let result = message.withUnsafeBytes { message in
        explanation.withUnsafeBytes { explanation in
            defaultTitle.withUnsafeBytes { defaultTitle in
                cancelTitle.withUnsafeBytes { cancelTitle in
                    (otherTitle ?? []).withUnsafeBytes { otherTitle in
                        // An AlertStdAlertParamRec: not movable, no help button and no filter, then the three
                        // buttons' titles at 6, 10 and 14, the default item at 18 and the cancel item at 20.
                        var parameters = [UInt8](repeating: 0, count: 24)
                        return parameters.withUnsafeMutableBytes { parameters in
                            parameters.storeBytes(of: UInt(bitPattern: defaultTitle.baseAddress), toByteOffset: 6, as: UInt.self)
                            parameters.storeBytes(of: UInt(bitPattern: cancelTitle.baseAddress), toByteOffset: 10, as: UInt.self)
                            parameters.storeBytes(of: alert.otherButton == nil ? 0 : UInt(bitPattern: otherTitle.baseAddress),
                                                  toByteOffset: 14, as: UInt.self)
                            parameters.storeBytes(of: 1, toByteOffset: 18, as: Int16.self)
                            parameters.storeBytes(of: 2, toByteOffset: 20, as: Int16.self)
                            return standardAlert(cautionAlert, message.baseAddress, explanation.baseAddress, parameters.baseAddress, &hit)
                        }
                    }
                }
            }
        }
    }
    return result == 0 ? alert.action(forItem: Int(hit)) : .cancel
}
#endif
