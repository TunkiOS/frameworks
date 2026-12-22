#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMSampleBuffer.h>
#import <CoreMedia/CMFormatDescription.h>
#import <CoreFoundation/CoreFoundation.h>
#import <VideoToolbox/VideoToolbox.h>
#import <CoreVideo/CVPixelBuffer.h>

@protocol MEVideoDecoder;
@class MEVideoDecoderPixelBufferManager;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol MEVideoDecoderExtension <NSObject>
- (nonnull instancetype)init;
- (id<MEVideoDecoder> _Nullable)videoDecoderWithCodecType:(CMVideoCodecType)codecType videoFormatDescription:(nonnull CMVideoFormatDescriptionRef)videoFormatDescription videoDecoderSpecifications:(nonnull NSDictionary<NSString *,id> *)videoDecoderSpecifications extensionDecoderPixelBufferManager:(nonnull MEVideoDecoderPixelBufferManager *)extensionDecoderPixelBufferManager error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("makeVideoDecoder(codecType:videoFormatDescription:videoDecoderSpecifications:pixelBufferManager:)")));
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MEVideoDecoderPixelBufferManager : NSObject
@property (readwrite, copy, nonatomic) NSDictionary<NSString *,id> * _Nonnull pixelBufferAttributes;
- (CVPixelBufferRef _Nullable)createPixelBufferAndReturnError:(NSError * _Nullable * _Nullable)error __attribute__((cf_returns_retained)) __attribute__((swift_name("makePixelBuffer()")));
- (void)registerCustomPixelFormat:(nonnull NSDictionary<NSString *,id> *)customPixelFormat;
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MEDecodeFrameOptions : NSObject
@property (readwrite) BOOL doNotOutputFrame;
@property (readwrite) BOOL realTimePlayback;
@end

extern const NSNotificationName MEVideoDecoderReadyForMoreMediaDataDidChangeNotification API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MEDecodeFrameStatus : NSUInteger;
typedef enum MEDecodeFrameStatus MEDecodeFrameStatus;

enum API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) MEDecodeFrameStatus : NSUInteger {
    MEDecodeFrameNoStatus = 0UL,
    MEDecodeFrameFrameDropped = 1UL << 0
};

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol MEVideoDecoder <NSObject>
@optional
@property (readonly) BOOL producesRAWOutput;
@property (readonly) BOOL contentHasInterframeDependencies;
@property (readwrite) NSInteger recommendedThreadCount;
@property (readonly) NSInteger actualThreadCount;
@property (readonly) NSArray<NSNumber *> * _Nonnull supportedPixelFormatsOrderedByQuality;
@property (readwrite) CGSize reducedResolution;
@property (readonly) NSArray<NSNumber *> * _Nonnull pixelFormatsWithReducedResolutionDecodeSupport;
@required
@property (readonly, getter=isReadyForMoreMediaData, nonatomic) BOOL readyForMoreMediaData;
- (void)decodeFrameFromSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer options:(nonnull MEDecodeFrameOptions *)options completionHandler:(nonnull void (^)(CVImageBufferRef _Nullable, MEDecodeFrameStatus, NSError * _Nullable))completionHandler;
@optional
- (BOOL)canAcceptFormatDescription:(nonnull CMFormatDescriptionRef)formatDescription;
@end

#ifdef __cplusplus
}
#endif
