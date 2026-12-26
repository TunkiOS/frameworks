/* Lengths of time as text. See NSDateComponentsFormatter in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_DATECOMPONENTSFORMATTER_H
#define _SYSROOT_NS_DATECOMPONENTSFORMATTER_H

#include <Foundation/NSCalendar.h>
#include <Foundation/NSFormatter.h>

NS_ASSUME_NONNULL_BEGIN

/* From 1:10 to "one hour, ten minutes". */
typedef NS_ENUM(NSInteger, NSDateComponentsFormatterUnitsStyle) {
    NSDateComponentsFormatterUnitsStylePositional = 0,
    NSDateComponentsFormatterUnitsStyleAbbreviated = 1,
    NSDateComponentsFormatterUnitsStyleShort = 2,
    NSDateComponentsFormatterUnitsStyleFull = 3,
    NSDateComponentsFormatterUnitsStyleSpellOut = 4,
    NSDateComponentsFormatterUnitsStyleBrief = 5
} NS_SWIFT_NAME(DateComponentsFormatter.UnitsStyle);

/* What becomes of units that are 0. */
typedef NS_OPTIONS(NSUInteger, NSDateComponentsFormatterZeroFormattingBehavior) {
    NSDateComponentsFormatterZeroFormattingBehaviorNone = 0,
    NSDateComponentsFormatterZeroFormattingBehaviorDefault = 1UL << 0,
    NSDateComponentsFormatterZeroFormattingBehaviorDropLeading = 1UL << 1,
    NSDateComponentsFormatterZeroFormattingBehaviorDropMiddle = 1UL << 2,
    NSDateComponentsFormatterZeroFormattingBehaviorDropTrailing = 1UL << 3,
    NSDateComponentsFormatterZeroFormattingBehaviorDropAll = 0xe,
    NSDateComponentsFormatterZeroFormattingBehaviorPad = 1UL << 16
} NS_SWIFT_NAME(DateComponentsFormatter.ZeroFormattingBehavior);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(DateComponentsFormatter)
@interface NSDateComponentsFormatter : NSFormatter

- (nullable NSString *)stringForObjectValue:(nullable id)object;
- (nullable NSString *)stringFromDateComponents:(NSDateComponents *)components;
- (nullable NSString *)stringFromDate:(NSDate *)from toDate:(NSDate *)to;
- (nullable NSString *)stringFromTimeInterval:(NSTimeInterval)seconds NS_SWIFT_NAME(string(from:));
+ (nullable NSString *)localizedStringFromDateComponents:(NSDateComponents *)components
                                              unitsStyle:(NSDateComponentsFormatterUnitsStyle)style;
- (BOOL)getObjectValue:(out id _Nullable *_Nullable)object
             forString:(NSString *)string
      errorDescription:(out NSString *_Nullable *_Nullable)error;

/* Which units, and how each is written. */
@property NSDateComponentsFormatterUnitsStyle unitsStyle;
@property NSCalendarUnit allowedUnits;
@property NSDateComponentsFormatterZeroFormattingBehavior zeroFormattingBehavior;
/* 0 for as many as there are. */
@property NSInteger maximumUnitCount;
@property BOOL allowsFractionalUnits;
@property BOOL collapsesLargestUnit;

/* Months and years are as long as they are from this day on. */
@property (nullable, copy) NSCalendar *calendar;
@property (nullable, copy) NSDate *referenceDate;

/* "About ...", and "... remaining". */
@property BOOL includesApproximationPhrase;
@property BOOL includesTimeRemainingPhrase;
@property NSFormattingContext formattingContext;

@end

NS_ASSUME_NONNULL_END

#endif
