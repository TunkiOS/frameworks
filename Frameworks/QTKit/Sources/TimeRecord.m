// Conversions to and from QuickTime's time records, a type Swift does not import.
#import <QTKit/QTKit.h>

/// The time a time record holds. Its time base is not used.
///
/// QUIRK: a record with no scale is indefinite, unless its value is zero too: then it is
/// zero, in millionths of a second. Observed by calling the function on macOS 27; pinned by
/// `checkObserved` in `Tests/Values.m`.
QTTime QTMakeTimeWithTimeRecord(TimeRecord timeRecord) {
    long long value = (long long)((unsigned long long)timeRecord.value.hi << 32 | timeRecord.value.lo);
    if (timeRecord.scale == 0) return value == 0 ? (QTTime){ 0, 1000000, 0 } : QTIndefiniteTime;
    return (QTTime){ value, timeRecord.scale, 0 };
}

/// Stores a time in a time record with no time base. An indefinite time stores zero and returns NO.
BOOL QTGetTimeRecord(QTTime time, TimeRecord *timeRecord) {
    BOOL isDefinite = !(time.flags & kQTTimeIsIndefinite) && time.timeScale != 0;
    if (!isDefinite) time = QTZeroTime;
    timeRecord->value.hi = (SInt32)(time.timeValue >> 32);
    timeRecord->value.lo = (UInt32)time.timeValue;
    timeRecord->scale = (TimeScale)time.timeScale;
    timeRecord->base = NULL;
    return isDefinite;
}
