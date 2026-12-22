#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PhotosTypes.h>

@class PHAdjustmentData;
@class AVAsset;
@class CLLocation;
@class PHLivePhoto;
@class UTType;
@class NSImage;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8), tvos(10))
@interface PHContentEditingInput : NSObject
@property (readonly, assign) PHAssetMediaType mediaType;
@property (readonly, assign) PHAssetMediaSubtype mediaSubtypes;
@property (readonly, copy, nullable) NSDate *creationDate;
@property (readonly, copy, nullable) CLLocation *location;
@property (readonly, copy, nullable) UTType *contentType API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0));
@property (readonly, copy, nullable) NSString *uniformTypeIdentifier API_DEPRECATED("No longer supported.", ios(8.0, 100000.0), macos(10.11, 100000.0), tvos(10.0, 100000.0), visionos(1.0, 100000.0));
@property (readonly, assign, nonatomic) PHAssetPlaybackStyle playbackStyle API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@property (readonly, strong, nullable) PHAdjustmentData *adjustmentData;
@property (readonly, strong, nullable) NSImage *displaySizeImage;
@property (readonly, copy, nullable) NSURL *fullSizeImageURL;
@property (readonly, assign) int fullSizeImageOrientation;
@property (readonly, strong, nullable) AVAsset *avAsset API_AVAILABLE(tvos(10.0)) API_DEPRECATED("No longer supported.", ios(8.0, 9.0)) API_UNAVAILABLE(macos);
@property (readonly, strong, nullable) AVAsset *audiovisualAsset API_AVAILABLE(ios(9.0), macos(10.11), tvos(10.0));
@property (readonly, strong, nullable) PHLivePhoto *livePhoto API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@end

#ifdef __cplusplus
}
#endif
