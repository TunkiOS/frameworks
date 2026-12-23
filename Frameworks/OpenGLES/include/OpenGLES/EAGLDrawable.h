#pragma once
#include <os/availability.h>
#import <OpenGLES/EAGL.h>
#import <OpenGLES/OpenGLESAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Whether the picture stays after it is shown, as a number.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kEAGLDrawablePropertyRetainedBacking API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
/// How colors are stored: one of the formats below.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kEAGLDrawablePropertyColorFormat API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
/// 8 bits for each of red, green, blue and alpha.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kEAGLColorFormatRGBA8 API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
/// 5, 6 and 5 bits for red, green and blue.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kEAGLColorFormatRGB565 API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
/// 8 bits for each, on the curve of sRGB.
__attribute__((visibility("default"))) extern NSString *const _Nonnull kEAGLColorFormatSRGBA8 API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));

/// Something that a renderbuffer can be shown in, such as `CAEAGLLayer`.
API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0))
@protocol EAGLDrawable
/// How it stores a picture, by the keys above.
@property (copy, nullable) NSDictionary<NSString *,id> *drawableProperties;
@end

/// Showing renderbuffers.
API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0))
@interface EAGLContext(EAGLContextDrawableAdditions)
/// Gives the bound renderbuffer room for a picture of the size of a drawable, which it is shown in from then on. Nil parts the two.
- (BOOL)renderbufferStorage:(NSUInteger)target fromDrawable:(nullable id<EAGLDrawable>)drawable;
/// Shows the bound renderbuffer in its drawable. Frames that come faster than those of a display wait.
- (BOOL)presentRenderbuffer:(NSUInteger)target;
/// Shows it at a time, in seconds since the system started.
- (BOOL)presentRenderbuffer:(NSUInteger)target atTime:(CFTimeInterval)presentationTime;
/// Shows it once the picture before has been there for some seconds.
- (BOOL)presentRenderbuffer:(NSUInteger)target afterMinimumDuration:(CFTimeInterval)duration;
@end

#ifdef __cplusplus
}
#endif
