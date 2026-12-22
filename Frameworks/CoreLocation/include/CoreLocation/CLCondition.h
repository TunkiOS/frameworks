#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>

#define CL_TARGET_SUPPORTS_CONDITIONS 1

#ifdef __cplusplus
extern "C" {
#endif

/// Something that can be watched. The subclasses are the kinds.
__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLCondition : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
