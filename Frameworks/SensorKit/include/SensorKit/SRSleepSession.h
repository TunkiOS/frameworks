#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), watchos(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, macos)
@interface SRSleepSession : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) NSDate * _Nonnull startDate;
@property (readonly, assign, nonatomic) NSTimeInterval duration;
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@end

#ifdef __cplusplus
}
#endif
