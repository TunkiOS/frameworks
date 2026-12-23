#pragma once
#include <os/availability.h>
#include <ImageIO/ImageIOBase.h>
#include <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) CGImageAnimationStatus : OSStatus;
/// What came of starting an animation.
typedef enum CGImageAnimationStatus CGImageAnimationStatus;

enum CGImageAnimationStatus : OSStatus {
    /// An argument or option has no sense, such as an image to start with that isn't there.
    kCGImageAnimationStatus_ParameterError = -22140,
    /// The file is no animation that can be read.
    kCGImageAnimationStatus_CorruptInputImage = -22141,
    /// The kind of file has no animations.
    kCGImageAnimationStatus_UnsupportedFormat = -22142,
    /// A part of the file is missing.
    kCGImageAnimationStatus_IncompleteInputImage = -22143,
    /// There wasn't enough memory.
    kCGImageAnimationStatus_AllocationFailure = -22144
};
#else
/// What came of starting an animation.
typedef OSStatus CGImageAnimationStatus;

enum {
    /// An argument or option has no sense, such as an image to start with that isn't there.
    kCGImageAnimationStatus_ParameterError = -22140,
    /// The file is no animation that can be read.
    kCGImageAnimationStatus_CorruptInputImage = -22141,
    /// The kind of file has no animations.
    kCGImageAnimationStatus_UnsupportedFormat = -22142,
    /// A part of the file is missing.
    kCGImageAnimationStatus_IncompleteInputImage = -22143,
    /// There wasn't enough memory.
    kCGImageAnimationStatus_AllocationFailure = -22144
};
#endif
/// An option: the image that is shown first.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAnimationStartIndex API_AVAILABLE(macos(10.15), ios(13.0));
/// An option: seconds between images. The file's own times count more.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAnimationDelayTime API_AVAILABLE(macos(10.15), ios(13.0));
/// An option: how often all is shown; forever without it.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAnimationLoopCount API_AVAILABLE(macos(10.15), ios(13.0));
/// Gets the index of an image, the image, and a flag to end the animation with.
typedef void (^CGImageSourceAnimationBlock)(size_t, CGImageRef _Nonnull, bool * _Nonnull);
/// Shows the images of an animated GIF or PNG at a URL, one by one at their times, by calling a block on the main thread.
__attribute__((visibility("default"))) extern OSStatus CGAnimateImageAtURLWithBlock(CFURLRef _Nonnull url, CFDictionaryRef _Nullable options, CGImageSourceAnimationBlock _Nonnull block) API_AVAILABLE(macos(10.15), ios(13.0));
/// Shows the images of an animated GIF or PNG one by one at their times, by calling a block on the main thread.
__attribute__((visibility("default"))) extern OSStatus CGAnimateImageDataWithBlock(CFDataRef _Nonnull data, CFDictionaryRef _Nullable options, CGImageSourceAnimationBlock _Nonnull block) API_AVAILABLE(macos(10.15), ios(13.0));

#ifdef __cplusplus
}
#endif
