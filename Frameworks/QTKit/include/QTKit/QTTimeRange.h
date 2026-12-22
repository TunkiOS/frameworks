#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTTime.h>

NS_ASSUME_NONNULL_BEGIN

/// A range of time: where it starts, and how long it lasts.
typedef struct {
    QTTime time;
    QTTime duration;
} QTTimeRange;
/// A range that starts at `time`, whose scale the duration is converted to.
QTKIT_EXTERN QTTimeRange QTMakeTimeRange(QTTime time, QTTime duration);
/// Whether a time is in a range. The moment a range ends is not in it.
QTKIT_EXTERN BOOL QTTimeInTimeRange(QTTime time, QTTimeRange range);
/// Whether two ranges start at the same moment and last as long.
QTKIT_EXTERN BOOL QTEqualTimeRanges(QTTimeRange range, QTTimeRange range2);
/// The moment a range ends.
QTKIT_EXTERN QTTime QTTimeRangeEnd(QTTimeRange range);
/// The smallest range that covers two others.
QTKIT_EXTERN QTTimeRange QTUnionTimeRange(QTTimeRange range1, QTTimeRange range2);
/// The range two others share, or an empty one at zero.
QTKIT_EXTERN QTTimeRange QTIntersectionTimeRange(QTTimeRange range1, QTTimeRange range2);
/// A range as text for archives and logs, or nil when one of its times is indefinite.
QTKIT_EXTERN NSString *_Nullable QTStringFromTimeRange(QTTimeRange range);
/// The range a text from `QTStringFromTimeRange` gives.
QTKIT_EXTERN QTTimeRange QTTimeRangeFromString(NSString *string);

/// Time ranges as values.
@interface NSValue (NSValueQTTimeRangeExtensions)
/// A value that holds a range.
+ (NSValue *)valueWithQTTimeRange:(QTTimeRange)range;
/// The range held, or an empty one when the value holds something else.
- (QTTimeRange)QTTimeRangeValue;
@end

/// Time ranges in keyed archives.
@interface NSCoder (NSQTTimeRangeCoding)
/// Archives a range under a key.
- (void)encodeQTTimeRange:(QTTimeRange)range forKey:(NSString *)key;
/// The range archived under a key, or an empty one when there is none.
- (QTTimeRange)decodeQTTimeRangeForKey:(NSString *)key;
@end

NS_ASSUME_NONNULL_END
