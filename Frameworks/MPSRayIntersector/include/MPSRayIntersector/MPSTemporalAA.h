#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>
#import <MPSCore/MPSKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSTemporalAA : MPSKernel <NSSecureCoding, NSCopying>
@property (nonatomic) float blendFactor;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
- (void)encodeWithCoder:(NSCoder * _Nonnull)coder;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture previousTexture:(nonnull id<MTLTexture>)previousTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture motionVectorTexture:(nullable id<MTLTexture>)motionVectorTexture depthTexture:(nullable id<MTLTexture>)depthTexture;
@end

#ifdef __cplusplus
}
#endif
