// The constants Photos exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <Photos/Photos.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreImage\"");
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");

NSString *const _Nonnull PHContentEditingInputCancelledKey = @"PHContentEditingInputCancelledKey";
NSString *const _Nonnull PHContentEditingInputErrorKey = @"PHContentEditingInputErrorKey";
NSString *const _Nonnull PHContentEditingInputResultIsInCloudKey = @"PHContentEditingInputResultIsInCloudKey";
NSString *const _Nonnull PHImageCancelledKey = @"PHImageCancelledKey";
NSString *const _Nonnull PHImageErrorKey = @"PHImageErrorKey";
const CGSize PHImageManagerMaximumSize = {-1, -1};
NSString *const _Nonnull PHImageResultIsDegradedKey = @"PHImageResultIsDegradedKey";
NSString *const _Nonnull PHImageResultIsInCloudKey = @"PHImageResultIsInCloudKey";
NSString *const _Nonnull PHImageResultRequestIDKey = @"PHImageResultRequestIDKey";
NSString *const PHLivePhotoEditingErrorDomain = @"LivePhotoShouldRenderAtPlaybackTime";
NSString *const _Nonnull PHLivePhotoInfoCancelledKey = @"PHLivePhotoInfoCancelledKey";
NSString *const _Nonnull PHLivePhotoInfoErrorKey = @"PHLivePhotoInfoErrorKey";
NSString *const _Nonnull PHLivePhotoInfoIsDegradedKey = @"PHLivePhotoInfoIsDegradedKey";
PHLivePhotoEditingOption _Nonnull PHLivePhotoShouldRenderAtPlaybackTime = @"LivePhotoShouldRenderAtPlaybackTime";
NSString *const PHLocalIdentifierNotFound = @"";
const NSErrorUserInfoKey PHLocalIdentifiersErrorKey = @"PHLocalIdentifiersErrorKey";
const NSErrorDomain PHPhotosErrorDomain = @"PHPhotosErrorDomain";
