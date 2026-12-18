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

/// A message with the time it happened or is to happen, in host ticks (zero meaning now).
struct TimedMessage {
    var time: UInt64
    var bytes: [UInt8]
}

/// Splits a MIDI 1.0 byte stream into complete messages: each channel or system message is one entry, and a system exclusive message is one entry whatever its length. Running status is understood. Bytes that cannot start a message are dropped. An unfinished system exclusive message is returned as it stands.
func splitMessages(_ data: [UInt8]) -> [[UInt8]] {
    var result: [[UInt8]] = []
    var index = 0
    var running: UInt8 = 0
    while index < data.count {
        let status = data[index]
        if status == 0xF0 {
            var end = index + 1
            while end < data.count, data[end] < 0x80 { end += 1 }
            if end < data.count, data[end] == 0xF7 { end += 1 }
            result.append(Array(data[index..<end]))
            index = end
            running = 0
            continue
        }
        var head = status
        var start = index
        if status < 0x80 {
            guard running != 0 else { index += 1; continue }
            head = running
            start = index - 1
        }
        let length = messageLength(head)
        if length == 0 { index += 1; continue }
        let available = start == index ? length : length - 1
        guard index + available <= data.count else { break }
        var message = [head]
        message.append(contentsOf: data[(start == index ? index + 1 : index)..<(index + available)])
        result.append(message)
        if head < 0xF0 { running = head } else if head < 0xF8 { running = 0 }
        index += available
    }
    return result
}

/// The length in bytes of a message that starts with a status byte, or zero when it has no fixed length.
func messageLength(_ status: UInt8) -> Int {
    switch status {
    case 0x80..<0xC0, 0xE0..<0xF0, 0xF2: return 3
    case 0xC0..<0xE0, 0xF1, 0xF3: return 2
    case 0xF4, 0xF5, 0xF0, 0xF7: return 0
    default: return status >= 0xF6 ? 1 : 0
    }
}

/// How many words a Universal MIDI Packet message of a type takes.
func wordCount(forType type: UInt32) -> Int {
    switch type {
    case 0x0, 0x1, 0x2, 0x6, 0x7: return 1
    case 0x3, 0x4, 0x8, 0x9, 0xA: return 2
    case 0xB, 0xC: return 3
    default: return 4
    }
}

/// Widens a value of `from` bits to `to` bits so that zero, the middle and the maximum stay where they belong.
func scaleUp(_ value: UInt32, from: Int, to: Int) -> UInt32 {
    let shift = to - from
    var scaled = value << UInt32(shift)
    let center = UInt32(1) << UInt32(from - 1)
    if value <= center { return scaled }
    let repeatBits = from - 1
    var pattern = value & (center - 1)
    pattern = shift > repeatBits ? pattern << UInt32(shift - repeatBits) : pattern >> UInt32(repeatBits - shift)
    while pattern != 0 {
        scaled |= pattern
        pattern >>= UInt32(repeatBits)
    }
    return scaled
}

/// Turns MIDI 1.0 messages into Universal MIDI Packet messages for a protocol; each result is the words of one message, or of one piece of a system exclusive message.
func umpWords(for message: [UInt8], protocolID: Int32, group: UInt32 = 0) -> [[UInt32]] {
    guard let status = message.first else { return [] }
    let g = (group & 0xF) << 24
    if status == 0xF0 {
        var body = Array(message.dropFirst())
        if body.last == 0xF7 { body.removeLast() }
        var pieces: [[UInt32]] = []
        var offset = 0
        repeat {
            let count = min(6, body.count - offset)
            let first = offset == 0
            let last = offset + count >= body.count
            let kind: UInt32 = first && last ? 0 : first ? 1 : last ? 3 : 2
            var chunk = [UInt8](repeating: 0, count: 6)
            for i in 0..<count { chunk[i] = body[offset + i] & 0x7F }
            let word0 = UInt32(0x3) << 28 | g | kind << 20 | UInt32(count) << 16 | UInt32(chunk[0]) << 8 | UInt32(chunk[1])
            let word1 = UInt32(chunk[2]) << 24 | UInt32(chunk[3]) << 16 | UInt32(chunk[4]) << 8 | UInt32(chunk[5])
            pieces.append([word0, word1])
            offset += max(count, 1)
        } while offset < body.count
        return pieces
    }
    if status >= 0xF0 {
        let d1 = message.count > 1 ? UInt32(message[1]) : 0
        let d2 = message.count > 2 ? UInt32(message[2]) : 0
        return [[UInt32(0x1) << 28 | g | UInt32(status) << 16 | d1 << 8 | d2]]
    }
    let kind = UInt32(status >> 4)
    let channel = UInt32(status & 0xF)
    let d1 = message.count > 1 ? UInt32(message[1] & 0x7F) : 0
    let d2 = message.count > 2 ? UInt32(message[2] & 0x7F) : 0
    if protocolID == 2 {
        var word0 = UInt32(0x4) << 28 | g | kind << 20 | channel << 16
        var word1: UInt32 = 0
        var effective = kind
        switch kind {
        case 0x8, 0x9:
            if kind == 0x9 && d2 == 0 { effective = 0x8; word1 = scaleUp(64, from: 7, to: 16) << 16 }
            else { word1 = scaleUp(d2, from: 7, to: 16) << 16 }
            word0 = UInt32(0x4) << 28 | g | effective << 20 | channel << 16 | d1 << 8
        case 0xA, 0xB:
            word0 |= d1 << 8
            word1 = scaleUp(d2, from: 7, to: 32)
        case 0xC:
            word1 = d1 << 24
        case 0xD:
            word1 = scaleUp(d1, from: 7, to: 32)
        default:
            word1 = scaleUp(d1 | d2 << 7, from: 14, to: 32)
        }
        return [[word0, word1]]
    }
    return [[UInt32(0x2) << 28 | g | kind << 20 | channel << 16 | d1 << 8 | d2]]
}

/// Turns Universal MIDI Packet words into MIDI 1.0 messages, joining the pieces of a system exclusive message. Messages with no MIDI 1.0 form are dropped. `pending` carries an unfinished system exclusive message from one call to the next.
func midi1Messages(fromWords words: [UInt32], pending: inout [UInt8]) -> [[UInt8]] {
    var result: [[UInt8]] = []
    var index = 0
    while index < words.count {
        let word = words[index]
        let type = word >> 28
        let size = wordCount(forType: type)
        guard index + size <= words.count else { break }
        defer { index += size }
        switch type {
        case 0x1:
            let status = UInt8((word >> 16) & 0xFF)
            let length = messageLength(status)
            var message = [status]
            if length > 1 { message.append(UInt8((word >> 8) & 0x7F)) }
            if length > 2 { message.append(UInt8(word & 0x7F)) }
            result.append(message)
        case 0x2:
            let status = UInt8((word >> 16) & 0xFF)
            var message = [status]
            message.append(UInt8((word >> 8) & 0x7F))
            if status >> 4 != 0xC && status >> 4 != 0xD { message.append(UInt8(word & 0x7F)) }
            result.append(message)
        case 0x3:
            let kind = (word >> 20) & 0xF
            let count = Int(min((word >> 16) & 0xF, 6))
            let all = [UInt8(truncatingIfNeeded: word >> 8), UInt8(truncatingIfNeeded: word),
                       UInt8(truncatingIfNeeded: words[index + 1] >> 24), UInt8(truncatingIfNeeded: words[index + 1] >> 16),
                       UInt8(truncatingIfNeeded: words[index + 1] >> 8), UInt8(truncatingIfNeeded: words[index + 1])]
            if kind == 0 || kind == 1 { pending = [0xF0] }
            pending.append(contentsOf: all[0..<count].map { $0 & 0x7F })
            if kind == 0 || kind == 3 {
                pending.append(0xF7)
                result.append(pending)
                pending = []
            }
        case 0x4:
            let status = UInt8(truncatingIfNeeded: (word >> 16) & 0xFF)
            let second = words[index + 1]
            let channel = status & 0xF
            let data1 = UInt8((word >> 8) & 0x7F)
            switch status >> 4 {
            case 0x8, 0x9:
                var velocity = UInt8(second >> 25)
                if status >> 4 == 0x9 && velocity == 0 { velocity = 1 }
                result.append([status, data1, velocity])
            case 0xA, 0xB:
                result.append([status, data1, UInt8(second >> 25)])
            case 0xC:
                result.append([status, UInt8((second >> 24) & 0x7F)])
            case 0xD:
                result.append([status, UInt8(second >> 25)])
            case 0xE:
                let bend = second >> 18
                result.append([0xE0 | channel, UInt8(bend & 0x7F), UInt8(bend >> 7)])
            default:
                break
            }
        default:
            break
        }
    }
    return result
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
