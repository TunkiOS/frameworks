#pragma once
#include <os/availability.h>
#import <PHASE/PHASEObject.h>
#import <PHASE/PHASETypes.h>

@class PHASEEngine;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEListener : PHASEObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine __attribute__((objc_designated_initializer));
@property (assign, nonatomic) double gain;
@property (assign, nonatomic) PHASEAutomaticHeadTrackingFlags automaticHeadTrackingFlags API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
