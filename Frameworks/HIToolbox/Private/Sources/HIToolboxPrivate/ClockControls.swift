// The Control Manager's rules for clock controls: their flags, their data
// tags and how a held arrow repeats. The moment a clock shows, its fields
// and their editing are GraphiteControls'.

import GraphiteCore
import GraphiteControls

/// The data tags of a clock control.
public enum ClockTag {
    /// kControlClockLongDateTag: the date and time, a LongDateRec, fourteen
    /// SInt16s.
    public static let longDate: UInt32 = 0x6461_7465
    /// kControlClockAbsoluteTimeTag: the same as a CFAbsoluteTime.
    public static let absoluteTime: UInt32 = 0x6162_7374
    /// kControlClockAnimatingTag: a Boolean, kept and not acted on.
    public static let animating: UInt32 = 0x616E_696D

    /// The size of a LongDateRec.
    static let longDateSize = 28

    /// How a tag's data is kept.
    static func shape(of tag: UInt32) -> ControlDataTag.Shape {
        switch tag {
        case longDate: return .fixed(size: longDateSize)
        case absoluteTime: return .fixed(size: MemoryLayout<Double>.size)
        case animating: return .fixed(size: 1)
        default: return .unsupported
        }
    }
}

public extension ControlModel {

    /// Seconds from 1970 to the start of 2001, CFAbsoluteTime's zero.
    private static var absoluteTimeOrigin: Int64 { 978_307_200 }

    /// Whether the control is a clock.
    var isClock: Bool { control.clockType != nil }

    /// Takes a clock's flags: display only (1) and live (2). A live clock
    /// is display only too: this library never sets the system's clock.
    func setClockFlags(_ flags: UInt32) {
        control.isDisplayOnlyClock = flags & 1 != 0
        control.isLiveClock = flags & 2 != 0
    }

    /// Settles what the initial value of a control made from a definition
    /// ID says beside its value: a clock's flags, and its value is then 0.
    /// False for the kinds whose value it is.
    @discardableResult
    func takeInitialClockValue(_ value: Int16) -> Bool {
        guard isClock else { return false }
        setClockFlags(UInt32(UInt16(bitPattern: value)))
        control.minimum = 0
        control.maximum = 0
        control.value = 0
        return true
    }

    /// The date as GetControlData gives it; nil for a control that isn't a
    /// clock and for a tag kept as it was set.
    func clockData(for tag: UInt32) -> [UInt8]? {
        guard isClock else { return nil }
        let date = control.clockDate
        switch tag {
        case ClockTag.longDate:
            let parts = date.longParts
            let fields = [parts.era, parts.year, parts.month, parts.day, parts.hour, parts.minute, parts.second,
                          parts.dayOfWeek, parts.dayOfYear, parts.weekOfYear, parts.pm, 0, 0, 0]
            return fields.withUnsafeBytes { Array($0) }
        case ClockTag.absoluteTime:
            return withUnsafeBytes(of: Double(date.unixTime - Self.absoluteTimeOrigin)) { Array($0) }
        default:
            return nil
        }
    }

    /// Takes a date set with SetControlData. False for a control that isn't
    /// a clock and for another tag. The clock keeps whole seconds, and a
    /// time that isn't a number leaves it as it was.
    @discardableResult
    func setClockData(_ bytes: [UInt8], for tag: UInt32) -> Bool {
        guard isClock else { return false }
        switch tag {
        case ClockTag.longDate where bytes.count == ClockTag.longDateSize:
            let fields = bytes.withUnsafeBytes { raw in
                (0 ..< 7).map { raw.loadUnaligned(fromByteOffset: $0 * 2, as: Int16.self) }
            }
            control.clockDate = MacDate(DateParts(year: fields[1], month: fields[2], day: fields[3],
                                                  hour: fields[4], minute: fields[5], second: fields[6]))
        case ClockTag.absoluteTime where bytes.count == MemoryLayout<Double>.size:
            let time = bytes.withUnsafeBytes { $0.loadUnaligned(as: Double.self) }.rounded(.down)
            // Past these the year no longer fits a LongDateRec.
            if abs(time) < 9e11 { control.clockDate = MacDate(unixTime: Int64(time) + Self.absoluteTimeOrigin) }
        default:
            return false
        }
        return true
    }

    /// Steps an editable clock's focused field, or its first field without
    /// the focus, as its arrow part does. Whether it changed.
    @discardableResult
    func stepClock(arrow part: Int16) -> Bool {
        let arrow = ControlPart(rawValue: part)
        guard arrow == .upButton || arrow == .downButton, let first = control.clockType?.fields.first else { return false }
        return control.stepClock(control.focusedPart == .none ? first : control.focusedPart, up: arrow == .upButton)
    }

    /// Whether a live clock shows something new since this was last asked,
    /// so idle time draws it only then.
    func clockFaceChanged() -> Bool {
        guard control.isLiveClock, let type = control.clockType else { return false }
        let face = type.fields.map { control.clockText($0) }
        guard face != clockFace else { return false }
        clockFace = face
        return true
    }
}

/// When a held arrow steps again: after a pause of 0.4 seconds, and then ten
/// times a second. Both are ours; nothing documented gives the Mac's.
struct ArrowRepeat {
    private var next: Double

    init(now: Double) { next = now + 0.4 }

    mutating func isDue(at now: Double) -> Bool {
        guard now >= next else { return false }
        next = now + 0.1
        return true
    }
}
