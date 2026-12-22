#pragma once
#include <os/availability.h>
#import <SensorKit/SRAbsoluteTime.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRSourceDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos)
@interface SRFetchResult<SampleType> : NSObject <NSCopying>
@property (readonly, copy) SampleType _Nonnull sample;
@property (readonly, assign) SRAbsoluteTime timestamp;
@property (readonly, nonatomic, strong, nullable) SRSourceDevice *sourceDevice API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
