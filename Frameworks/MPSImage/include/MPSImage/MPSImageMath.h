#pragma once
#include <os/availability.h>
#import <MPSImage/MPSImageKernel.h>
#import <simd/simd.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSImageArithmetic : MPSBinaryImageKernel
@property (readwrite, nonatomic) float primaryScale;
@property (readwrite, nonatomic) float secondaryScale;
@property (readwrite, nonatomic) float bias;
@property (readwrite, nonatomic) MTLSize primaryStrideInPixels;
@property (readwrite, nonatomic) MTLSize secondaryStrideInPixels;
@property (readwrite, nonatomic) float minimumValue API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, nonatomic) float maximumValue API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSImageAdd : MPSImageArithmetic
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSImageSubtract : MPSImageArithmetic
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSImageMultiply : MPSImageArithmetic
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSImageDivide : MPSImageArithmetic
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
