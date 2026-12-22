#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SRWristLocation : NSInteger;
typedef enum SRWristLocation SRWristLocation;

enum API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos) SRWristLocation : NSInteger {
    SRWristLocationLeft,
    SRWristLocationRight
};
enum __attribute__((enum_extensibility(open))) SRCrownOrientation : NSInteger;
typedef enum SRCrownOrientation SRCrownOrientation;

enum API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos) SRCrownOrientation : NSInteger {
    SRCrownOrientationLeft,
    SRCrownOrientationRight
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRWristDetection : NSObject
@property (readonly) BOOL onWrist;
@property (readonly) SRWristLocation wristLocation;
@property (readonly) SRCrownOrientation crownOrientation;
@property (readonly, strong, nullable) NSDate *onWristDate API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, strong, nullable) NSDate *offWristDate API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(macos, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
