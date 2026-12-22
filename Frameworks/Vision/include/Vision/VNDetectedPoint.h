#pragma once
#include <os/availability.h>
#import <Vision/VNGeometry.h>
#import <Vision/VNTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNDetectedPoint : VNPoint
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithX:(double)x y:(double)y __attribute__((unavailable));
- (nonnull instancetype)initWithLocation:(CGPoint)location __attribute__((unavailable));
@property (readonly) VNConfidence confidence;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNRecognizedPoint : VNDetectedPoint
@property (readonly, copy) VNRecognizedPointKey _Nonnull identifier;
@end

#ifdef __cplusplus
}
#endif
