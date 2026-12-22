#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKOperation.h>

@class CKRecordID;
@class CKUserIdentity;
@class CKUserIdentityLookupInfo;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), tvos(10.0, 17.0), watchos(3.0, 10.0))
@interface CKDiscoverUserIdentitiesOperation : CKOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithUserIdentityLookupInfos:(nonnull NSArray<CKUserIdentityLookupInfo *> *)userIdentityLookupInfos;
@property (copy, nonatomic) NSArray<CKUserIdentityLookupInfo *> * _Nonnull userIdentityLookupInfos;
@property (copy, nonatomic, nullable) void (^userIdentityDiscoveredBlock)(CKUserIdentity * _Nonnull __strong, CKUserIdentityLookupInfo * _Nonnull);
@property (copy, nonatomic, nullable) void (^discoverUserIdentitiesCompletionBlock)(NSError * _Nullable) API_DEPRECATED("No longer supported.", ios(10.0, 17.0), macos(10.12, 14.0), tvos(10.0, 17.0), watchos(3.0, 10.0));
@end

#ifdef __cplusplus
}
#endif
