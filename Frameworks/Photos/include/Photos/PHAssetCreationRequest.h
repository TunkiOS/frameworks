#pragma once
#include <os/availability.h>
#import <Photos/PhotosTypes.h>
#import <Photos/PHAssetChangeRequest.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(9), tvos(10))
@interface PHAssetResourceCreationOptions : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *originalFilename;
@property (copy, nonatomic, nullable) UTType *contentType API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0));
@property (copy, nonatomic, nullable) NSString *uniformTypeIdentifier API_DEPRECATED("No longer supported.", ios(9.0, 100000.0), macos(10.15, 100000.0), tvos(10.0, 100000.0), visionos(1.0, 100000.0));
@property (assign, nonatomic) BOOL shouldMoveFile;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(9), tvos(10))
@interface PHAssetCreationRequest : PHAssetChangeRequest
+ (nonnull instancetype)creationRequestForAsset API_AVAILABLE(macos(10.15), ios(9), tvos(10));
@property (assign, readwrite, nonatomic) PHOriginalResourceChoice originalResourceChoice API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
+ (BOOL)supportsAssetResourceTypes:(nonnull NSArray<NSNumber *> *)types API_AVAILABLE(macos(10.15), ios(9), tvos(10));
- (void)addResourceWithType:(PHAssetResourceType)type fileURL:(nonnull NSURL *)fileURL options:(nullable PHAssetResourceCreationOptions *)options API_AVAILABLE(macos(10.15), ios(9), tvos(10));
- (void)addResourceWithType:(PHAssetResourceType)type data:(nonnull NSData *)data options:(nullable PHAssetResourceCreationOptions *)options API_AVAILABLE(macos(10.15), ios(9), tvos(10));
@end

#ifdef __cplusplus
}
#endif
