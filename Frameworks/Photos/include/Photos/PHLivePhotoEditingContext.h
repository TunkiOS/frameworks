#pragma once
#include <os/availability.h>
#import <Photos/PHLivePhoto.h>
#import <CoreImage/CIImage.h>
#import <CoreMedia/CMTime.h>
#import <ImageIO/CGImageProperties.h>

@protocol PHLivePhotoFrame;
@class PHContentEditingInput;
@class PHContentEditingOutput;
typedef CIImage * _Nullable (^PHLivePhotoFrameProcessingBlock)(id<PHLivePhotoFrame> _Nonnull __strong, NSError * _Nullable * _Nonnull) API_AVAILABLE(macos(10.12), ios(10), tvos(10));
typedef NSString *const PHLivePhotoEditingOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.12), ios(10), tvos(10));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10), tvos(10))
@interface PHLivePhotoEditingContext : NSObject
- (nullable instancetype)initWithLivePhotoEditingInput:(nonnull PHContentEditingInput *)livePhotoInput __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.12), ios(10), tvos(10));
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(macos(10.12), ios(10), tvos(10));
@property (readonly) CIImage * _Nonnull fullSizeImage;
@property (readonly) CMTime duration;
@property (readonly) CMTime photoTime;
@property (copy, nullable) PHLivePhotoFrameProcessingBlock frameProcessor;
@property float audioVolume;
@property (readonly) CGImagePropertyOrientation orientation;
- (void)prepareLivePhotoForPlaybackWithTargetSize:(CGSize)targetSize options:(nullable NSDictionary<NSString *,id> *)options completionHandler:(nonnull void (^)(PHLivePhoto * _Nullable __strong, NSError * _Nullable))handler __attribute__((swift_async_name("livePhotoForPlayback(targetSize:options:)"))) API_AVAILABLE(macos(10.12), ios(10), tvos(10));
- (void)saveLivePhotoToOutput:(nonnull PHContentEditingOutput *)output options:(nullable NSDictionary<NSString *,id> *)options completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler __attribute__((swift_async_error(zero_argument, 1))) API_AVAILABLE(macos(10.12), ios(10), tvos(10));
- (void)cancel API_AVAILABLE(macos(10.12), ios(10), tvos(10));
@end

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.12), ios(10), tvos(10)) PHLivePhotoFrameType : NSInteger;
typedef enum PHLivePhotoFrameType PHLivePhotoFrameType API_AVAILABLE(macos(10.12), ios(10), tvos(10));

enum API_AVAILABLE(macos(10.12), ios(10), tvos(10)) PHLivePhotoFrameType : NSInteger {
    PHLivePhotoFrameTypePhoto API_AVAILABLE(macos(10.12), ios(10), tvos(10)),
    PHLivePhotoFrameTypeVideo API_AVAILABLE(macos(10.12), ios(10), tvos(10))
};

API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0))
@protocol PHLivePhotoFrame
@property (readonly) CIImage * _Nonnull image;
@property (readonly) CMTime time;
@property (readonly, nonatomic) PHLivePhotoFrameType type;
@property (readonly) CGFloat renderScale;
@end

API_AVAILABLE(macos(10.12)) extern PHLivePhotoEditingOption _Nonnull PHLivePhotoShouldRenderAtPlaybackTime API_AVAILABLE(ios(11), tvos(11));
extern NSString *const PHLivePhotoEditingErrorDomain API_DEPRECATED("No longer supported.", macos(10.12, 10.15)) API_UNAVAILABLE(ios, tvos, macCatalyst);
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.12), ios(10), tvos(10)) PHLivePhotoEditingErrorCode : NSInteger;
typedef enum PHLivePhotoEditingErrorCode PHLivePhotoEditingErrorCode API_AVAILABLE(macos(10.12), ios(10), tvos(10));

enum API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios, tvos, macCatalyst) PHLivePhotoEditingErrorCode : NSInteger {
    PHLivePhotoEditingErrorCodeUnknown API_AVAILABLE(ios(10), tvos(10)) API_DEPRECATED("No longer supported.", macos(10.12, 10.15)),
    PHLivePhotoEditingErrorCodeAborted API_AVAILABLE(ios(10), tvos(10)) API_DEPRECATED("No longer supported.", macos(10.12, 10.15))
};

#ifdef __cplusplus
}
#endif
