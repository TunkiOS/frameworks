/* A place's offsets from Greenwich, over time. See NSTimeZone in Apple's
 * Foundation documentation; names are the tz database's. */
#ifndef _SYSROOT_NS_TIMEZONE_H
#define _SYSROOT_NS_TIMEZONE_H

#include <CoreFoundation/CFTimeZone.h>
#include <Foundation/NSDate.h>
#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSData, NSDictionary<KeyType, ObjectType>, NSLocale, NSString;

NS_ASSUME_NONNULL_BEGIN

/* The system's time zone changed. */
FOUNDATION_EXPORT const NSNotificationName NSSystemTimeZoneDidChangeNotification;

FOUNDATION_EXPORT NS_SWIFT_SENDABLE _SYSROOT_SWIFT_BRIDGED("TimeZone")
@interface NSTimeZone : NSObject <NSCopying, NSSecureCoding>

@property (readonly, copy) NSString *name;
@property (readonly, copy) NSData *data;

/* At a date. */
- (NSInteger)secondsFromGMTForDate:(NSDate *)date;
- (nullable NSString *)abbreviationForDate:(NSDate *)date;
- (BOOL)isDaylightSavingTimeForDate:(NSDate *)date;
- (NSTimeInterval)daylightSavingTimeOffsetForDate:(NSDate *)date;
- (nullable NSDate *)nextDaylightSavingTimeTransitionAfterDate:(NSDate *)date;

@end

/* Which of its names: long or short, for one part of the year or both. */
typedef NS_ENUM(NSInteger, NSTimeZoneNameStyle) {
    NSTimeZoneNameStyleStandard,
    NSTimeZoneNameStyleShortStandard,
    NSTimeZoneNameStyleDaylightSaving,
    NSTimeZoneNameStyleShortDaylightSaving,
    NSTimeZoneNameStyleGeneric,
    NSTimeZoneNameStyleShortGeneric
} NS_SWIFT_NAME(NSTimeZone.NameStyle);

@interface NSTimeZone (NSExtendedTimeZone)

/* The computer's, the program's, and one that follows the program's. */
@property (class, readonly, copy) NSTimeZone *systemTimeZone;
+ (void)resetSystemTimeZone;
@property (class, copy) NSTimeZone *defaultTimeZone;
@property (class, readonly, copy) NSTimeZone *localTimeZone;

@property (class, readonly, copy) NSArray<NSString *> *knownTimeZoneNames;
@property (class, copy) NSDictionary<NSString *, NSString *> *abbreviationDictionary;
@property (class, readonly, copy) NSString *timeZoneDataVersion;

/* Now. */
@property (readonly) NSInteger secondsFromGMT;
@property (nullable, readonly, copy) NSString *abbreviation;
@property (readonly, getter=isDaylightSavingTime) BOOL daylightSavingTime;
@property (readonly) NSTimeInterval daylightSavingTimeOffset;
@property (nullable, readonly, copy) NSDate *nextDaylightSavingTimeTransition;

@property (readonly, copy) NSString *description;
- (BOOL)isEqualToTimeZone:(NSTimeZone *)other;
- (nullable NSString *)localizedName:(NSTimeZoneNameStyle)style locale:(nullable NSLocale *)locale;

@end

@interface NSTimeZone (NSTimeZoneCreation)
+ (nullable instancetype)timeZoneWithName:(NSString *)name;
+ (nullable instancetype)timeZoneWithName:(NSString *)name data:(nullable NSData *)data;
- (nullable instancetype)initWithName:(NSString *)name;
- (nullable instancetype)initWithName:(NSString *)name data:(nullable NSData *)data;
+ (instancetype)timeZoneForSecondsFromGMT:(NSInteger)seconds;
+ (nullable instancetype)timeZoneWithAbbreviation:(NSString *)abbreviation;
@end

NS_ASSUME_NONNULL_END

#endif
