#pragma once
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVImageBuffer.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stddef.h>
#include <stdint.h>
#ifdef __OBJC__

@protocol MTLTexture;
/// A Metal texture in the memory of a picture.
typedef CVImageBufferRef CVMetalTextureRef;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
/// The Core Foundation type of these textures.
__attribute__((visibility("default"))) extern CFTypeID CVMetalTextureGetTypeID(void) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The Metal texture.
__attribute__((visibility("default"))) extern id<MTLTexture> _Nullable CVMetalTextureGetTexture(CVMetalTextureRef _Nonnull image) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// Whether the first row of the texture is the top of the picture.
__attribute__((visibility("default"))) extern Boolean CVMetalTextureIsFlipped(CVMetalTextureRef _Nonnull image) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// Where the corners of the part to be seen are in the texture, from 0 to 1.
__attribute__((visibility("default"))) extern void CVMetalTextureGetCleanTexCoords(CVMetalTextureRef _Nonnull image, float lowerLeft[_Nonnull 2], float lowerRight[_Nonnull 2], float upperRight[_Nonnull 2], float upperLeft[_Nonnull 2]) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
#endif
/// Among a texture's attributes, what the texture is for, a number of `MTLTextureUsage`.
__attribute__((visibility("default"))) extern const CFStringRef kCVMetalTextureUsage API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Among a texture's attributes, where the texture is kept, a number of `MTLStorageMode`.
__attribute__((visibility("default"))) extern const CFStringRef kCVMetalTextureStorageMode API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
