#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFoundation.h>
#import <Metal/Metal.h>

@class CNRenderingSessionFrameAttributes;
@class CNRenderingSessionAttributes;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CNRenderingQuality : NSInteger;
typedef enum CNRenderingQuality CNRenderingQuality;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) CNRenderingQuality : NSInteger {
    CNRenderingQualityThumbnail,
    CNRenderingQualityPreview,
    CNRenderingQualityExport,
    CNRenderingQualityExportHigh
};

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNRenderingSessionAttributes : NSObject
+ (void)loadFromAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(CNRenderingSessionAttributes * _Nullable __strong, NSError * _Nullable))completionHandler;
@property (readonly) NSInteger renderingVersion;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNRenderingSessionFrameAttributes : NSObject <NSCopying, NSMutableCopying>
- (nullable instancetype)initWithSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer sessionAttributes:(nonnull CNRenderingSessionAttributes *)sessionAttributes;
- (nullable instancetype)initWithTimedMetadataGroup:(nonnull AVTimedMetadataGroup *)metadataGroup sessionAttributes:(nonnull CNRenderingSessionAttributes *)sessionAttributes;
@property float focusDisparity;
@property float fNumber;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNRenderingSession : NSObject
- (nonnull instancetype)initWithCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue sessionAttributes:(nonnull CNRenderingSessionAttributes *)sessionAttributes preferredTransform:(CGAffineTransform)preferredTransform quality:(CNRenderingQuality)quality;
@property (readonly, strong) id<MTLCommandQueue> _Nonnull commandQueue;
@property (readonly, strong) CNRenderingSessionAttributes * _Nonnull sessionAttributes;
@property (readonly) CGAffineTransform preferredTransform;
@property (readonly) CNRenderingQuality quality;
- (BOOL)encodeRenderToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer frameAttributes:(nonnull CNRenderingSessionFrameAttributes *)frameAttributes sourceImage:(nonnull CVPixelBufferRef)sourceImage sourceDisparity:(CVPixelBufferRef _Nullable)sourceDisparity destinationImage:(nonnull CVPixelBufferRef)destinationImage;
- (BOOL)encodeRenderToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer frameAttributes:(nonnull CNRenderingSessionFrameAttributes *)frameAttributes sourceImage:(nonnull CVPixelBufferRef)sourceImage sourceDisparity:(CVPixelBufferRef _Nullable)sourceDisparity destinationRGBA:(nonnull id<MTLTexture>)destinationRGBA;
- (BOOL)encodeRenderToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer frameAttributes:(nonnull CNRenderingSessionFrameAttributes *)frameAttributes sourceImage:(nonnull CVPixelBufferRef)sourceImage sourceDisparity:(CVPixelBufferRef _Nullable)sourceDisparity destinationLuma:(nonnull id<MTLTexture>)destinationLuma destinationChroma:(nonnull id<MTLTexture>)destinationChroma;
@property (readonly, strong, class) NSArray<NSNumber *> * _Nonnull sourcePixelFormatTypes;
@property (readonly, strong, class) NSArray<NSNumber *> * _Nonnull destinationPixelFormatTypes;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
