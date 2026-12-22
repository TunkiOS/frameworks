#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVAsset;
@class AVAssetReaderOutput;
@class AVAssetReaderInternal;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAssetReaderStatus : NSInteger;
typedef enum AVAssetReaderStatus AVAssetReaderStatus;

enum AVAssetReaderStatus : NSInteger {
    AVAssetReaderStatusUnknown = 0,
    AVAssetReaderStatusReading = 1,
    AVAssetReaderStatusCompleted = 2,
    AVAssetReaderStatusFailed = 3,
    AVAssetReaderStatusCancelled = 4
};

API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReader : NSObject {
@private
    AVAssetReaderInternal *_priv;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable instancetype)assetReaderWithAsset:(nonnull AVAsset *)asset error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithAsset:(nonnull AVAsset *)asset error:(NSError * _Nullable * _Nullable)outError __attribute__((objc_designated_initializer));
@property (readonly, retain, nonatomic) AVAsset * _Nonnull asset;
@property (readonly) AVAssetReaderStatus status;
@property (readonly, nullable) NSError *error;
@property (nonatomic) CMTimeRange timeRange;
@property (readonly, nonatomic) NSArray<AVAssetReaderOutput *> * _Nonnull outputs;
- (BOOL)canAddOutput:(nonnull AVAssetReaderOutput *)output;
- (void)addOutput:(nonnull AVAssetReaderOutput *)output API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)startReading API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)cancelReading;
@end

#ifdef __cplusplus
}
#endif
