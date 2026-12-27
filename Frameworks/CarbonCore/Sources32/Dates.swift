// DateTimeUtils.h and UTCUtils.h in the 32-bit CarbonCore off Apple platforms,
// over Graphite's MacDate and CarbonCorePrivate's DateText and LongDate. The
// clock is the machine's, which programs can't set.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import GraphiteCore

private let parameterError: Int32 = -50, clockWriteError: Int16 = -86, underflow: Int32 = -8850, overflow: Int32 = -8851

// MARK: Records

private func store(_ parts: DateParts, at record: UnsafeMutablePointer<Int16>?) {
    let fields = [parts.year, parts.month, parts.day, parts.hour, parts.minute, parts.second, parts.dayOfWeek]
    record?.update(from: fields, count: fields.count)
}

private func longDate(_ record: UnsafePointer<Int16>) -> LongDate {
    LongDate(fields: Array(UnsafeBufferPointer(start: record, count: LongDate.fieldCount)))
}

private func storeText(_ text: String, at string: UnsafeMutablePointer<UInt8>?) {
    let bytes = (PascalString(text) ?? PascalString()).lengthPrefixed
    string?.update(from: bytes, count: bytes.count)
}

// MARK: The clock

/// The local time in seconds since 1904.
@c(GetDateTime)
public func getDateTime(_ seconds: UnsafeMutablePointer<UInt32>?) { seconds?.pointee = MacDate.now.classicSeconds }

/// The same, with a result.
@c(ReadDateTime)
public func readDateTime(_ seconds: UnsafeMutablePointer<UInt32>?) -> Int16 {
    getDateTime(seconds)
    return 0
}

/// The local time as a record.
@c(GetTime)
public func getTime(_ record: UnsafeMutablePointer<Int16>?) { store(MacDate.now.parts, at: record) }

/// Setting the clock always fails.
@c(SetDateTime)
public func setDateTime(_ seconds: UInt32) -> Int16 { clockWriteError }
@c(SetTime)
public func setTime(_ record: UnsafePointer<Int16>?) {}

// MARK: Seconds and records

/// A record's seconds since 1904.
@c(DateToSeconds)
public func dateToSeconds(_ record: UnsafePointer<Int16>?, _ seconds: UnsafeMutablePointer<UInt32>?) {
    guard let record else { return }
    seconds?.pointee = MacDate(DateParts(year: record[0], month: record[1], day: record[2], hour: record[3], minute: record[4], second: record[5])).classicSeconds
}

/// The record of seconds since 1904.
@c(SecondsToDate)
public func secondsToDate(_ seconds: UInt32, _ record: UnsafeMutablePointer<Int16>?) { store(MacDate(classicSeconds: seconds).parts, at: record) }

/// A long record's seconds since 1904, or before.
@c(LongDateToSeconds)
public func longDateToSeconds(_ record: UnsafePointer<Int16>?, _ seconds: UnsafeMutablePointer<Int64>?) {
    guard let record else { return }
    seconds?.pointee = longDate(record).date.seconds
}

/// The long record of seconds since 1904, or before.
@c(LongSecondsToDate)
public func longSecondsToDate(_ seconds: UnsafePointer<Int64>?, _ record: UnsafeMutablePointer<Int16>?) {
    guard let seconds else { return }
    record?.update(from: LongDate(MacDate(seconds: seconds.pointee)).fields, count: LongDate.fieldCount)
}

/// The last field of those named that makes no sense, or -1.
@c(ValidDate)
public func validDate(_ record: UnsafePointer<Int16>?, _ flags: UInt32, _ seconds: UnsafeMutablePointer<Int64>?) -> Int16 {
    guard let record else { return 0 }
    let date = longDate(record)
    if let field = date.invalidField(checking: flags) { return Int16(field.rawValue) }
    seconds?.pointee = date.date.seconds
    return -1
}

/// Changes one field of a date.
@c(ToggleDate)
public func toggleDate(_ seconds: UnsafeMutablePointer<Int64>?, _ field: Int8, _ delta: Int8, _ value: Int16, _ parameters: UnsafePointer<UInt32>?) -> Int16 {
    guard let seconds else { return 0 }
    var date = MacDate(seconds: seconds.pointee)
    let result = LongDate.change(&date, Int(field), by: Int(delta), to: value, checking: parameters?.pointee ?? 0)
    seconds.pointee = date.seconds
    return result.rawValue
}

// MARK: Text, for the United States whatever table a program gives

/// A date as text.
@c(DateString)
public func dateString(_ seconds: UInt32, _ length: Int8, _ text: UnsafeMutablePointer<UInt8>?, _ table: UnsafeRawPointer?) {
    storeText(DateText.date(MacDate(classicSeconds: seconds), DateLength(rawValue: length) ?? .short), at: text)
}
/// A time as text.
@c(TimeString)
public func timeString(_ seconds: UInt32, _ withSeconds: UInt8, _ text: UnsafeMutablePointer<UInt8>?, _ table: UnsafeRawPointer?) {
    storeText(DateText.time(MacDate(classicSeconds: seconds), seconds: withSeconds != 0), at: text)
}
/// The date of 64-bit seconds as text.
@c(LongDateString)
public func longDateString(_ seconds: UnsafePointer<Int64>?, _ length: Int8, _ text: UnsafeMutablePointer<UInt8>?, _ table: UnsafeRawPointer?) {
    guard let seconds else { return }
    storeText(DateText.date(MacDate(seconds: seconds.pointee), DateLength(rawValue: length) ?? .short), at: text)
}
/// The time of 64-bit seconds as text.
@c(LongTimeString)
public func longTimeString(_ seconds: UnsafePointer<Int64>?, _ withSeconds: UInt8, _ text: UnsafeMutablePointer<UInt8>?, _ table: UnsafeRawPointer?) {
    guard let seconds else { return }
    storeText(DateText.time(MacDate(seconds: seconds.pointee), seconds: withSeconds != 0), at: text)
}

/// Reading dates needs no cache here.
@c(InitDateCache)
public func initDateCache(_ cache: UnsafeMutableRawPointer?) -> Int16 { 0 }

private func bytes(_ text: UnsafePointer<UInt8>?, _ count: Int) -> [UInt8] { Array(UnsafeBufferPointer(start: text, count: text == nil ? 0 : max(0, count))) }

/// Reads a date at the start of a text into the year, month, day and day of the week of a long record.
@c(StringToDate)
public func stringToDate(_ text: UnsafePointer<UInt8>?, _ count: Int, _ cache: UnsafeMutableRawPointer?, _ used: UnsafeMutablePointer<Int>?, _ record: UnsafeMutablePointer<Int16>?) -> Int16 {
    let found = DateText.readDate(bytes(text, count))
    used?.pointee = found.length
    if let record, found.status.rawValue & 0x8000 == 0 {
        (record[0], record[1], record[2], record[3], record[7]) = (0, found.date.year, found.date.month, found.date.day, found.date.dayOfWeek)
    }
    return Int16(bitPattern: found.status.rawValue)
}

/// Reads a time at the start of a text into the hour, minute and second of a long record.
@c(StringToTime)
public func stringToTime(_ text: UnsafePointer<UInt8>?, _ count: Int, _ cache: UnsafeMutableRawPointer?, _ used: UnsafeMutablePointer<Int>?, _ record: UnsafeMutablePointer<Int16>?) -> Int16 {
    let found = DateText.readTime(bytes(text, count))
    used?.pointee = found.length
    if let record, found.status.rawValue & 0x8000 == 0 {
        (record[4], record[5], record[6]) = (found.hour, found.minute, found.second)
    }
    return Int16(bitPattern: found.status.rawValue)
}

// MARK: UTC

/// A 64-bit date: 48 bits of seconds and 16 of 65536ths, in packed fields.
private struct SplitDate {
    var seconds: Int64
    var fraction: UInt16

    init(seconds: Int64, fraction: UInt16) {
        self.seconds = seconds
        self.fraction = fraction
    }
    init(_ record: UnsafeRawPointer) {
        seconds = Int64(record.loadUnaligned(as: UInt16.self)) << 32 | Int64(record.loadUnaligned(fromByteOffset: 2, as: UInt32.self))
        fraction = record.loadUnaligned(fromByteOffset: 6, as: UInt16.self)
    }
    func store(at record: UnsafeMutableRawPointer) -> Int32 {
        guard seconds >= 0 else { return underflow }
        guard seconds < 1 << 48 else { return overflow }
        record.storeBytes(of: UInt16(seconds >> 32), as: UInt16.self)
        record.storeBytes(of: UInt32(truncatingIfNeeded: seconds), toByteOffset: 2, as: UInt32.self)
        record.storeBytes(of: fraction, toByteOffset: 6, as: UInt16.self)
        return 0
    }
}

private func store(_ seconds: Int64, at place: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let place else { return parameterError }
    guard seconds >= 0 else { return underflow }
    guard let small = UInt32(exactly: seconds) else { return overflow }
    place.pointee = small
    return 0
}

/// Local seconds since 1904 as seconds in UTC.
@c(ConvertLocalTimeToUTC)
public func convertLocalTimeToUTC(_ local: UInt32, _ utc: UnsafeMutablePointer<UInt32>?) -> Int32 { store(MacDate(classicSeconds: local).utcSeconds, at: utc) }

/// Seconds since 1904 in UTC as local ones.
@c(ConvertUTCToLocalTime)
public func convertUTCToLocalTime(_ utc: UInt32, _ local: UnsafeMutablePointer<UInt32>?) -> Int32 { store(MacDate(utcSeconds: Int64(utc)).seconds, at: local) }

/// A date in UTC as a local one.
@c(ConvertUTCToLocalDateTime)
public func convertUTCToLocalDateTime(_ utc: UnsafeRawPointer?, _ local: UnsafeMutableRawPointer?) -> Int32 {
    guard let utc, let local else { return parameterError }
    let date = SplitDate(utc)
    return SplitDate(seconds: MacDate(utcSeconds: date.seconds).seconds, fraction: date.fraction).store(at: local)
}

/// A local date as one in UTC.
@c(ConvertLocalToUTCDateTime)
public func convertLocalToUTCDateTime(_ local: UnsafeRawPointer?, _ utc: UnsafeMutableRawPointer?) -> Int32 {
    guard let utc, let local else { return parameterError }
    let date = SplitDate(local)
    return SplitDate(seconds: MacDate(seconds: date.seconds).utcSeconds, fraction: date.fraction).store(at: utc)
}

/// The date now, in UTC.
@c(GetUTCDateTime)
public func getUTCDateTime(_ record: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    guard let record else { return parameterError }
    return SplitDate(seconds: MacDate.now.utcSeconds, fraction: 0).store(at: record)
}

/// The local date now.
@c(GetLocalDateTime)
public func getLocalDateTime(_ record: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    guard let record else { return parameterError }
    return SplitDate(seconds: MacDate.now.seconds, fraction: 0).store(at: record)
}

/// Setting the clock always fails.
@c(SetUTCDateTime)
public func setUTCDateTime(_ record: UnsafeRawPointer?, _ options: UInt32) -> Int32 { record == nil ? parameterError : Int32(clockWriteError) }
@c(SetLocalDateTime)
public func setLocalDateTime(_ record: UnsafeRawPointer?, _ options: UInt32) -> Int32 { record == nil ? parameterError : Int32(clockWriteError) }

// MARK: Core Foundation's time, seconds since the start of 2001 in UTC

/// A UTC date as Core Foundation's time.
@c(UCConvertUTCDateTimeToCFAbsoluteTime)
public func ucConvertUTCDateTimeToCFAbsoluteTime(_ record: UnsafeRawPointer?, _ time: UnsafeMutablePointer<Double>?) -> Int32 {
    guard let record, let time else { return parameterError }
    let date = SplitDate(record)
    time.pointee = DateSeconds.time(date.seconds) + Double(date.fraction) / 65536
    return 0
}

/// Local seconds since 1904 as Core Foundation's time.
@c(UCConvertSecondsToCFAbsoluteTime)
public func ucConvertSecondsToCFAbsoluteTime(_ seconds: UInt32, _ time: UnsafeMutablePointer<Double>?) -> Int32 {
    ucConvertLongDateTimeToCFAbsoluteTime(Int64(seconds), time)
}

/// Local seconds since 1904, or before, as Core Foundation's time.
@c(UCConvertLongDateTimeToCFAbsoluteTime)
public func ucConvertLongDateTimeToCFAbsoluteTime(_ seconds: Int64, _ time: UnsafeMutablePointer<Double>?) -> Int32 {
    guard let time else { return parameterError }
    time.pointee = DateSeconds.time(MacDate(seconds: seconds).utcSeconds)
    return 0
}

/// Core Foundation's time as a UTC date.
@c(UCConvertCFAbsoluteTimeToUTCDateTime)
public func ucConvertCFAbsoluteTimeToUTCDateTime(_ time: Double, _ record: UnsafeMutableRawPointer?) -> Int32 {
    guard let record else { return parameterError }
    let utc = UTCSeconds(time)
    return SplitDate(seconds: Int64(utc.high) << 32 | Int64(utc.low), fraction: utc.fraction).store(at: record)
}

/// Core Foundation's time as local seconds since 1904, the closest there are.
@c(UCConvertCFAbsoluteTimeToSeconds)
public func ucConvertCFAbsoluteTimeToSeconds(_ time: Double, _ seconds: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let seconds else { return parameterError }
    seconds.pointee = UInt32(clamping: MacDate(utcSeconds: DateSeconds.whole(time)).seconds)
    return 0
}

/// Core Foundation's time as local seconds since 1904, or before.
@c(UCConvertCFAbsoluteTimeToLongDateTime)
public func ucConvertCFAbsoluteTimeToLongDateTime(_ time: Double, _ seconds: UnsafeMutablePointer<Int64>?) -> Int32 {
    guard let seconds else { return parameterError }
    seconds.pointee = MacDate(utcSeconds: DateSeconds.whole(time)).seconds
    return 0
}
#endif
