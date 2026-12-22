#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PHAsset.h>
#import <Photos/PHChangeRequest.h>
#import <Photos/PHContentEditingOutput.h>

@class NSImage;
@class CLLocation;
@class PHAssetResource;
@class PHObjectPlaceholder;
@class PHContentEditingInputRequestOptions;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(8), tvos(10))
@interface PHAssetChangeRequest : PHChangeRequest
+ (nonnull instancetype)creationRequestForAssetFromImage:(nonnull NSImage *)image API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nullable instancetype)creationRequestForAssetFromImageAtFileURL:(nonnull NSURL *)fileURL API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nullable instancetype)creationRequestForAssetFromVideoAtFileURL:(nonnull NSURL *)fileURL API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@property (readonly, nonatomic, strong, nullable) PHObjectPlaceholder *placeholderForCreatedAsset;
@property (assign, readwrite, nonatomic) PHAssetRating rating API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@property (readwrite, copy, nonatomic, nullable) NSString *caption API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
+ (void)deleteAssets:(nonnull id<NSFastEnumeration>)assets API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull instancetype)changeRequestForAsset:(nonnull PHAsset *)asset API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@property (readwrite, nonatomic, strong, nullable) NSDate *creationDate;
@property (readwrite, nonatomic, strong, nullable) CLLocation *location;
@property (readwrite, copy, nonatomic, nullable) NSTimeZone *timeZone API_AVAILABLE(ios(27.3), macos(27.3), tvos(27.3), visionos(27.3));
@property (getter=isFavorite, assign, readwrite, nonatomic) BOOL favorite;
@property (getter=isHidden, assign, readwrite, nonatomic) BOOL hidden;
- (void)setLivePhotoVideoPlaybackEnabled:(BOOL)enabled API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27));
- (void)addKeyword:(nonnull NSString *)keyword API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27));
- (void)removeKeyword:(nonnull NSString *)keyword API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27));
@property (readwrite, nonatomic, strong, nullable) PHContentEditingOutput *contentEditingOutput;
- (void)revertAssetContentToOriginal API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)revertAssetContentToOriginalResourceChoice:(PHOriginalResourceChoice)choice API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27));
@end

typedef NSUInteger PHContentEditingInputRequestID API_AVAILABLE(macos(10.15), ios(8), tvos(10));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(8), tvos(10))
@interface PHContentEditingInputRequestOptions : NSObject
@property (copy, nonatomic) BOOL (^ _Nonnull canHandleAdjustmentData)(PHAdjustmentData * _Nonnull);
@property (getter=isNetworkAccessAllowed, assign, nonatomic) BOOL networkAccessAllowed;
@property (copy, nonatomic, nullable) void (^progressHandler)(double, BOOL * _Nonnull);
@property (assign, nonatomic) BOOL skipsDisplaySizeImage API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@property (assign, nonatomic) PHOriginalResourceChoice originalResourceChoice API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@end

@interface PHAsset(PHContentEditingInput)
- (PHContentEditingInputRequestID)requestContentEditingInputWithOptions:(nullable PHContentEditingInputRequestOptions *)options completionHandler:(nonnull void (^)(PHContentEditingInput * _Nullable __strong, NSDictionary * _Nonnull))completionHandler API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)cancelContentEditingInputRequest:(PHContentEditingInputRequestID)requestID API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@end

API_AVAILABLE(macos(10.15), ios(8), tvos(10)) extern NSString *const _Nonnull PHContentEditingInputResultIsInCloudKey;
API_AVAILABLE(macos(10.15), ios(8), tvos(10)) extern NSString *const _Nonnull PHContentEditingInputCancelledKey;
API_AVAILABLE(macos(10.15), ios(8), tvos(10)) extern NSString *const _Nonnull PHContentEditingInputErrorKey;

@interface PHContentEditingOutput(PHAssetChangeRequest)
- (nonnull instancetype)initWithPlaceholderForCreatedAsset:(nonnull PHObjectPlaceholder *)placeholderForCreatedAsset API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@end

#ifdef __cplusplus
}
#endif
