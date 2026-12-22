#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INRecurrenceFrequency.h>
#import <Intents/INDayOfWeekOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INRecurrenceRule : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithInterval:(NSUInteger)interval frequency:(INRecurrenceFrequency)frequency;
- (nonnull instancetype)initWithInterval:(NSUInteger)interval frequency:(INRecurrenceFrequency)frequency weeklyRecurrenceDays:(INDayOfWeekOptions)weeklyRecurrenceDays __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@property (readonly, nonatomic) NSUInteger interval;
@property (readonly, nonatomic) INRecurrenceFrequency frequency;
@property (readonly, nonatomic) INDayOfWeekOptions weeklyRecurrenceDays API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@end

#ifdef __cplusplus
}
#endif
