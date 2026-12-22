#pragma once
#include <os/availability.h>
#import <Photos/PhotosTypes.h>
#import <CoreGraphics/CGGeometry.h>

@class NSImage;
typedef int32_t PHLivePhotoRequestID API_AVAILABLE(macos(10.15), ios(9.1), tvos(10));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(9.1), tvos(10)) static const PHLivePhotoRequestID PHLivePhotoRequestIDInvalid = 0;
API_AVAILABLE(macos(10.15), ios(9.1), tvos(10)) extern NSString *const _Nonnull PHLivePhotoInfoErrorKey;
API_AVAILABLE(macos(10.15), ios(9.1), tvos(10)) extern NSString *const _Nonnull PHLivePhotoInfoIsDegradedKey;
API_AVAILABLE(macos(10.15), ios(9.1), tvos(10)) extern NSString *const _Nonnull PHLivePhotoInfoCancelledKey;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(9.1), tvos(10))
@interface PHLivePhoto : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(macos(10.15), ios(9.1), tvos(10));
@property (readonly, nonatomic) CGSize size API_AVAILABLE(ios(9.1), macos(10.12), tvos(10.0));
+ (PHLivePhotoRequestID)requestLivePhotoWithResourceFileURLs:(nonnull NSArray<NSURL *> *)fileURLs placeholderImage:(nullable NSImage *)image targetSize:(CGSize)targetSize contentMode:(PHImageContentMode)contentMode resultHandler:(nonnull void (^)(PHLivePhoto * _Nullable __strong, NSDictionary * _Nonnull))resultHandler API_AVAILABLE(macos(10.15), ios(9.1), tvos(10));
+ (void)cancelLivePhotoRequestWithRequestID:(PHLivePhotoRequestID)requestID API_AVAILABLE(macos(10.15), ios(9.1), tvos(10));
@end

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface PHLivePhoto(NSItemProvider) <NSItemProviderReading>
@end

#ifdef __cplusplus
}
#endif
