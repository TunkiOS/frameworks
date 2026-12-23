#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMFormatDescription.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) __attribute__((swift_private))
@interface AVSpatialVideoConfiguration : NSObject
@property (copy, atomic, nullable) NSArray<NSDictionary<NSString *,id> *> *cameraCalibrationDataLensCollection;
@property (copy, atomic, nullable) NSNumber *horizontalFieldOfView;
@property (copy, atomic, nullable) NSNumber *cameraSystemBaseline;
@property (copy, atomic, nullable) NSNumber *disparityAdjustment;
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithFormatDescription:(nonnull CMFormatDescriptionRef)formatDescription;
@end

#ifdef __cplusplus
}
#endif
