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

/// The name of a format.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatName API_AVAILABLE(macos(10.4));
/// The code of a format.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatConstant API_AVAILABLE(macos(10.4));
/// The codec of a format.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatCodecType API_AVAILABLE(macos(10.4));
/// The code by which other systems know a format.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatFourCC API_AVAILABLE(macos(10.4));
/// Whether the pixels have an alpha.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatContainsAlpha API_AVAILABLE(macos(10.7));
/// Whether the pixels have a brightness and two color differences.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatContainsYCbCr API_AVAILABLE(macos(10.10));
/// Whether the pixels have red, green and blue.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatContainsRGB API_AVAILABLE(macos(10.10));
/// Whether the pixels are gray.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatContainsGrayscale API_AVAILABLE(macos(10.14));
/// Whether the pixels are the elements of a sensor.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatContainsSenselArray API_AVAILABLE(macos(13.0), ios(16.0));
/// Which values stand for black and white.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatComponentRange API_AVAILABLE(macos(10.10));
/// Those of video, with room at both ends.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatComponentRange_VideoRange API_AVAILABLE(macos(10.10));
/// The least and the greatest.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatComponentRange_FullRange API_AVAILABLE(macos(10.10));
/// Some in between, so that colors beyond them can be told.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatComponentRange_WideRange API_AVAILABLE(macos(10.10));
/// A dictionary for each plane, or one for the only plane.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatPlanes API_AVAILABLE(macos(10.4));
/// How many pixels a block is wide, 1 if it isn't said.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBlockWidth API_AVAILABLE(macos(10.4));
/// How many pixels a block is high, 1 if it isn't said.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBlockHeight API_AVAILABLE(macos(10.4));
/// How many bits a block has.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBitsPerBlock API_AVAILABLE(macos(10.4));
/// How many bits a component has.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatBitsPerComponent API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// What the number of blocks in a row is a multiple of.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBlockHorizontalAlignment API_AVAILABLE(macos(10.4));
/// What the number of blocks in a column is a multiple of.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBlockVerticalAlignment API_AVAILABLE(macos(10.4));
/// The bytes of a black block.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatBlackBlock API_AVAILABLE(macos(10.6));
/// How many pixels of the picture one of the plane is wide.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatHorizontalSubsampling API_AVAILABLE(macos(10.4));
/// How many pixels of the picture one of the plane is high.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatVerticalSubsampling API_AVAILABLE(macos(10.4));
/// The format OpenGL is told for the pixels.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatOpenGLFormat API_AVAILABLE(macos(10.4));
/// The type OpenGL is told for the pixels.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatOpenGLType API_AVAILABLE(macos(10.4));
/// The format in which OpenGL keeps the pixels.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatOpenGLInternalFormat API_AVAILABLE(macos(10.4));
/// The `CGBitmapInfo` of the pixels.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatCGBitmapInfo API_AVAILABLE(macos(10.4));
/// Whether QuickDraw can use the format.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatQDCompatibility API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// Whether Core Graphics can draw into the format.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatCGBitmapContextCompatibility API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// Whether a `CGImage` can have the format.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatCGImageCompatibility API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// Whether OpenGL can use the format.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelFormatOpenGLCompatibility API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// Whether OpenGL ES can use the format.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatOpenGLESCompatibility API_AVAILABLE(ios(5.0), tvos(9.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, watchos);
/// A function that fills the pixels around a picture of the program's own format.
typedef Boolean (*CVFillExtendedPixelsCallBack)(CVPixelBufferRef _Nonnull, void * _Nullable);

/// Such a function, and what it is handed.
typedef struct {
    CFIndex version;
    CVFillExtendedPixelsCallBack _Nullable fillCallBack;
    void * _Nullable refCon;
} CVFillExtendedPixelsCallBackData;
/// The data of a `CVFillExtendedPixelsCallBackData`.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelFormatFillExtendedPixelsCallback API_AVAILABLE(macos(10.4));
/// The description of a format, or NULL if it isn't known.
__attribute__((visibility("default"))) __attribute__((cf_returns_retained)) extern CFDictionaryRef _Nullable CVPixelFormatDescriptionCreateWithPixelFormatType(CFAllocatorRef _Nullable allocator, OSType pixelFormat) API_AVAILABLE(macos(10.4));
/// The codes of all known formats.
__attribute__((visibility("default"))) __attribute__((cf_returns_retained)) extern CFArrayRef _Nullable CVPixelFormatDescriptionArrayCreateWithAllPixelFormatTypes(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.4));
/// Makes a format of the program's own known.
__attribute__((visibility("default"))) extern void CVPixelFormatDescriptionRegisterDescriptionWithPixelFormatType(CFDictionaryRef _Nonnull description, OSType pixelFormat) API_AVAILABLE(macos(10.4));
/// A code as text: its four characters, or the number if they can't be read.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CVPixelFormatTypeCopyFourCharCodeString(OSType pixelFormat) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0));
/// Whether this device can use a compressed format.
__attribute__((visibility("default"))) extern Boolean CVIsCompressedPixelFormatAvailable(OSType pixelFormatType) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));

#ifdef __cplusplus
}
#endif
