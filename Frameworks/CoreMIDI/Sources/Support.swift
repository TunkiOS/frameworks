import Foundation
import CoreFoundation

// Helpers the framework's objects share: the errors it reports, the host
// clock, and the conversions between MIDI 1.0 byte messages and Universal
// MIDI Packet words.

/// The status codes the MIDI functions return.
enum MIDIStatus {
    static let ok: Int32 = 0
    static let invalidClient: Int32 = -10830
    static let invalidPort: Int32 = -10831
    static let wrongEndpointType: Int32 = -10832
    static let noConnection: Int32 = -10833
    static let unknownEndpoint: Int32 = -10834
    static let unknownProperty: Int32 = -10835
    static let wrongPropertyType: Int32 = -10836
    static let noCurrentSetup: Int32 = -10837
    static let messageSendError: Int32 = -10838
    static let setupFormatError: Int32 = -10840
    static let objectNotFound: Int32 = -10842
    static let idNotUnique: Int32 = -10843
    static let notPermitted: Int32 = -10844
    static let unknown: Int32 = -10845
    /// What the system answers for a plain bad argument.
    static let paramError: Int32 = -50
}

/// The notification kinds, by the numbers MIDINotificationMessageID gives them.
enum NotificationID: Int32 {
    case setupChanged = 1, objectAdded, objectRemoved, propertyChanged, thruConnectionsChanged
}

/// Conversion between the platform's seconds and the host ticks of a MIDITimeStamp.
enum HostClock {
    private static let timebase: mach_timebase_info_data_t = {
        var info = mach_timebase_info_data_t()
        mach_timebase_info(&info)
        return info
    }()

    /// Host ticks now.
    static func now() -> UInt64 { mach_absolute_time() }

    /// How many ticks make a second.
    static var ticksPerSecond: Double { 1e9 * Double(timebase.denom) / Double(timebase.numer) }

    /// Ticks a given number of seconds long.
    static func ticks(seconds: Double) -> UInt64 { seconds <= 0 ? 0 : UInt64(seconds * ticksPerSecond) }

    /// Seconds a given number of ticks long.
    static func seconds(ticks: UInt64) -> Double { Double(ticks) / ticksPerSecond }
}

/// A Core Foundation string as a Swift string.
func text(_ raw: UnsafeRawPointer?) -> String? {
    guard let raw else { return nil }
    return Unmanaged<CFString>.fromOpaque(raw).takeUnretainedValue() as String
}

/// A Swift string as a Core Foundation string the caller owns.
func retainedString(_ value: String) -> UnsafeRawPointer {
    UnsafeRawPointer(Unmanaged.passRetained(value as CFString).toOpaque())
}

/// A hash of some text that does not change between runs, never zero.
func stableHash(_ value: String) -> Int32 {
    var hash: UInt32 = 2166136261
    for byte in value.utf8 {
        hash ^= UInt32(byte)
        hash = hash &* 16777619
    }
    let signed = Int32(bitPattern: hash)
    return signed == 0 ? 1 : signed
}
