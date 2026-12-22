#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#include <CoreVideo/CoreVideo.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFArray.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatName API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatConstant API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatCodecType API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatFourCC API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatContainsAlpha API_AVAILABLE(macos(10.7));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatContainsYCbCr API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatContainsRGB API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatContainsGrayscale API_AVAILABLE(macos(10.14));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatContainsSenselArray API_AVAILABLE(macos(13.0), ios(16.0));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatComponentRange API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatComponentRange_VideoRange API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatComponentRange_FullRange API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatComponentRange_WideRange API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatPlanes API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBlockWidth API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBlockHeight API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBitsPerBlock API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatBitsPerComponent API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBlockHorizontalAlignment API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBlockVerticalAlignment API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBlackBlock API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatHorizontalSubsampling API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatVerticalSubsampling API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatOpenGLFormat API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatOpenGLType API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatOpenGLInternalFormat API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatCGBitmapInfo API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatQDCompatibility API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatCGBitmapContextCompatibility API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatCGImageCompatibility API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatOpenGLCompatibility API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatOpenGLESCompatibility API_AVAILABLE(ios(5.0), tvos(9.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, watchos);
typedef Boolean (*CVFillExtendedPixelsCallBack)(CVPixelBufferRef _Nonnull, void * _Nullable);

typedef struct {
    CFIndex version;
    CVFillExtendedPixelsCallBack _Nullable fillCallBack;
    void * _Nullable refCon;
} CVFillExtendedPixelsCallBackData;
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatFillExtendedPixelsCallback API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) __attribute__((cf_returns_retained)) extern CFDictionaryRef _Nullable CVPixelFormatDescriptionCreateWithPixelFormatType(CFAllocatorRef _Nullable allocator, OSType pixelFormat) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) __attribute__((cf_returns_retained)) extern CFArrayRef _Nullable CVPixelFormatDescriptionArrayCreateWithAllPixelFormatTypes(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern void CVPixelFormatDescriptionRegisterDescriptionWithPixelFormatType(CFDictionaryRef _Nonnull description, OSType pixelFormat) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CVPixelFormatTypeCopyFourCharCodeString(OSType pixelFormat) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0));
__attribute__((visibility("default"))) extern Boolean CVIsCompressedPixelFormatAvailable(OSType pixelFormatType) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));

#ifdef __cplusplus
}
#endif
