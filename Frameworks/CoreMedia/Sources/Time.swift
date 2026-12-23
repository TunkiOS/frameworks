import CoreMedia
import CoreMediaPrivate
import Foundation

extension MediaTime {
    init(_ time: CMTime) { self.init(value: time.value, scale: time.timescale, flags: Flags(rawValue: time.flags.rawValue), epoch: time.epoch) }

    var native: CMTime { CMTime(value: value, timescale: scale, flags: CMTimeFlags(rawValue: flags.rawValue), epoch: epoch) }

    /// The numbers of a time. QUIRK: all four must be there, or there is no time. Observed on macOS 27.0; Tests/main.m pins it.
    init(_ dictionary: NSDictionary?) {
        func number(_ key: CFString) -> NSNumber? { dictionary?[key] as? NSNumber }
        guard let value = number(kCMTimeValueKey), let scale = number(kCMTimeScaleKey), let flags = number(kCMTimeFlagsKey),
              let epoch = number(kCMTimeEpochKey) else { self = .invalid; return }
        self.init(value: value.int64Value, scale: scale.int32Value, flags: Flags(rawValue: flags.uint32Value), epoch: epoch.int64Value)
    }

    var dictionary: NSDictionary {
        [kCMTimeValueKey: value, kCMTimeScaleKey: scale, kCMTimeFlagsKey: flags.rawValue, kCMTimeEpochKey: epoch] as NSDictionary
    }
}

extension MediaTimeRange {
    init(_ range: CMTimeRange) { self.init(uncheckedStart: MediaTime(range.start), duration: MediaTime(range.duration)) }

    var native: CMTimeRange { CMTimeRange(start: start.native, duration: duration.native) }

    init(_ dictionary: NSDictionary?) {
        guard let start = dictionary?[kCMTimeRangeStartKey] as? NSDictionary, let duration = dictionary?[kCMTimeRangeDurationKey] as? NSDictionary
        else { self = .invalid; return }
        self.init(uncheckedStart: MediaTime(start), duration: MediaTime(duration))
    }

    var dictionary: NSDictionary { [kCMTimeRangeStartKey: start.dictionary, kCMTimeRangeDurationKey: duration.dictionary] as NSDictionary }
}

extension MediaTimeMapping {
    init(_ mapping: CMTimeMapping) { self.init(source: MediaTimeRange(mapping.source), target: MediaTimeRange(mapping.target)) }

    var native: CMTimeMapping { CMTimeMapping(source: source.native, target: target.native) }

    var dictionary: NSDictionary { [kCMTimeMappingSourceKey: source.dictionary, kCMTimeMappingTargetKey: target.dictionary] as NSDictionary }
}

/// An object that the caller releases.
func copied<Reference: AnyObject>(_ object: Any, as _: Reference.Type = Reference.self) -> Unmanaged<Reference> {
    Unmanaged.passRetained(object as AnyObject as! Reference)
}

private func show(_ value: some CustomStringConvertible) { fputs("\(value)\n", stderr) }

// MARK: - Times

@c @implementation
public func CMTimeMake(_ value: Int64, _ timescale: Int32) -> CMTime { MediaTime(checking: value, scale: timescale).native }

@c @implementation
public func CMTimeMakeWithEpoch(_ value: Int64, _ timescale: Int32, _ epoch: Int64) -> CMTime {
    MediaTime(checking: value, scale: timescale, epoch: epoch).native
}

@c @implementation
public func CMTimeMakeWithSeconds(_ seconds: Float64, _ preferredTimescale: Int32) -> CMTime {
    MediaTime(seconds: seconds, scale: preferredTimescale).native
}

@c @implementation
public func CMTimeGetSeconds(_ time: CMTime) -> Float64 { MediaTime(time).seconds }

@c @implementation
public func CMTimeConvertScale(_ time: CMTime, _ newTimescale: Int32, _ method: CMTimeRoundingMethod) -> CMTime {
    MediaTime(time).converted(to: newTimescale, MediaTime.Rounding(rawValue: method.rawValue) ?? .halfAwayFromZero).native
}

@c @implementation
public func CMTimeAdd(_ lhs: CMTime, _ rhs: CMTime) -> CMTime { (MediaTime(lhs) + MediaTime(rhs)).native }

@c @implementation
public func CMTimeSubtract(_ lhs: CMTime, _ rhs: CMTime) -> CMTime { (MediaTime(lhs) - MediaTime(rhs)).native }

@c @implementation
public func CMTimeMultiply(_ time: CMTime, _ multiplier: Int32) -> CMTime { MediaTime(time).multiplied(by: multiplier).native }

@c @implementation
public func CMTimeMultiplyByFloat64(_ time: CMTime, _ multiplier: Float64) -> CMTime { MediaTime(time).multiplied(by: multiplier).native }

@c @implementation
public func CMTimeMultiplyByRatio(_ time: CMTime, _ multiplier: Int32, _ divisor: Int32) -> CMTime {
    MediaTime(time).multiplied(by: multiplier, over: divisor).native
}

@c @implementation
public func CMTimeCompare(_ time1: CMTime, _ time2: CMTime) -> Int32 { MediaTime(time1).compare(MediaTime(time2)) }

@c @implementation
public func CMTimeMinimum(_ time1: CMTime, _ time2: CMTime) -> CMTime { MediaTime.minimum(MediaTime(time1), MediaTime(time2)).native }

@c @implementation
public func CMTimeMaximum(_ time1: CMTime, _ time2: CMTime) -> CMTime { MediaTime.maximum(MediaTime(time1), MediaTime(time2)).native }

@c @implementation
public func CMTimeAbsoluteValue(_ time: CMTime) -> CMTime { MediaTime(time).magnitude.native }

@_cdecl("CMTimeCopyAsDictionary") @implementation
public func CMTimeCopyAsDictionary(_ time: CMTime, _ allocator: CFAllocator?) -> Unmanaged<CFDictionary>? { copied(MediaTime(time).dictionary) }

@_cdecl("CMTimeMakeFromDictionary") @implementation
public func CMTimeMakeFromDictionary(_ dictionaryRepresentation: CFDictionary?) -> CMTime {
    MediaTime(dictionaryRepresentation as NSDictionary?).native
}

@_cdecl("CMTimeCopyDescription") @implementation
public func CMTimeCopyDescription(_ allocator: CFAllocator?, _ time: CMTime) -> Unmanaged<CFString>? { copied(MediaTime(time).description) }

@c @implementation
public func CMTimeShow(_ time: CMTime) { show(MediaTime(time)) }

// MARK: - Ranges

@c @implementation
public func CMTimeRangeMake(_ start: CMTime, _ duration: CMTime) -> CMTimeRange {
    MediaTimeRange(start: MediaTime(start), duration: MediaTime(duration)).native
}

@c @implementation
public func CMTimeRangeFromTimeToTime(_ start: CMTime, _ end: CMTime) -> CMTimeRange {
    MediaTimeRange(from: MediaTime(start), to: MediaTime(end)).native
}

@c @implementation
public func CMTimeRangeGetUnion(_ range: CMTimeRange, _ otherRange: CMTimeRange) -> CMTimeRange {
    MediaTimeRange(range).union(MediaTimeRange(otherRange)).native
}

@c @implementation
public func CMTimeRangeGetIntersection(_ range: CMTimeRange, _ otherRange: CMTimeRange) -> CMTimeRange {
    MediaTimeRange(range).intersection(MediaTimeRange(otherRange)).native
}

@c @implementation
public func CMTimeRangeEqual(_ range1: CMTimeRange, _ range2: CMTimeRange) -> Bool { MediaTimeRange(range1).isEqual(to: MediaTimeRange(range2)) }

@c @implementation
public func CMTimeRangeContainsTime(_ range: CMTimeRange, _ time: CMTime) -> Bool { MediaTimeRange(range).contains(MediaTime(time)) }

@c @implementation
public func CMTimeRangeContainsTimeRange(_ range: CMTimeRange, _ otherRange: CMTimeRange) -> Bool {
    MediaTimeRange(range).contains(MediaTimeRange(otherRange))
}

@c @implementation
public func CMTimeRangeGetEnd(_ range: CMTimeRange) -> CMTime { MediaTimeRange(range).end.native }

@c @implementation
public func CMTimeMapTimeFromRangeToRange(_ t: CMTime, _ fromRange: CMTimeRange, _ toRange: CMTimeRange) -> CMTime {
    MediaTimeRange(fromRange).map(MediaTime(t), to: MediaTimeRange(toRange)).native
}

@c @implementation
public func CMTimeMapDurationFromRangeToRange(_ dur: CMTime, _ fromRange: CMTimeRange, _ toRange: CMTimeRange) -> CMTime {
    MediaTimeRange(fromRange).mapDuration(MediaTime(dur), to: MediaTimeRange(toRange)).native
}

@c @implementation
public func CMTimeClampToRange(_ time: CMTime, _ range: CMTimeRange) -> CMTime { MediaTimeRange(range).clamp(MediaTime(time)).native }

@c @implementation
public func CMTimeFoldIntoRange(_ time: CMTime, _ foldRange: CMTimeRange) -> CMTime { MediaTimeRange(foldRange).fold(MediaTime(time)).native }

@_cdecl("CMTimeRangeCopyAsDictionary") @implementation
public func CMTimeRangeCopyAsDictionary(_ range: CMTimeRange, _ allocator: CFAllocator?) -> Unmanaged<CFDictionary>? {
    copied(MediaTimeRange(range).dictionary)
}

@_cdecl("CMTimeRangeMakeFromDictionary") @implementation
public func CMTimeRangeMakeFromDictionary(_ dictionaryRepresentation: CFDictionary) -> CMTimeRange {
    MediaTimeRange(object(dictionaryRepresentation, as: NSDictionary.self)).native
}

@_cdecl("CMTimeRangeCopyDescription") @implementation
public func CMTimeRangeCopyDescription(_ allocator: CFAllocator?, _ range: CMTimeRange) -> Unmanaged<CFString>? {
    copied(MediaTimeRange(range).description)
}

@c @implementation
public func CMTimeRangeShow(_ range: CMTimeRange) { show(MediaTimeRange(range)) }

// MARK: - Mappings

@c @implementation
public func CMTimeMappingMake(_ source: CMTimeRange, _ target: CMTimeRange) -> CMTimeMapping { CMTimeMapping(source: source, target: target) }

@c @implementation
public func CMTimeMappingMakeEmpty(_ target: CMTimeRange) -> CMTimeMapping {
    CMTimeMapping(source: MediaTimeRange.invalid.native, target: target)
}

@_cdecl("CMTimeMappingCopyAsDictionary") @implementation
public func CMTimeMappingCopyAsDictionary(_ mapping: CMTimeMapping, _ allocator: CFAllocator?) -> Unmanaged<CFDictionary>? {
    copied(MediaTimeMapping(mapping).dictionary)
}

@_cdecl("CMTimeMappingMakeFromDictionary") @implementation
public func CMTimeMappingMakeFromDictionary(_ dictionaryRepresentation: CFDictionary) -> CMTimeMapping {
    let dictionary = object(dictionaryRepresentation, as: NSDictionary.self)
    return MediaTimeMapping(source: MediaTimeRange(dictionary?[kCMTimeMappingSourceKey] as? NSDictionary),
                            target: MediaTimeRange(dictionary?[kCMTimeMappingTargetKey] as? NSDictionary)).native
}

@_cdecl("CMTimeMappingCopyDescription") @implementation
public func CMTimeMappingCopyDescription(_ allocator: CFAllocator?, _ mapping: CMTimeMapping) -> Unmanaged<CFString>? {
    copied(MediaTimeMapping(mapping).description)
}

@c @implementation
public func CMTimeMappingShow(_ mapping: CMTimeMapping) { show(MediaTimeMapping(mapping)) }
