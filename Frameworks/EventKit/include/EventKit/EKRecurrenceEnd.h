#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <EventKit/EventKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKRecurrenceEnd : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)recurrenceEndWithEndDate:(nonnull NSDate *)endDate;
+ (nonnull instancetype)recurrenceEndWithOccurrenceCount:(NSUInteger)occurrenceCount;
@property (readonly, nonatomic, nullable) NSDate *endDate;
@property (readonly, nonatomic) NSUInteger occurrenceCount;
@end

#ifdef __cplusplus
}
#endif
