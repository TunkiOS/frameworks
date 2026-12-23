#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreVideo/CVPixelBuffer.h>
#import <AVFoundation/AVBase.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVRenderedCaptionImage : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) CVPixelBufferRef _Nonnull pixelBuffer API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (readonly, nonatomic) CGPoint position;
@end

#ifdef __cplusplus
}
#endif
