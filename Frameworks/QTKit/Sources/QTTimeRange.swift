import Foundation
import QTKitPrivate

extension QTTimeRange {
    init(_ range: MovieTimeRange) {
        self.init(time: QTTime(range.start), duration: QTTime(range.duration))
    }

    var movieRange: MovieTimeRange {
        MovieTimeRange(uncheckedStart: time.movieTime, duration: duration.movieTime)
    }
}

/// A range that starts at `time`, whose scale the duration is converted to.
@c @implementation
public func QTMakeTimeRange(_ time: QTTime, _ duration: QTTime) -> QTTimeRange {
    QTTimeRange(MovieTimeRange(start: time.movieTime, duration: duration.movieTime))
}

/// Whether a time is in a range. The moment a range ends is not in it.
@c @implementation
public func QTTimeInTimeRange(_ time: QTTime, _ range: QTTimeRange) -> Bool {
    range.movieRange.contains(time.movieTime)
}

/// Whether two ranges start at the same moment and last as long, whatever their scales.
@c @implementation
public func QTEqualTimeRanges(_ range: QTTimeRange, _ range2: QTTimeRange) -> Bool {
    range.movieRange == range2.movieRange
}

/// The moment a range ends.
@c @implementation
public func QTTimeRangeEnd(_ range: QTTimeRange) -> QTTime {
    QTTime(range.movieRange.end)
}

/// The smallest range that covers two others.
@c @implementation
public func QTUnionTimeRange(_ range1: QTTimeRange, _ range2: QTTimeRange) -> QTTimeRange {
    QTTimeRange(range1.movieRange.union(range2.movieRange))
}

/// The range two others share, or an empty one at zero when they share none.
@c @implementation
public func QTIntersectionTimeRange(_ range1: QTTimeRange, _ range2: QTTimeRange) -> QTTimeRange {
    QTTimeRange(range1.movieRange.intersection(range2.movieRange))
}

/// A range as text for archives and logs, or nil when one of its times is indefinite.
///
/// QUIRK: the text is that of the start and the duration joined by `~`. The documentation
/// gives this form only for `QTTimeRangeFromString`. Observed by calling the function on
/// macOS 27; pinned by `MovieTimeRangeTests.text`.
@_cdecl("QTStringFromTimeRange")
public func stringFromTimeRange(_ range: QTTimeRange) -> String? {
    range.movieRange.text
}

/// The range a text from `QTStringFromTimeRange` gives. Text of any other form gives an empty one at zero.
@_cdecl("QTTimeRangeFromString")
public func timeRangeFromString(_ string: String) -> QTTimeRange {
    QTTimeRange(MovieTimeRange(text: string) ?? MovieTimeRange(uncheckedStart: .zero, duration: .zero))
}
