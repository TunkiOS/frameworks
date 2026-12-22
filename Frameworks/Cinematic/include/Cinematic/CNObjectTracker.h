#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>
#import <Metal/Metal.h>
#import <Cinematic/CNDetectionTrack.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNBoundsPrediction : NSObject <NSCopying, NSMutableCopying>
@property CGRect normalizedBounds;
@property float confidence;
@end

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNObjectTracker : NSObject
@property (readonly, class) BOOL isSupported;
- (nonnull instancetype)initWithCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue;
- (nullable CNBoundsPrediction *)findObjectAtPoint:(CGPoint)point sourceImage:(nonnull CVPixelBufferRef)sourceImage;
- (BOOL)startTrackingAt:(CMTime)time within:(CGRect)normalizedBounds sourceImage:(nonnull CVPixelBufferRef)sourceImage sourceDisparity:(nonnull CVPixelBufferRef)sourceDisparity;
- (nullable CNBoundsPrediction *)continueTrackingAt:(CMTime)time sourceImage:(nonnull CVPixelBufferRef)sourceImage sourceDisparity:(nonnull CVPixelBufferRef)sourceDisparity;
- (nonnull CNDetectionTrack *)finishDetectionTrack;
- (void)resetDetectionTrack;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
