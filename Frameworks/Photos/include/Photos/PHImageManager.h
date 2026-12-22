#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AVFoundation/AVFoundation.h>
#import <Photos/PhotosTypes.h>
#import <ImageIO/CGImageProperties.h>

@class NSImage;
@class PHAsset;
@class PHLivePhoto;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) UIImageOrientation : NSInteger;
typedef enum UIImageOrientation UIImageOrientation;
enum UIImageOrientation : NSInteger;
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.13), ios(8), tvos(10)) PHImageRequestOptionsVersion : NSInteger;
typedef enum PHImageRequestOptionsVersion PHImageRequestOptionsVersion API_AVAILABLE(macos(10.13), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.13), ios(8), tvos(10)) PHImageRequestOptionsVersion : NSInteger {
    PHImageRequestOptionsVersionCurrent API_AVAILABLE(macos(10.13), ios(8), tvos(10)) = 0,
    PHImageRequestOptionsVersionUnadjusted API_AVAILABLE(macos(10.13), ios(8), tvos(10)),
    PHImageRequestOptionsVersionOriginal API_AVAILABLE(macos(10.13), ios(8), tvos(10))
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.13), ios(8), tvos(10)) PHImageRequestOptionsDeliveryMode : NSInteger;
typedef enum PHImageRequestOptionsDeliveryMode PHImageRequestOptionsDeliveryMode API_AVAILABLE(macos(10.13), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.13), ios(8), tvos(10)) PHImageRequestOptionsDeliveryMode : NSInteger {
    PHImageRequestOptionsDeliveryModeOpportunistic API_AVAILABLE(macos(10.13), ios(8), tvos(10)) = 0,
    PHImageRequestOptionsDeliveryModeHighQualityFormat API_AVAILABLE(macos(10.13), ios(8), tvos(10)) = 1,
    PHImageRequestOptionsDeliveryModeFastFormat API_AVAILABLE(macos(10.13), ios(8), tvos(10)) = 2
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.13), ios(8), tvos(10)) PHImageRequestOptionsResizeMode : NSInteger;
typedef enum PHImageRequestOptionsResizeMode PHImageRequestOptionsResizeMode API_AVAILABLE(macos(10.13), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.13), ios(8), tvos(10)) PHImageRequestOptionsResizeMode : NSInteger {
    PHImageRequestOptionsResizeModeNone API_AVAILABLE(macos(10.13), ios(8), tvos(10)) = 0,
    PHImageRequestOptionsResizeModeFast API_AVAILABLE(macos(10.13), ios(8), tvos(10)),
    PHImageRequestOptionsResizeModeExact API_AVAILABLE(macos(10.13), ios(8), tvos(10))
};
typedef void (^PHAssetImageProgressHandler)(double, NSError * _Nullable __strong, BOOL * _Nonnull, NSDictionary * _Nullable) API_AVAILABLE(macos(10.13), ios(8), tvos(10));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHImageRequestOptions : NSObject <NSCopying>
@property (assign, nonatomic) PHImageRequestOptionsVersion version;
@property (assign, nonatomic) PHImageRequestOptionsDeliveryMode deliveryMode;
@property (assign, nonatomic) PHImageRequestOptionsResizeMode resizeMode;
@property (assign, nonatomic) CGRect normalizedCropRect;
@property (getter=isNetworkAccessAllowed, assign, nonatomic) BOOL networkAccessAllowed;
@property (getter=isSynchronous, assign, nonatomic) BOOL synchronous;
@property (copy, nonatomic, nullable) PHAssetImageProgressHandler progressHandler;
@property (nonatomic) BOOL allowSecondaryDegradedImage API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (assign, nonatomic) BOOL preferHDR API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0));
@property (assign, nonatomic) CGFloat targetHDRHeadroom API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(9.1), tvos(10))
@interface PHLivePhotoRequestOptions : NSObject <NSCopying>
@property (assign, nonatomic) PHImageRequestOptionsVersion version;
@property (assign, nonatomic) PHImageRequestOptionsDeliveryMode deliveryMode;
@property (getter=isNetworkAccessAllowed, assign, nonatomic) BOOL networkAccessAllowed;
@property (copy, nonatomic, nullable) PHAssetImageProgressHandler progressHandler;
@property (nonatomic) BOOL preferHDR API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0));
@end

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(ios(8), tvos(10), macos(10.15)) PHVideoRequestOptionsVersion : NSInteger;
typedef enum PHVideoRequestOptionsVersion PHVideoRequestOptionsVersion API_AVAILABLE(ios(8), tvos(10), macos(10.15));

enum API_AVAILABLE(ios(8), tvos(10), macos(10.15)) PHVideoRequestOptionsVersion : NSInteger {
    PHVideoRequestOptionsVersionCurrent API_AVAILABLE(ios(8), tvos(10), macos(10.15)) = 0,
    PHVideoRequestOptionsVersionOriginal API_AVAILABLE(ios(8), tvos(10), macos(10.15))
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(ios(8), tvos(10), macos(10.15)) PHVideoRequestOptionsDeliveryMode : NSInteger;
typedef enum PHVideoRequestOptionsDeliveryMode PHVideoRequestOptionsDeliveryMode API_AVAILABLE(ios(8), tvos(10), macos(10.15));

enum API_AVAILABLE(ios(8), tvos(10), macos(10.15)) PHVideoRequestOptionsDeliveryMode : NSInteger {
    PHVideoRequestOptionsDeliveryModeAutomatic API_AVAILABLE(ios(8), tvos(10), macos(10.15)) = 0,
    PHVideoRequestOptionsDeliveryModeHighQualityFormat API_AVAILABLE(ios(8), tvos(10), macos(10.15)) = 1,
    PHVideoRequestOptionsDeliveryModeMediumQualityFormat API_AVAILABLE(ios(8), tvos(10), macos(10.15)) = 2,
    PHVideoRequestOptionsDeliveryModeFastFormat API_AVAILABLE(ios(8), tvos(10), macos(10.15)) = 3
};
typedef void (^PHAssetVideoProgressHandler)(double, NSError * _Nullable __strong, BOOL * _Nonnull, NSDictionary * _Nullable) API_AVAILABLE(ios(8), tvos(10), macos(10.15));

__attribute__((visibility("default"))) API_AVAILABLE(ios(8), tvos(10), macos(10.15))
@interface PHVideoRequestOptions : NSObject <NSCopying>
@property (getter=isNetworkAccessAllowed, assign, nonatomic) BOOL networkAccessAllowed;
@property (assign, nonatomic) PHVideoRequestOptionsVersion version;
@property (assign, nonatomic) PHVideoRequestOptionsDeliveryMode deliveryMode;
@property (copy, nonatomic, nullable) PHAssetVideoProgressHandler progressHandler;
@end

typedef int32_t PHImageRequestID API_AVAILABLE(ios(8), tvos(10), macos(10.13));
API_AVAILABLE(ios(8), tvos(10), macos(10.13)) static const PHImageRequestID PHInvalidImageRequestID = 0;
API_AVAILABLE(ios(8), tvos(10), macos(10.13)) extern const CGSize PHImageManagerMaximumSize;
API_AVAILABLE(ios(8), tvos(10), macos(10.13)) extern NSString *const _Nonnull PHImageResultIsInCloudKey;
API_AVAILABLE(ios(8), tvos(10), macos(10.13)) extern NSString *const _Nonnull PHImageResultIsDegradedKey;
API_AVAILABLE(ios(8), tvos(10), macos(10.13)) extern NSString *const _Nonnull PHImageResultRequestIDKey;
API_AVAILABLE(ios(8), tvos(10), macos(10.13)) extern NSString *const _Nonnull PHImageCancelledKey;
API_AVAILABLE(ios(8), tvos(10), macos(10.13)) extern NSString *const _Nonnull PHImageErrorKey;

__attribute__((visibility("default"))) API_AVAILABLE(ios(8), tvos(10), macos(10.13))
@interface PHImageManager : NSObject
+ (nonnull PHImageManager *)defaultManager API_AVAILABLE(ios(8), tvos(10), macos(10.13));
- (PHImageRequestID)requestImageForAsset:(nonnull PHAsset *)asset targetSize:(CGSize)targetSize contentMode:(PHImageContentMode)contentMode options:(nullable PHImageRequestOptions *)options resultHandler:(nonnull void (^)(NSImage * _Nullable __strong, NSDictionary * _Nullable))resultHandler API_AVAILABLE(ios(8), tvos(10), macos(10.13));
- (PHImageRequestID)requestImageDataForAsset:(nonnull PHAsset *)asset options:(nullable PHImageRequestOptions *)options resultHandler:(nonnull void (^)(NSData * _Nullable __strong, NSString * _Nullable __strong, UIImageOrientation, NSDictionary * _Nullable))resultHandler API_DEPRECATED("No longer supported.", ios(8, 13), tvos(8, 13)) API_UNAVAILABLE(macos);
- (PHImageRequestID)requestImageDataAndOrientationForAsset:(nonnull PHAsset *)asset options:(nullable PHImageRequestOptions *)options resultHandler:(nonnull void (^)(NSData * _Nullable __strong, NSString * _Nullable __strong, CGImagePropertyOrientation, NSDictionary * _Nullable))resultHandler API_AVAILABLE(macos(10.15), ios(13), tvos(13));
- (void)cancelImageRequest:(PHImageRequestID)requestID API_AVAILABLE(ios(8), tvos(10), macos(10.13));
- (PHImageRequestID)requestLivePhotoForAsset:(nonnull PHAsset *)asset targetSize:(CGSize)targetSize contentMode:(PHImageContentMode)contentMode options:(nullable PHLivePhotoRequestOptions *)options resultHandler:(nonnull void (^)(PHLivePhoto * _Nullable __strong, NSDictionary * _Nullable))resultHandler API_AVAILABLE(macos(10.15), ios(9.1), tvos(10));
- (PHImageRequestID)requestPlayerItemForVideo:(nonnull PHAsset *)asset options:(nullable PHVideoRequestOptions *)options resultHandler:(nonnull void (^)(AVPlayerItem * _Nullable __strong, NSDictionary * _Nullable))resultHandler API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (PHImageRequestID)requestExportSessionForVideo:(nonnull PHAsset *)asset options:(nullable PHVideoRequestOptions *)options exportPreset:(nonnull NSString *)exportPreset resultHandler:(nonnull void (^)(AVAssetExportSession * _Nullable __strong, NSDictionary * _Nullable))resultHandler API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (PHImageRequestID)requestAVAssetForVideo:(nonnull PHAsset *)asset options:(nullable PHVideoRequestOptions *)options resultHandler:(nonnull void (^)(AVAsset * _Nullable __strong, AVAudioMix * _Nullable __strong, NSDictionary * _Nullable))resultHandler API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(8), tvos(10), macos(10.15))
@interface PHCachingImageManager : PHImageManager
@property (assign, nonatomic) BOOL allowsCachingHighQualityImages API_DEPRECATED("No longer supported.", ios(8.0, 26.0), macos(10.15, 26.0), tvos(10.0, 26.0), visionos(1.0, 26.0));
- (void)startCachingImagesForAssets:(nonnull NSArray<PHAsset *> *)assets targetSize:(CGSize)targetSize contentMode:(PHImageContentMode)contentMode options:(nullable PHImageRequestOptions *)options API_AVAILABLE(ios(8), tvos(10), macos(10.15));
- (void)stopCachingImagesForAssets:(nonnull NSArray<PHAsset *> *)assets targetSize:(CGSize)targetSize contentMode:(PHImageContentMode)contentMode options:(nullable PHImageRequestOptions *)options API_AVAILABLE(ios(8), tvos(10), macos(10.15));
- (void)stopCachingImagesForAllAssets API_AVAILABLE(ios(8), tvos(10), macos(10.15));
@end

#ifdef __cplusplus
}
#endif
