#import <Foundation/Foundation.h>
#import <CoreServices/CoreServices.h>
#import <CoreAudio/CoreAudioTypes.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

enum {
    /// Set in the flags of a time that has no value.
    kQTTimeIsIndefinite = 1,
};

/// A time: `timeValue` units of one `timeScale`th of a second.
typedef struct {
    long long timeValue;
    long timeScale;
    long flags;
} QTTime;
/// The time zero.
QTKIT_EXTERN const QTTime QTZeroTime;
/// The time with no value.
QTKIT_EXTERN const QTTime QTIndefiniteTime;
/// The time a QuickTime time record holds.
QTKIT_EXTERN QTTime QTMakeTimeWithTimeRecord(TimeRecord timeRecord);
/// A time of so many seconds, to the nearest microsecond.
QTKIT_EXTERN QTTime QTMakeTimeWithTimeInterval(NSTimeInterval timeInterval);
/// A time of `timeValue` units, `timeScale` of them to a second.
QTKIT_EXTERN QTTime QTMakeTime(long long timeValue, long timeScale);
/// The same time in units of another scale, to the nearest unit.
QTKIT_EXTERN QTTime QTMakeTimeScaled(QTTime time, long timeScale);
/// Stores a time in a QuickTime time record. Returns NO for an indefinite time.
QTKIT_EXTERN BOOL QTGetTimeRecord(QTTime time, TimeRecord *timeRecord);
/// Stores a time in seconds. Returns NO for an indefinite time.
QTKIT_EXTERN BOOL QTGetTimeInterval(QTTime time, NSTimeInterval *timeInterval);
/// Orders two times by the moment they name, whatever their scales.
QTKIT_EXTERN NSComparisonResult QTTimeCompare(QTTime time, QTTime otherTime);
/// The sum of two times, in units of the first.
QTKIT_EXTERN QTTime QTTimeIncrement(QTTime time, QTTime increment);
/// The first time less the second, in units of the first.
QTKIT_EXTERN QTTime QTTimeDecrement(QTTime time, QTTime decrement);
/// A time as text for archives and logs, or nil for an indefinite one.
QTKIT_EXTERN NSString *_Nullable QTStringFromTime(QTTime time);
/// The time a text from `QTStringFromTime` gives.
QTKIT_EXTERN QTTime QTTimeFromString(NSString *string);
/// Whether a time has no value.
QTKIT_EXTERN BOOL QTTimeIsIndefinite(QTTime time);

/// Times as values.
@interface NSValue (NSValueQTTimeExtensions)
/// A value that holds a time.
+ (NSValue *)valueWithQTTime:(QTTime)time;
/// The time held, or zero when the value holds something else.
- (QTTime)QTTimeValue;
@end

/// Times in keyed archives.
@interface NSCoder (NSQTTimeCoding)
/// Archives a time under a key.
- (void)encodeQTTime:(QTTime)time forKey:(NSString *)key;
/// The time archived under a key, or zero when there is none.
- (QTTime)decodeQTTimeForKey:(NSString *)key;
@end

/// An SMPTE time as text, with a semicolon before the frames when the count drops frames.
QTKIT_EXTERN NSString *QTStringFromSMPTETime(SMPTETime time);

/// SMPTE times as values.
@interface NSValue (NSValueQTSMPTETimeExtensions)
/// A value that holds an SMPTE time.
+ (NSValue *)valueWithSMPTETime:(SMPTETime)time;
/// The SMPTE time held, or zero when the value holds something else.
- (SMPTETime)SMPTETimeValue;
@end

/// SMPTE times in keyed archives.
@interface NSCoder (NSCoderQTSMPTETimeCoding)
/// Archives an SMPTE time under a key.
- (void)encodeSMPTETime:(SMPTETime)time forKey:(NSString *)key;
/// The SMPTE time archived under a key, or zero when there is none.
- (SMPTETime)decodeSMPTETimeForKey:(NSString *)key;
@end

NS_ASSUME_NONNULL_END
