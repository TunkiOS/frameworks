#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSImage/MPSImageTypes.h>

typedef id<MTLTexture> ((^MPSCopyAllocator))(MPSKernel * _Nonnull __strong, id<MTLCommandBuffer> _Nonnull __strong, id<MTLTexture> _Nonnull);
@class MPSImage;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSUnaryImageKernel : MPSKernel
@property (readwrite, nonatomic) MPSOffset offset;
@property (readwrite, nonatomic) MTLRegion clipRect;
@property (readwrite, nonatomic) MPSImageEdgeMode edgeMode;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (BOOL)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inPlaceTexture:(id<MTLTexture> _Nonnull * _Nonnull)texture fallbackCopyAllocator:(nullable MPSCopyAllocator)copyAllocator __attribute__((swift_name("encode(commandBuffer:inPlaceTexture:fallbackCopyAllocator:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture __attribute__((swift_name("encode(commandBuffer:sourceTexture:destinationTexture:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(nonnull MPSImage *)sourceImage destinationImage:(nonnull MPSImage *)destinationImage __attribute__((swift_name("encode(commandBuffer:sourceImage:destinationImage:)")));
- (MPSRegion)sourceRegionForDestinationSize:(MTLSize)destinationSize __attribute__((swift_name("sourceRegion(destinationSize:)")));
@end

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSBinaryImageKernel : MPSKernel
@property (readwrite, nonatomic) MPSOffset primaryOffset;
@property (readwrite, nonatomic) MPSOffset secondaryOffset;
@property (readwrite, nonatomic) MPSImageEdgeMode primaryEdgeMode;
@property (readwrite, nonatomic) MPSImageEdgeMode secondaryEdgeMode;
@property (readwrite, nonatomic) MTLRegion clipRect;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (BOOL)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryTexture:(nonnull id<MTLTexture>)primaryTexture inPlaceSecondaryTexture:(id<MTLTexture> _Nonnull * _Nonnull)inPlaceSecondaryTexture fallbackCopyAllocator:(nullable MPSCopyAllocator)copyAllocator __attribute__((swift_name("encode(commandBuffer:primaryTexture:inPlaceSecondaryTexture:fallbackCopyAllocator:)")));
- (BOOL)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inPlacePrimaryTexture:(id<MTLTexture> _Nonnull * _Nonnull)inPlacePrimaryTexture secondaryTexture:(nonnull id<MTLTexture>)secondaryTexture fallbackCopyAllocator:(nullable MPSCopyAllocator)copyAllocator __attribute__((swift_name("encode(commandBuffer:inPlacePrimaryTexture:secondaryTexture:fallbackCopyAllocator:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryTexture:(nonnull id<MTLTexture>)primaryTexture secondaryTexture:(nonnull id<MTLTexture>)secondaryTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture __attribute__((swift_name("encode(commandBuffer:primaryTexture:secondaryTexture:destinationTexture:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("encode(commandBuffer:primaryImage:secondaryImage:destinationImage:)")));
- (MPSRegion)primarySourceRegionForDestinationSize:(MTLSize)destinationSize;
- (MPSRegion)secondarySourceRegionForDestinationSize:(MTLSize)destinationSize;
@end

#ifdef __cplusplus
}
#endif
