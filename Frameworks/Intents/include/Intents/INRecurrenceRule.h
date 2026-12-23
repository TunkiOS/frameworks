#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INRecurrenceFrequency.h>
#import <Intents/INDayOfWeekOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How often something happens.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INRecurrenceRule : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithInterval:(NSUInteger)interval frequency:(INRecurrenceFrequency)frequency;
/// Makes one from the given parts.
- (nonnull instancetype)initWithInterval:(NSUInteger)interval frequency:(INRecurrenceFrequency)frequency weeklyRecurrenceDays:(INDayOfWeekOptions)weeklyRecurrenceDays __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
/// The interval.
@property (readonly, nonatomic) NSUInteger interval;
/// The frequency.
@property (readonly, nonatomic) INRecurrenceFrequency frequency;
/// The weekly recurrence days.
@property (readonly, nonatomic) INDayOfWeekOptions weeklyRecurrenceDays API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@end

#ifdef __cplusplus
}
#endif
