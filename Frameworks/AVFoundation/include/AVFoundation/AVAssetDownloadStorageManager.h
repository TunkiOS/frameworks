#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVAssetDownloadStorageManagementPolicy;
typedef NSString *AVAssetDownloadedAssetEvictionPriority __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(11.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

extern const AVAssetDownloadedAssetEvictionPriority _Nonnull AVAssetDownloadedAssetEvictionPriorityImportant API_AVAILABLE(macos(10.15), ios(11.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern const AVAssetDownloadedAssetEvictionPriority _Nonnull AVAssetDownloadedAssetEvictionPriorityDefault API_AVAILABLE(macos(10.15), ios(11.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);

API_AVAILABLE(macos(10.15), ios(11.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface AVAssetDownloadStorageManager : NSObject
+ (nonnull AVAssetDownloadStorageManager *)sharedDownloadStorageManager;
- (void)setStorageManagementPolicy:(nonnull AVAssetDownloadStorageManagementPolicy *)storageManagementPolicy forURL:(nonnull NSURL *)downloadStorageURL;
- (nullable AVAssetDownloadStorageManagementPolicy *)storageManagementPolicyForURL:(nonnull NSURL *)downloadStorageURL;
@end

@class AVAssetDownloadStorageManagementPolicyInternal;

API_AVAILABLE(macos(10.15), ios(11.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface AVAssetDownloadStorageManagementPolicy : NSObject <NSCopying, NSMutableCopying> {
@private
    AVAssetDownloadStorageManagementPolicyInternal *_storageManagementPolicy;
}
@property (readonly, copy, nonatomic) AVAssetDownloadedAssetEvictionPriority _Nonnull priority;
@property (readonly, copy, nonatomic) NSDate * _Nonnull expirationDate;
@end

API_AVAILABLE(macos(10.15), ios(11.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface AVMutableAssetDownloadStorageManagementPolicy : AVAssetDownloadStorageManagementPolicy
@property (copy, nonatomic) AVAssetDownloadedAssetEvictionPriority _Nonnull priority;
@property (copy, nonatomic) NSDate * _Nonnull expirationDate;
@end

#ifdef __cplusplus
}
#endif
