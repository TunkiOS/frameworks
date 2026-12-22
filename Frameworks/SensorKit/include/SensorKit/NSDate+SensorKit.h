#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRAbsoluteTime.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@interface NSDate(SensorKit)
+ (nonnull instancetype)dateWithSRAbsoluteTime:(SRAbsoluteTime)time;
- (nonnull instancetype)initWithSRAbsoluteTime:(SRAbsoluteTime)time;
@property (readonly) SRAbsoluteTime srAbsoluteTime;
@end

#ifdef __cplusplus
}
#endif
