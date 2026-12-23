#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CIImage.h>

@protocol MTLTexture;
@protocol MTLCommandBuffer;

/// Images whose pixels an object provides.
@interface CIImage(CIImageProvider)
/// A new image that asks an object for its pixels.
+ (nonnull CIImage *)imageWithImageProvider:(nonnull id)provider size:(size_t)width :(size_t)height format:(CIFormat)format colorSpace:(nullable CGColorSpaceRef)colorSpace options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.4));
/// Makes an image that asks an object for its pixels.
- (nonnull instancetype)initWithImageProvider:(nonnull id)provider size:(size_t)width :(size_t)height format:(CIFormat)format colorSpace:(nullable CGColorSpaceRef)colorSpace options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.4));
@end

/// What such an object has.
@interface NSObject(CIImageProvider)
/// Writes a part of the image, the top row first.
- (void)provideImageData:(nonnull void *)data bytesPerRow:(size_t)rowbytes origin:(size_t)originx :(size_t)originy size:(size_t)width :(size_t)height userInfo:(nullable id)info;
/// Writes a part of the image to a texture.
- (void)provideImageToMTLTexture:(nonnull id<MTLTexture>)texture commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer originx:(size_t)originx originy:(size_t)originy width:(size_t)width height:(size_t)height userInfo:(nullable id)info API_AVAILABLE(macos(26.0));
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
/// The size of the parts that are asked for.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageProviderTileSize API_AVAILABLE(macos(10.4));
/// An object that is passed along.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageProviderUserInfo API_AVAILABLE(macos(10.4));
#endif

#ifdef __cplusplus
}
#endif
