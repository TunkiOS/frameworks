#pragma once
#include <os/availability.h>
#import <MPSImage/MPSImageKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSImageScale : MPSUnaryImageKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@property (readwrite, nonatomic, nullable) const MPSScaleTransform *scaleTransform;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@end

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageLanczosScale : MPSImageScale
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSImageBilinearScale : MPSImageScale
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@end

#ifdef __cplusplus
}
#endif
