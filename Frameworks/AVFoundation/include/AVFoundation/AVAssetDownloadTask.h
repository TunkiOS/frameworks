#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVMediaSelection.h>
#import <AVFoundation/AVAssetVariant.h>
#import <AVFoundation/AVMetrics.h>
#import <CoreMedia/CMTimeRange.h>
#import <AVFoundation/AVPlayerMediaSelectionCriteria.h>

@class AVAssetVariantQualifier;
@class AVAssetDownloadContentConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

/// What a download should have: minimum required media bitrate.
extern NSString *const _Nonnull AVAssetDownloadTaskMinimumRequiredMediaBitrateKey API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(9.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
/// What a download should have: minimum required presentation size.
extern NSString *const _Nonnull AVAssetDownloadTaskMinimumRequiredPresentationSizeKey API_DEPRECATED("No longer supported.", macos(11.0, 27.0), ios(14.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
/// What a download should have: media selection.
extern NSString *const _Nonnull AVAssetDownloadTaskMediaSelectionKey API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(9.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
/// What a download should have: media selection prefers multichannel.
extern NSString *const _Nonnull AVAssetDownloadTaskMediaSelectionPrefersMultichannelKey API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(13.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
/// What a download should have: prefers lossless audio.
extern NSString *const _Nonnull AVAssetDownloadTaskPrefersLosslessAudioKey API_DEPRECATED("No longer supported.", macos(11.3, 27.0), ios(14.5, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
/// What a download should have: prefers HDR.
extern NSString *const _Nonnull AVAssetDownloadTaskPrefersHDRKey API_DEPRECATED("No longer supported.", macos(11.0, 27.0), ios(14.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);

API_AVAILABLE(macos(10.15), ios(9.0), watchos(10.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVAssetDownloadTask : NSURLSessionTask
@property (readonly, nonatomic) AVURLAsset * _Nonnull URLAsset;
@property (readonly, nonatomic, nonnull) NSURL *destinationURL API_DEPRECATED("No longer supported.", ios(9.0, 10.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *options API_DEPRECATED("No longer supported.", ios(9.0, 27.0), macos(10.15, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) NSArray<NSValue *> * _Nonnull loadedTimeRanges API_DEPRECATED("No longer supported.", ios(9.0, 27.0), macos(10.15, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonnull) NSURLRequest *originalRequest __attribute__((unavailable)) API_AVAILABLE(ios(9.0), macos(10.15), watchos(10.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonnull) NSURLRequest *currentRequest __attribute__((unavailable)) API_AVAILABLE(ios(9.0), macos(10.15), watchos(10.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@property (readonly, copy, nonnull) NSURLResponse *response __attribute__((unavailable)) API_AVAILABLE(ios(9.0), macos(10.15), watchos(10.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(10.0), visionos(1.0))
@interface AVAssetDownloadConfiguration : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)downloadConfigurationWithAsset:(nonnull AVURLAsset *)asset title:(nonnull NSString *)title;
@property (copy, nonatomic, nullable) NSData *artworkData;
@property (readonly, nonatomic) AVAssetDownloadContentConfiguration * _Nonnull primaryContentConfiguration;
@property (copy, nonatomic) NSArray<AVAssetDownloadContentConfiguration *> * _Nonnull auxiliaryContentConfigurations;
@property (nonatomic) BOOL optimizesAuxiliaryContentConfigurations;
@property (nonatomic) BOOL downloadsInterstitialAssets API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0), visionos(2.0)) API_UNAVAILABLE(tvos);
- (void)setInterstitialMediaSelectionCriteria:(nonnull NSArray<AVPlayerMediaSelectionCriteria *> *)criteria forMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_AVAILABLE(macos(15.4), ios(18.4), tvos(18.4), watchos(11.4), visionos(2.4));
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(10.0), visionos(1.0))
@interface AVAssetDownloadContentConfiguration : NSObject <NSCopying>
@property (copy, nonatomic) NSArray<AVAssetVariantQualifier *> * _Nonnull variantQualifiers;
@property (copy, nonatomic) NSArray<AVMediaSelection *> * _Nonnull mediaSelections;
@end

API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(11.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos)
@interface AVAggregateAssetDownloadTask : NSURLSessionTask
@property (readonly, nonatomic) AVURLAsset * _Nonnull URLAsset;
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonnull) NSURLRequest *originalRequest __attribute__((unavailable)) API_DEPRECATED("No longer supported.", ios(11.0, 27.0), macos(10.15, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, copy, nonnull) NSURLRequest *currentRequest __attribute__((unavailable)) API_DEPRECATED("No longer supported.", ios(11.0, 27.0), macos(10.15, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, copy, nonnull) NSURLResponse *response __attribute__((unavailable)) API_DEPRECATED("No longer supported.", ios(11.0, 27.0), macos(10.15, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(9.0), macos(10.15), watchos(10.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@protocol AVAssetDownloadDelegate <NSURLSessionTaskDelegate>
@optional
- (void)URLSession:(nonnull NSURLSession *)session assetDownloadTask:(nonnull AVAssetDownloadTask *)assetDownloadTask didFinishDownloadingToURL:(nonnull NSURL *)location API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(10.0, 27.0), visionos(1.0, 27.0), watchos(10.0, 27.0)) API_UNAVAILABLE(tvos);
- (void)URLSession:(nonnull NSURLSession *)session assetDownloadTask:(nonnull AVAssetDownloadTask *)assetDownloadTask didLoadTimeRange:(CMTimeRange)timeRange totalTimeRangesLoaded:(nonnull NSArray<NSValue *> *)loadedTimeRanges timeRangeExpectedToLoad:(CMTimeRange)timeRangeExpectedToLoad API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(9.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
- (void)URLSession:(nonnull NSURLSession *)session assetDownloadTask:(nonnull AVAssetDownloadTask *)assetDownloadTask didResolveMediaSelection:(nonnull AVMediaSelection *)resolvedMediaSelection API_AVAILABLE(macos(10.15), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
- (void)URLSession:(nonnull NSURLSession *)session assetDownloadTask:(nonnull AVAssetDownloadTask *)assetDownloadTask willDownloadToURL:(nonnull NSURL *)location API_AVAILABLE(macos(14.0), ios(18.0), watchos(10.0), visionos(1.0)) API_UNAVAILABLE(tvos);
- (void)URLSession:(nonnull NSURLSession *)session aggregateAssetDownloadTask:(nonnull AVAggregateAssetDownloadTask *)aggregateAssetDownloadTask willDownloadToURL:(nonnull NSURL *)location API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(11.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
- (void)URLSession:(nonnull NSURLSession *)session aggregateAssetDownloadTask:(nonnull AVAggregateAssetDownloadTask *)aggregateAssetDownloadTask didCompleteForMediaSelection:(nonnull AVMediaSelection *)mediaSelection API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(11.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
- (void)URLSession:(nonnull NSURLSession *)session aggregateAssetDownloadTask:(nonnull AVAggregateAssetDownloadTask *)aggregateAssetDownloadTask didLoadTimeRange:(CMTimeRange)timeRange totalTimeRangesLoaded:(nonnull NSArray<NSValue *> *)loadedTimeRanges timeRangeExpectedToLoad:(CMTimeRange)timeRangeExpectedToLoad forMediaSelection:(nonnull AVMediaSelection *)mediaSelection API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(11.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
- (void)URLSession:(nonnull NSURLSession *)session assetDownloadTask:(nonnull AVAssetDownloadTask *)assetDownloadTask willDownloadVariants:(nonnull NSArray<AVAssetVariant *> *)variants API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(10.0), visionos(1.0));
- (void)URLSession:(nonnull NSURLSession *)session assetDownloadTask:(nonnull AVAssetDownloadTask *)assetDownloadTask didReceiveMetricEvent:(nonnull AVMetricEvent *)metricEvent API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

/// Downloads media to play later, without a network. Nothing does that here: the session can be made, and gives no tasks.
API_AVAILABLE(macos(10.15), ios(9.0), watchos(10.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVAssetDownloadURLSession : NSURLSession
/// A session with a delegate that hears of its downloads on a queue.
+ (nonnull AVAssetDownloadURLSession *)sessionWithConfiguration:(nonnull NSURLSessionConfiguration *)configuration assetDownloadDelegate:(nullable id<AVAssetDownloadDelegate>)delegate delegateQueue:(nullable NSOperationQueue *)delegateQueue;
/// A download to a place on this device. There is none here.
- (nullable AVAssetDownloadTask *)assetDownloadTaskWithURLAsset:(nonnull AVURLAsset *)URLAsset destinationURL:(nonnull NSURL *)destinationURL options:(nullable NSDictionary<NSString *,id> *)options API_DEPRECATED("No longer supported.", ios(9.0, 10.0)) API_UNAVAILABLE(tvos, watchos, visionos, macos);
/// A download with a title and a picture for the system to show. There is none here.
- (nullable AVAssetDownloadTask *)assetDownloadTaskWithURLAsset:(nonnull AVURLAsset *)URLAsset assetTitle:(nonnull NSString *)title assetArtworkData:(nullable NSData *)artworkData options:(nullable NSDictionary<NSString *,id> *)options API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(10.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
/// A download of some of the languages. There is none here.
- (nullable AVAggregateAssetDownloadTask *)aggregateAssetDownloadTaskWithURLAsset:(nonnull AVURLAsset *)URLAsset mediaSelections:(nonnull NSArray<AVMediaSelection *> *)mediaSelections assetTitle:(nonnull NSString *)title assetArtworkData:(nullable NSData *)artworkData options:(nullable NSDictionary<NSString *,id> *)options API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(11.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos, watchos);
/// A download as a configuration says. There is none here, though the declaration says otherwise.
- (nonnull AVAssetDownloadTask *)assetDownloadTaskWithConfiguration:(nonnull AVAssetDownloadConfiguration *)downloadConfiguration API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull NSURLSession *)sharedSession __attribute__((unavailable));
+ (nonnull NSURLSession *)sessionWithConfiguration:(nonnull NSURLSessionConfiguration *)configuration __attribute__((unavailable));
+ (nonnull NSURLSession *)sessionWithConfiguration:(nonnull NSURLSessionConfiguration *)configuration delegate:(nullable id<NSURLSessionDelegate>)delegate delegateQueue:(nullable NSOperationQueue *)queue __attribute__((unavailable));
- (nonnull NSURLSessionDataTask *)dataTaskWithRequest:(nonnull NSURLRequest *)request __attribute__((unavailable));
- (nonnull NSURLSessionDataTask *)dataTaskWithURL:(nonnull NSURL *)url __attribute__((unavailable));
- (nonnull NSURLSessionUploadTask *)uploadTaskWithRequest:(nonnull NSURLRequest *)request fromFile:(nonnull NSURL *)fileURL __attribute__((unavailable));
- (nonnull NSURLSessionUploadTask *)uploadTaskWithRequest:(nonnull NSURLRequest *)request fromData:(nonnull NSData *)bodyData __attribute__((unavailable));
- (nonnull NSURLSessionUploadTask *)uploadTaskWithStreamedRequest:(nonnull NSURLRequest *)request __attribute__((unavailable));
- (nonnull NSURLSessionDownloadTask *)downloadTaskWithRequest:(nonnull NSURLRequest *)request __attribute__((unavailable));
- (nonnull NSURLSessionDownloadTask *)downloadTaskWithURL:(nonnull NSURL *)url __attribute__((unavailable));
- (nonnull NSURLSessionDownloadTask *)downloadTaskWithResumeData:(nonnull NSData *)resumeData __attribute__((unavailable));
- (nonnull NSURLSessionDataTask *)dataTaskWithRequest:(nonnull NSURLRequest *)request completionHandler:(nonnull void (^)(NSData * _Nonnull __strong, NSURLResponse * _Nonnull __strong, NSError * _Nonnull))completionHandler __attribute__((unavailable));
- (nonnull NSURLSessionDataTask *)dataTaskWithURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSData * _Nonnull __strong, NSURLResponse * _Nonnull __strong, NSError * _Nonnull))completionHandler __attribute__((unavailable));
- (nonnull NSURLSessionUploadTask *)uploadTaskWithRequest:(nonnull NSURLRequest *)request fromFile:(nonnull NSURL *)fileURL completionHandler:(nonnull void (^)(NSData * _Nonnull __strong, NSURLResponse * _Nonnull __strong, NSError * _Nonnull))completionHandler __attribute__((unavailable));
- (nonnull NSURLSessionUploadTask *)uploadTaskWithRequest:(nonnull NSURLRequest *)request fromData:(nullable NSData *)bodyData completionHandler:(nonnull void (^)(NSData * _Nonnull __strong, NSURLResponse * _Nonnull __strong, NSError * _Nonnull))completionHandler __attribute__((unavailable));
- (nonnull NSURLSessionDownloadTask *)downloadTaskWithRequest:(nonnull NSURLRequest *)request completionHandler:(nonnull void (^)(NSURL * _Nonnull __strong, NSURLResponse * _Nonnull __strong, NSError * _Nonnull))completionHandler __attribute__((unavailable));
- (nonnull NSURLSessionDownloadTask *)downloadTaskWithURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSURL * _Nonnull __strong, NSURLResponse * _Nonnull __strong, NSError * _Nonnull))completionHandler __attribute__((unavailable));
- (nonnull NSURLSessionDownloadTask *)downloadTaskWithResumeData:(nonnull NSData *)resumeData completionHandler:(nonnull void (^)(NSURL * _Nonnull __strong, NSURLResponse * _Nonnull __strong, NSError * _Nonnull))completionHandler __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
