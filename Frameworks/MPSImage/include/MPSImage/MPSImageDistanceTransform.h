#pragma once
#include <os/availability.h>
#import <MPSImage/MPSImageKernel.h>
#import <simd/simd.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSImageEuclideanDistanceTransform : MPSUnaryImageKernel
@property (readwrite, nonatomic) float searchLimitRadius API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
