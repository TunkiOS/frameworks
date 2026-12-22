#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <Cinematic/CNRenderingSession.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) API_AVAILABLE(macos(27.0), ios(27.0)) API_UNAVAILABLE(watchos, tvos)
@interface CNAssetPreprocessConfiguration : NSObject
- (nonnull instancetype)initWithDestinationAssetURL:(nonnull NSURL *)destinationAssetURL;
@property BOOL referenceSourceAssetTracks;
@property (readonly) NSURL * _Nonnull destinationAssetURL;
@end

enum __attribute__((enum_extensibility(open))) CNCinematicResourceVersion : NSInteger;
typedef enum CNCinematicResourceVersion CNCinematicResourceVersion;

enum API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0)) API_UNAVAILABLE(watchos) CNCinematicResourceVersion : NSInteger {
    CNCinematicResourceVersion1 = 1
};
enum __attribute__((enum_extensibility(open))) CNCinematicCapability : NSInteger;
typedef enum CNCinematicCapability CNCinematicCapability;

enum API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0)) API_UNAVAILABLE(watchos) CNCinematicCapability : NSInteger {
    CNCinematicCapabilityNone = 0,
    CNCinematicCapabilityRenderable = 1,
    CNCinematicCapabilityNeedsPreprocessing = 2
};
enum __attribute__((enum_extensibility(open))) CNResourceStatus : NSInteger;
typedef enum CNResourceStatus CNResourceStatus;

enum API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0)) API_UNAVAILABLE(watchos) CNResourceStatus : NSInteger {
    CNResourceStatusReady,
    CNResourceStatusNeedsDownloading,
    CNResourceStatusUnsupportedDevice,
    CNResourceStatusUnsupportedAsset
};

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNAssetInfo : NSObject
+ (void)checkCinematicCapabilityForAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(CNCinematicCapability))completionHandler API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0)) API_UNAVAILABLE(watchos);
+ (void)checkIfCinematic:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(BOOL))completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 27.0), ios(17.0, 27.0), tvos(17.0, 27.0));
+ (void)loadFromAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(CNAssetInfo * _Nullable __strong, NSError * _Nullable))completionHandler;
@property (readonly, strong) AVAsset * _Nonnull asset;
@property (readonly, strong) NSArray<AVAssetTrack *> * _Nonnull allCinematicTracks;
@property (readonly, strong) AVAssetTrack * _Nonnull cinematicVideoTrack;
@property (readonly, strong) AVAssetTrack * _Nonnull cinematicDisparityTrack;
@property (readonly, strong) AVAssetTrack * _Nonnull cinematicMetadataTrack;
@property (readonly) CMTimeRange timeRange;
@property (readonly) CGSize naturalSize;
@property (readonly) CGSize preferredSize;
@property (readonly) CGAffineTransform preferredTransform;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNAssetInfo(AbstractTracks)
@property (readonly, strong) AVAssetTrack * _Nonnull frameTimingTrack;
@property (readonly, strong) NSArray<AVAssetTrack *> * _Nonnull videoCompositionTracks;
@property (readonly, strong) NSArray<NSNumber *> * _Nonnull videoCompositionTrackIDs;
@property (readonly, strong) NSArray<NSNumber *> * _Nonnull sampleDataTrackIDs;
@end

API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos)
@interface CNAssetInfo(CNAssetWithoutDisparity)
+ (CNResourceStatus)resourceStatusForVersions:(nonnull NSSet<NSNumber *> *)resourceVersions API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0)) API_UNAVAILABLE(watchos);
+ (nonnull NSProgress *)downloadResourcesForVersions:(nonnull NSSet<NSNumber *> *)resourceVersions timeout:(NSTimeInterval)downloadTimeout completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(27.0), ios(27.0)) API_UNAVAILABLE(watchos, tvos);
- (nonnull NSProgress *)downloadResourcesWithTimeout:(NSTimeInterval)downloadTimeout completionHandler:(nonnull void (^)(CNAssetInfo * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(27.0), ios(27.0)) API_UNAVAILABLE(watchos, tvos);
- (nonnull NSProgress *)preprocessAssetWithConfiguration:(nonnull CNAssetPreprocessConfiguration *)configuration completionHandler:(nonnull void (^)(CNAssetInfo * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(27.0), ios(27.0)) API_UNAVAILABLE(watchos, tvos);
@property (readonly, class) NSTimeInterval defaultResourceDownloadTimeout API_AVAILABLE(ios(27.0), macos(27.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, getter=isPreprocessed) BOOL preprocessed API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos);
@property (readonly) CNCinematicCapability cinematicCapability API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos);
@property (readonly) CNResourceStatus resourceStatus API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos);
@end

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNCompositionInfo : CNAssetInfo
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofCinematicAssetInfo:(nonnull CNAssetInfo *)assetInfo atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError;
@end

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface AVMutableComposition(CNComposition)
- (nonnull CNCompositionInfo *)addTracksForCinematicAssetInfo:(nonnull CNAssetInfo *)assetInfo preferredStartingTrackID:(CMPersistentTrackID)preferredStartingTrackID __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
