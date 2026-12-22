#pragma once
#include <os/availability.h>
#import <Photos/PhotosTypes.h>

typedef int32_t PHAssetResourceDataRequestID API_AVAILABLE(macos(10.15), ios(9), tvos(10));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(9), tvos(10)) static const PHAssetResourceDataRequestID PHInvalidAssetResourceDataRequestID = 0;
typedef void (^PHAssetResourceProgressHandler)(double) API_AVAILABLE(macos(10.15), ios(9), tvos(10));
@class PHAssetResource;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(9), tvos(10))
@interface PHAssetResourceRequestOptions : NSObject <NSCopying>
@property (getter=isNetworkAccessAllowed, assign, nonatomic) BOOL networkAccessAllowed;
@property (copy, nonatomic, nullable) PHAssetResourceProgressHandler progressHandler;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(9), tvos(10))
@interface PHAssetResourceManager : NSObject
+ (nonnull PHAssetResourceManager *)defaultManager API_AVAILABLE(macos(10.15), ios(9), tvos(10));
- (PHAssetResourceDataRequestID)requestDataForAssetResource:(nonnull PHAssetResource *)resource options:(nullable PHAssetResourceRequestOptions *)options dataReceivedHandler:(nonnull void (^)(NSData * _Nonnull))handler completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.15), ios(9), tvos(10));
- (void)writeDataForAssetResource:(nonnull PHAssetResource *)resource toFile:(nonnull NSURL *)fileURL options:(nullable PHAssetResourceRequestOptions *)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.15), ios(9), tvos(10));
- (void)cancelDataRequest:(PHAssetResourceDataRequestID)requestID API_AVAILABLE(macos(10.15), ios(9), tvos(10));
@end

#ifdef __cplusplus
}
#endif
