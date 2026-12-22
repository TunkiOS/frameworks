#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>
#import <SensorKit/SRWristTemperature.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRWristTemperatureSession : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) NSDate * _Nonnull startDate;
@property (readonly, nonatomic) NSTimeInterval duration;
@property (readonly, copy, nonatomic) NSString * _Nonnull version;
@property (readonly, copy, nonatomic) NSEnumerator<SRWristTemperature *> *temperatures __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
