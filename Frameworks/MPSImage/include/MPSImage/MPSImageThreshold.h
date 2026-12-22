#pragma once
#include <os/availability.h>
#import <MPSImage/MPSImageKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageThresholdBinary : MPSUnaryImageKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device thresholdValue:(float)thresholdValue maximumValue:(float)maximumValue linearGrayColorTransform:(const float * _Nullable)transform __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@property (readonly, nonatomic) float thresholdValue;
@property (readonly, nonatomic) float maximumValue;
@property (readonly, nonatomic, nonnull) const float *transform;
@end

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageThresholdBinaryInverse : MPSUnaryImageKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device thresholdValue:(float)thresholdValue maximumValue:(float)maximumValue linearGrayColorTransform:(const float * _Nullable)transform __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@property (readonly, nonatomic) float thresholdValue;
@property (readonly, nonatomic) float maximumValue;
@property (readonly, nonatomic, nonnull) const float *transform;
@end

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageThresholdTruncate : MPSUnaryImageKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device thresholdValue:(float)thresholdValue linearGrayColorTransform:(const float * _Nullable)transform __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@property (readonly, nonatomic) float thresholdValue;
@property (readonly, nonatomic, nonnull) const float *transform;
@end

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageThresholdToZero : MPSUnaryImageKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device thresholdValue:(float)thresholdValue linearGrayColorTransform:(const float * _Nullable)transform __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@property (readonly, nonatomic) float thresholdValue;
@property (readonly, nonatomic, nonnull) const float *transform;
@end

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageThresholdToZeroInverse : MPSUnaryImageKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device thresholdValue:(float)thresholdValue linearGrayColorTransform:(const float * _Nullable)transform __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@property (readonly, nonatomic) float thresholdValue;
@property (readonly, nonatomic, nonnull) const float *transform;
@end

#ifdef __cplusplus
}
#endif
