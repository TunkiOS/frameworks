#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVTimedMetadataGroup.h>
#import <AVFoundation/AVSpatialVideoConfiguration.h>
#import <CoreVideo/CVPixelBufferPool.h>
#import <CoreMedia/CMTimeRange.h>
#import <CoreMedia/CMSampleBuffer.h>
#import <CoreMedia/CMTaggedBufferGroup.h>

typedef struct {
    NSInteger horizontalSpacing;
    NSInteger verticalSpacing;
} AVPixelAspectRatio;

typedef struct {
    CGFloat left;
    CGFloat top;
    CGFloat right;
    CGFloat bottom;
} AVEdgeWidths;
@class AVVideoComposition;
@class AVAsynchronousVideoCompositionRequest;
@protocol AVVideoCompositionInstruction;
@class AVVideoCompositionRenderContextInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVVideoCompositionRenderContext : NSObject {
@private
    AVVideoCompositionRenderContextInternal *_internal;
}
@property (readonly, nonatomic) CGSize size;
@property (readonly, nonatomic) CGAffineTransform renderTransform;
@property (readonly, nonatomic) float renderScale;
@property (readonly, nonatomic) AVPixelAspectRatio pixelAspectRatio;
@property (readonly, nonatomic) AVEdgeWidths edgeWidths;
@property (readonly, nonatomic) BOOL highQualityRendering;
/// How several tracks of pictures become one. Not offered here.
@property (readonly, nonatomic) AVVideoComposition * _Nonnull videoComposition;
- (nullable CVPixelBufferRef)newPixelBuffer __attribute__((cf_returns_retained));
@end

@class AVVideoCompositionRenderHintInternal;

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVVideoCompositionRenderHint : NSObject {
@private
    AVVideoCompositionRenderHintInternal *_internal;
}
@property (readonly, nonatomic) CMTime startCompositionTime;
@property (readonly, nonatomic) CMTime endCompositionTime;
@end

API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVVideoCompositing <NSObject>
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *sourcePixelBufferAttributes;
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull requiredPixelBufferAttributesForRenderContext;
- (void)renderContextChanged:(nonnull AVVideoCompositionRenderContext *)newRenderContext;
- (void)startVideoCompositionRequest:(nonnull AVAsynchronousVideoCompositionRequest *)asyncVideoCompositionRequest;
@optional
- (void)cancelAllPendingVideoCompositionRequests;
@property (readonly, nonatomic) BOOL supportsWideColorSourceFrames API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) BOOL supportsHDRSourceFrames API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) BOOL supportsSourceTaggedBuffers API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) BOOL canConformColorOfSourceFrames API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (void)anticipateRenderingUsingHint:(nonnull AVVideoCompositionRenderHint *)renderHint API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)prerollForRenderingUsingHint:(nonnull AVVideoCompositionRenderHint *)renderHint API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAsynchronousVideoCompositionRequestInternal;

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAsynchronousVideoCompositionRequest : NSObject <NSCopying> {
@private
    AVAsynchronousVideoCompositionRequestInternal *_internal;
}
@property (readonly, nonatomic) AVVideoCompositionRenderContext * _Nonnull renderContext;
@property (readonly, nonatomic) CMTime compositionTime;
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull sourceTrackIDs;
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *sourceSampleDataTrackIDs API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) id<AVVideoCompositionInstruction> _Nonnull videoCompositionInstruction;
- (nullable CVPixelBufferRef)sourceFrameByTrackID:(CMPersistentTrackID)trackID __attribute__((cf_returns_not_retained));
- (nullable CMSampleBufferRef)sourceSampleBufferByTrackID:(CMPersistentTrackID)trackID __attribute__((cf_returns_not_retained));
- (nullable AVTimedMetadataGroup *)sourceTimedMetadataByTrackID:(CMPersistentTrackID)trackID API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)finishWithComposedVideoFrame:(nonnull CVPixelBufferRef)composedVideoFrame;
- (void)finishWithError:(nonnull NSError *)error;
- (void)finishCancelledRequest;
- (nullable CMTaggedBufferGroupRef)sourceTaggedBufferGroupByTrackID:(CMPersistentTrackID)trackID __attribute__((swift_private)) __attribute__((cf_returns_not_retained)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
- (void)finishWithComposedTaggedBufferGroup:(nonnull CMTaggedBufferGroupRef)taggedBufferGroup __attribute__((swift_private)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
- (void)attachSpatialVideoConfiguration:(nullable AVSpatialVideoConfiguration *)spatialVideoConfiguration toPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer __attribute__((swift_private)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

@class AVAsynchronousCIImageFilteringRequestInternal;
@class CIImage;
@class CIContext;

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAsynchronousCIImageFilteringRequest : NSObject <NSCopying> {
@private
    AVAsynchronousCIImageFilteringRequestInternal *_internal;
}
@property (readonly, nonatomic) CGSize renderSize;
@property (readonly, nonatomic) CMTime compositionTime;
@property (readonly, nonatomic) CIImage * _Nonnull sourceImage;
- (void)finishWithImage:(nonnull CIImage *)filteredImage context:(nullable CIContext *)context;
- (void)finishWithError:(nonnull NSError *)error;
@end

API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVVideoCompositionInstruction <NSObject>
/// The part of the time that it is about.
@property (readonly, nonatomic) CMTimeRange timeRange;
@property (readonly, nonatomic) BOOL enablePostProcessing;
@property (readonly, nonatomic) BOOL containsTweening;
@property (readonly, nonatomic, nullable) NSArray<NSValue *> *requiredSourceTrackIDs;
@property (readonly, nonatomic) CMPersistentTrackID passthroughTrackID;
@optional
@property (readonly, nonatomic, nonnull) NSArray<NSNumber *> *requiredSourceSampleDataTrackIDs API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
