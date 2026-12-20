import Darwin
import Foundation

// The part of HomeKit's Swift API that this library holds, the rest being
// in the framework: HMCharacteristicPropertySupportsEventNotification as a
// Swift string. The Swift declaration hides the framework's constant of
// the same name, so the constant is looked up by its symbol.

/// The characteristic property marking support for event notifications, as a
/// Swift string.
@available(iOS 8.0, watchOS 2.0, tvOS 10.0, macCatalyst 14.0, *)
@available(macOS, unavailable)
public var HMCharacteristicPropertySupportsEventNotification: String {
    // RTLD_DEFAULT: search every image in the process.
    guard let address = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "HMCharacteristicPropertySupportsEventNotification"),
          let string = address.load(as: NSString?.self) else {
        return "HMCharacteristicPropertySupportsEventNotification"
    }
    return string as String
}
