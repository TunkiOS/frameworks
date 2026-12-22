#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHImageContentMode : NSInteger;
typedef enum PHImageContentMode PHImageContentMode API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHImageContentMode : NSInteger {
    PHImageContentModeAspectFit API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHImageContentModeAspectFill API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHImageContentModeDefault API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = PHImageContentModeAspectFit
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHCollectionListType : NSInteger;
typedef enum PHCollectionListType PHCollectionListType API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHCollectionListType : NSInteger {
    PHCollectionListTypeMomentList API_DEPRECATED("No longer supported.", ios(8, 13), tvos(10, 13)) API_UNAVAILABLE(macos) = 1,
    PHCollectionListTypeFolder API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHCollectionListTypeSmartFolder API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHCollectionListSubtype : NSInteger;
typedef enum PHCollectionListSubtype PHCollectionListSubtype API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHCollectionListSubtype : NSInteger {
    PHCollectionListSubtypeMomentListCluster API_DEPRECATED("No longer supported.", ios(8, 13), tvos(10, 13)) API_UNAVAILABLE(macos) = 1,
    PHCollectionListSubtypeMomentListYear API_DEPRECATED("No longer supported.", ios(8, 13), tvos(10, 13)) API_UNAVAILABLE(macos) = 2,
    PHCollectionListSubtypeRegularFolder API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 100,
    PHCollectionListSubtypeRootFolder API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) = 101,
    PHCollectionListSubtypeSmartFolderEvents API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 200,
    PHCollectionListSubtypeSmartFolderFaces API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 201,
    PHCollectionListSubtypeAny API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 9223372036854775807L
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHCollectionEditOperation : NSInteger;
typedef enum PHCollectionEditOperation PHCollectionEditOperation API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHCollectionEditOperation : NSInteger {
    PHCollectionEditOperationDeleteContent API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHCollectionEditOperationRemoveContent API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHCollectionEditOperationAddContent API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3,
    PHCollectionEditOperationCreateContent API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 4,
    PHCollectionEditOperationRearrangeContent API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 5,
    PHCollectionEditOperationDelete API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 6,
    PHCollectionEditOperationRename API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 7
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetCollectionType : NSInteger;
typedef enum PHAssetCollectionType PHAssetCollectionType API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetCollectionType : NSInteger {
    PHAssetCollectionTypeAlbum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHAssetCollectionTypeSmartAlbum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHAssetCollectionTypeMoment API_DEPRECATED("No longer supported.", ios(8, 13), tvos(10, 13)) API_UNAVAILABLE(macos) = 3
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetCollectionSubtype : NSInteger;
typedef enum PHAssetCollectionSubtype PHAssetCollectionSubtype API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetCollectionSubtype : NSInteger {
    PHAssetCollectionSubtypeAlbumRegular API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHAssetCollectionSubtypeAlbumSyncedEvent API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3,
    PHAssetCollectionSubtypeAlbumSyncedFaces API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 4,
    PHAssetCollectionSubtypeAlbumSyncedAlbum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 5,
    PHAssetCollectionSubtypeAlbumImported API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 6,
    PHAssetCollectionSubtypeAlbumMyPhotoStream API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 100,
    PHAssetCollectionSubtypeAlbumCloudShared API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 101,
    PHAssetCollectionSubtypeSmartAlbumGeneric API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 200,
    PHAssetCollectionSubtypeSmartAlbumPanoramas API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 201,
    PHAssetCollectionSubtypeSmartAlbumVideos API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 202,
    PHAssetCollectionSubtypeSmartAlbumFavorites API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 203,
    PHAssetCollectionSubtypeSmartAlbumTimelapses API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 204,
    PHAssetCollectionSubtypeSmartAlbumAllHidden API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 205,
    PHAssetCollectionSubtypeSmartAlbumRecentlyAdded API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 206,
    PHAssetCollectionSubtypeSmartAlbumBursts API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 207,
    PHAssetCollectionSubtypeSmartAlbumSlomoVideos API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 208,
    PHAssetCollectionSubtypeSmartAlbumUserLibrary API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 209,
    PHAssetCollectionSubtypeSmartAlbumSelfPortraits API_AVAILABLE(ios(9), macos(10.11), tvos(10)) = 210,
    PHAssetCollectionSubtypeSmartAlbumScreenshots API_AVAILABLE(ios(9), macos(10.11), tvos(10)) = 211,
    PHAssetCollectionSubtypeSmartAlbumDepthEffect API_AVAILABLE(macos(10.13), ios(10.2), tvos(10.1)) = 212,
    PHAssetCollectionSubtypeSmartAlbumLivePhotos API_AVAILABLE(macos(10.13), ios(10.3), tvos(10.2)) = 213,
    PHAssetCollectionSubtypeSmartAlbumAnimated API_AVAILABLE(macos(10.15), ios(11), tvos(11)) = 214,
    PHAssetCollectionSubtypeSmartAlbumLongExposures API_AVAILABLE(macos(10.15), ios(11), tvos(11)) = 215,
    PHAssetCollectionSubtypeSmartAlbumUnableToUpload API_AVAILABLE(macos(10.15), ios(13), tvos(13)) = 216,
    PHAssetCollectionSubtypeSmartAlbumRAW API_AVAILABLE(macos(12), ios(15), tvos(15)) = 217,
    PHAssetCollectionSubtypeSmartAlbumCinematic API_AVAILABLE(macos(12), ios(15), tvos(15)) = 218,
    PHAssetCollectionSubtypeSmartAlbumSpatial API_AVAILABLE(macos(15), ios(18), tvos(18)) = 219,
    PHAssetCollectionSubtypeSmartAlbumScreenRecordings API_AVAILABLE(macos(11), ios(14), tvos(14)) = 220,
    PHAssetCollectionSubtypeAny API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 9223372036854775807L
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetEditOperation : NSInteger;
typedef enum PHAssetEditOperation PHAssetEditOperation API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetEditOperation : NSInteger {
    PHAssetEditOperationDelete API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHAssetEditOperationContent API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHAssetEditOperationProperties API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3,
    PHAssetEditOperationSetLivePhotoVideoPlaybackEnabled API_AVAILABLE(macos(27.3), ios(27.3), tvos(27.3), visionos(27.3)) = 4
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetPlaybackStyle : NSInteger;
typedef enum PHAssetPlaybackStyle PHAssetPlaybackStyle API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.13), ios(11), tvos(11)) __attribute__((swift_name("PHAsset.PlaybackStyle"))) PHAssetPlaybackStyle : NSInteger {
    PHAssetPlaybackStyleUnsupported API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHAssetPlaybackStyleImage API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHAssetPlaybackStyleImageAnimated API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHAssetPlaybackStyleLivePhoto API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3,
    PHAssetPlaybackStyleVideo API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 4,
    PHAssetPlaybackStyleVideoLooping API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 5
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetPlaybackVariation : NSInteger;
typedef enum PHAssetPlaybackVariation PHAssetPlaybackVariation API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.15), ios(11), tvos(11)) __attribute__((swift_name("PHAsset.PlaybackVariation"))) PHAssetPlaybackVariation : NSInteger {
    PHAssetPlaybackVariationNone API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHAssetPlaybackVariationAutoloop API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHAssetPlaybackVariationMirror API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHAssetPlaybackVariationLongExposure API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetMediaType : NSInteger;
typedef enum PHAssetMediaType PHAssetMediaType API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetMediaType : NSInteger {
    PHAssetMediaTypeUnknown API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHAssetMediaTypeImage API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHAssetMediaTypeVideo API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHAssetMediaTypeAudio API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetMediaSubtype : NSUInteger;
typedef enum PHAssetMediaSubtype PHAssetMediaSubtype API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetMediaSubtype : NSUInteger {
    PHAssetMediaSubtypeNone API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHAssetMediaSubtypePhotoPanorama API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = (1UL << 0),
    PHAssetMediaSubtypePhotoHDR API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = (1UL << 1),
    PHAssetMediaSubtypePhotoScreenshot API_AVAILABLE(ios(9), macos(10.11), tvos(10)) = (1UL << 2),
    PHAssetMediaSubtypePhotoLive API_AVAILABLE(ios(9.1), macos(10.11), tvos(10)) = (1UL << 3),
    PHAssetMediaSubtypePhotoDepthEffect API_AVAILABLE(macos(10.12.2), ios(10.2), tvos(10.1)) = (1UL << 4),
    PHAssetMediaSubtypePhotoAnimation API_AVAILABLE(macos(10.15), ios(11), tvos(11), visionos(1)) = (1UL << 6),
    PHAssetMediaSubtypeSpatialMedia API_AVAILABLE(macos(13), ios(16), tvos(16)) = (1UL << 10),
    PHAssetMediaSubtypeVideoStreamed API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = (1UL << 16),
    PHAssetMediaSubtypeVideoHighFrameRate API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = (1UL << 17),
    PHAssetMediaSubtypeVideoTimelapse API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = (1UL << 18),
    PHAssetMediaSubtypeVideoScreenRecording API_AVAILABLE(macos(10.15), ios(13), tvos(13)) = (1UL << 19),
    PHAssetMediaSubtypeVideoCinematic API_AVAILABLE(macos(12), ios(15), tvos(15)) = (1UL << 21)
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetBurstSelectionType : NSUInteger;
typedef enum PHAssetBurstSelectionType PHAssetBurstSelectionType API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetBurstSelectionType : NSUInteger {
    PHAssetBurstSelectionTypeNone API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHAssetBurstSelectionTypeAutoPick API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = (1UL << 0),
    PHAssetBurstSelectionTypeUserPick API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = (1UL << 1)
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHOriginalResourceChoice : NSInteger;
typedef enum PHOriginalResourceChoice PHOriginalResourceChoice API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum __attribute__((swift_name("PHAsset.OriginalResourceChoice"))) API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) PHOriginalResourceChoice : NSInteger {
    PHOriginalResourceChoiceCompressed API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHOriginalResourceChoiceRaw API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetSourceType : NSUInteger;
typedef enum PHAssetSourceType PHAssetSourceType API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), tvos(10), ios(9)) PHAssetSourceType : NSUInteger {
    PHAssetSourceTypeNone API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHAssetSourceTypeUserLibrary API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = (1UL << 0),
    PHAssetSourceTypeCloudShared API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = (1UL << 1),
    PHAssetSourceTypeiTunesSynced API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = (1UL << 2)
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetAdjustmentsState : NSInteger;
typedef enum PHAssetAdjustmentsState PHAssetAdjustmentsState API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum __attribute__((swift_name("PHAsset.AdjustmentsState"))) API_AVAILABLE(macos(15), ios(18), tvos(18), visionos(2)) PHAssetAdjustmentsState : NSInteger {
    PHAssetAdjustmentsStateNone API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHAssetAdjustmentsStateUserAdjusted API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHAssetAdjustmentsStateCameraAutoAdjusted API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetResourceType : NSInteger;
typedef enum PHAssetResourceType PHAssetResourceType API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.11), tvos(10), ios(9)) PHAssetResourceType : NSInteger {
    PHAssetResourceTypePhoto API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHAssetResourceTypeVideo API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHAssetResourceTypeAudio API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3,
    PHAssetResourceTypeAlternatePhoto API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 4,
    PHAssetResourceTypeFullSizePhoto API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 5,
    PHAssetResourceTypeFullSizeVideo API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 6,
    PHAssetResourceTypeAdjustmentData API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 7,
    PHAssetResourceTypeAdjustmentBasePhoto API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 8,
    PHAssetResourceTypePairedVideo API_AVAILABLE(ios(9.1), macos(10.11), tvos(10)) = 9,
    PHAssetResourceTypeFullSizePairedVideo API_AVAILABLE(macos(10.15), ios(10), tvos(10)) = 10,
    PHAssetResourceTypeAdjustmentBasePairedVideo API_AVAILABLE(macos(10.15), ios(10), tvos(10)) = 11,
    PHAssetResourceTypeAdjustmentBaseVideo API_AVAILABLE(macos(10.15), ios(13), tvos(10)) = 12,
    PHAssetResourceTypePhotoProxy API_AVAILABLE(macos(14), ios(17), tvos(10)) = 19
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetResourceUploadJobState : NSInteger;
typedef enum PHAssetResourceUploadJobState PHAssetResourceUploadJobState API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum __attribute__((swift_name("PHAssetResourceUploadJob.State"))) API_AVAILABLE(ios(26.1), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, visionos, watchos) PHAssetResourceUploadJobState : NSInteger {
    PHAssetResourceUploadJobStateRegistered API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHAssetResourceUploadJobStatePending API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHAssetResourceUploadJobStateFailed API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3,
    PHAssetResourceUploadJobStateSucceeded API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 4,
    PHAssetResourceUploadJobStateCancelled API_AVAILABLE(ios(26.4), macos(10.11), tvos(10)) = 5
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetResourceUploadJobType : int16_t;
typedef enum PHAssetResourceUploadJobType PHAssetResourceUploadJobType API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum __attribute__((swift_name("PHAssetResourceUploadJob.Type"))) API_AVAILABLE(ios(26.4), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, visionos, watchos) PHAssetResourceUploadJobType : int16_t {
    PHAssetResourceUploadJobTypeUpload API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHAssetResourceUploadJobTypeDownloadOnly API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetResourceUploadJobAction : NSInteger;
typedef enum PHAssetResourceUploadJobAction PHAssetResourceUploadJobAction API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum __attribute__((swift_name("PHAssetResourceUploadJob.Action"))) API_AVAILABLE(ios(26.1), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, visionos, watchos) PHAssetResourceUploadJobAction : NSInteger {
    PHAssetResourceUploadJobActionAcknowledge API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHAssetResourceUploadJobActionRetry API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHAssetResourceUploadJobActionProcess API_AVAILABLE(ios(26.5), macos(10.11), tvos(10)) = 3
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHAssetRating : NSInteger;
typedef enum PHAssetRating PHAssetRating API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum __attribute__((swift_name("PHAsset.Rating"))) API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) PHAssetRating : NSInteger {
    PHAssetRatingUnset API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 0,
    PHAssetRatingOne API_AVAILABLE(macos(10.11), ios(8), tvos(10)),
    PHAssetRatingTwo API_AVAILABLE(macos(10.11), ios(8), tvos(10)),
    PHAssetRatingThree API_AVAILABLE(macos(10.11), ios(8), tvos(10)),
    PHAssetRatingFour API_AVAILABLE(macos(10.11), ios(8), tvos(10)),
    PHAssetRatingFive API_AVAILABLE(macos(10.11), ios(8), tvos(10))
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.11), ios(8), tvos(10)) PHObjectType : NSInteger;
typedef enum PHObjectType PHObjectType API_AVAILABLE(macos(10.11), ios(8), tvos(10));

enum API_AVAILABLE(macos(13), ios(16), tvos(16)) PHObjectType : NSInteger {
    PHObjectTypeAsset API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 1,
    PHObjectTypeAssetCollection API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 2,
    PHObjectTypeCollectionList API_AVAILABLE(macos(10.11), ios(8), tvos(10)) = 3
};

#ifdef __cplusplus
}
#endif
