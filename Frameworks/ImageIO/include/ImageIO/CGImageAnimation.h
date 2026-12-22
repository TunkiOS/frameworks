#pragma once
#include <os/availability.h>
#include <ImageIO/ImageIOBase.h>
#include <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) CGImageAnimationStatus : OSStatus;
typedef enum CGImageAnimationStatus CGImageAnimationStatus;

enum CGImageAnimationStatus : OSStatus {
    kCGImageAnimationStatus_ParameterError = -22140,
    kCGImageAnimationStatus_CorruptInputImage = -22141,
    kCGImageAnimationStatus_UnsupportedFormat = -22142,
    kCGImageAnimationStatus_IncompleteInputImage = -22143,
    kCGImageAnimationStatus_AllocationFailure = -22144
};
#else
typedef OSStatus CGImageAnimationStatus;

enum {
    kCGImageAnimationStatus_ParameterError = -22140,
    kCGImageAnimationStatus_CorruptInputImage = -22141,
    kCGImageAnimationStatus_UnsupportedFormat = -22142,
    kCGImageAnimationStatus_IncompleteInputImage = -22143,
    kCGImageAnimationStatus_AllocationFailure = -22144
};
#endif
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAnimationStartIndex API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAnimationDelayTime API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAnimationLoopCount API_AVAILABLE(macos(10.15), ios(13.0));
typedef void (^CGImageSourceAnimationBlock)(size_t, CGImageRef _Nonnull, bool * _Nonnull);
__attribute__((visibility("default"))) extern OSStatus CGAnimateImageAtURLWithBlock(CFURLRef _Nonnull url, CFDictionaryRef _Nullable options, CGImageSourceAnimationBlock _Nonnull block) API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern OSStatus CGAnimateImageDataWithBlock(CFDataRef _Nonnull data, CFDictionaryRef _Nullable options, CGImageSourceAnimationBlock _Nonnull block) API_AVAILABLE(macos(10.15), ios(13.0));

#ifdef __cplusplus
}
#endif
