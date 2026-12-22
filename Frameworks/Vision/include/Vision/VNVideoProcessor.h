#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Vision/VNDefines.h>
#import <Vision/VNRequest.h>
#import <Vision/VNTypes.h>
#import <CoreMedia/CoreMedia.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("VNVideoProcessor.Cadence")))
@interface VNVideoProcessorCadence : NSObject <NSCopying>
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("VNVideoProcessor.FrameRateCadence")))
@interface VNVideoProcessorFrameRateCadence : VNVideoProcessorCadence
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithFrameRate:(NSInteger)frameRate __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(_:)")));
@property (readonly) NSInteger frameRate;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("VNVideoProcessor.TimeIntervalCadence")))
@interface VNVideoProcessorTimeIntervalCadence : VNVideoProcessorCadence
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithTimeInterval:(CFTimeInterval)timeInterval __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(_:)")));
@property (readonly) CFTimeInterval timeInterval;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("VNVideoProcessor.RequestProcessingOptions")))
@interface VNVideoProcessorRequestProcessingOptions : NSObject <NSCopying>
@property (readwrite, copy, nullable) VNVideoProcessorCadence *cadence;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNVideoProcessor : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)videoURL;
- (BOOL)addRequest:(nonnull VNRequest *)request processingOptions:(nonnull VNVideoProcessorRequestProcessingOptions *)processingOptions error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("addRequest(_:processingOptions:)")));
- (BOOL)addRequest:(nonnull VNRequest *)request withProcessingOptions:(nonnull NSDictionary<VNVideoProcessingOption,id> *)processingOptions error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
- (BOOL)removeRequest:(nonnull VNRequest *)request error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("removeRequest(_:)")));
- (BOOL)analyzeTimeRange:(CMTimeRange)timeRange error:(NSError * _Nullable * _Nullable)error;
- (BOOL)analyzeWithTimeRange:(CMTimeRange)timeRange error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(11.0, 11.0), ios(14.0, 14.0), tvos(14.0, 14.0));
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif
