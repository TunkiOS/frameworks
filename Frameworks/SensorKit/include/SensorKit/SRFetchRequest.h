#pragma once
#include <os/availability.h>
#import <SensorKit/SRAbsoluteTime.h>
#import <SensorKit/SRDevice.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos)
@interface SRFetchRequest : NSObject
@property (assign) SRAbsoluteTime from;
@property (assign) SRAbsoluteTime to;
@property (strong) SRDevice * _Nonnull device;
@end

#ifdef __cplusplus
}
#endif
