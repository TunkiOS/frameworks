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

/// How far a reader is.
enum AVAssetReaderStatus : NSInteger {
    /// It wasn't started.
    AVAssetReaderStatusUnknown = 0,
    /// It is reading.
    AVAssetReaderStatusReading = 1,
    /// There is nothing more.
    AVAssetReaderStatusCompleted = 2,
    /// It went wrong.
    AVAssetReaderStatusFailed = 3,
    /// It was stopped.
    AVAssetReaderStatusCancelled = 4
};

/// Reads the samples of an asset one after another.
API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetReader : NSObject {
@private
    AVAssetReaderInternal *_priv;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for an asset, or nil with the reason.
+ (nullable instancetype)assetReaderWithAsset:(nonnull AVAsset *)asset error:(NSError * _Nullable * _Nullable)outError;
/// Makes one for an asset, or nil with the reason.
- (nullable instancetype)initWithAsset:(nonnull AVAsset *)asset error:(NSError * _Nullable * _Nullable)outError __attribute__((objc_designated_initializer));
/// The asset it belongs to.
@property (readonly, retain, nonatomic) AVAsset * _Nonnull asset;
/// How far it is.
@property (readonly) AVAssetReaderStatus status;
/// Why it failed. Nil unless the status says that it did.
@property (readonly, nullable) NSError *error;
/// The part that is read. Can only be set before the start.
@property (nonatomic) CMTimeRange timeRange;
/// Where the samples come out.
@property (readonly, nonatomic) NSArray<AVAssetReaderOutput *> * _Nonnull outputs;
/// Whether an output fits.
- (BOOL)canAddOutput:(nonnull AVAssetReaderOutput *)output;
/// Adds an output. Only before the start.
- (void)addOutput:(nonnull AVAssetReaderOutput *)output API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Begins to read. NO if it can't, and the error says why.
- (BOOL)startReading API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Stops reading.
- (void)cancelReading;
@end

#ifdef __cplusplus
}
#endif
