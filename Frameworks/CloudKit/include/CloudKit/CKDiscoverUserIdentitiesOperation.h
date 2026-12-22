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

/// Finds people by their addresses.
API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), tvos(10.0, 17.0), watchos(3.0, 10.0))
@interface CKDiscoverUserIdentitiesOperation : CKOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation that looks for some people.
- (nonnull instancetype)initWithUserIdentityLookupInfos:(nonnull NSArray<CKUserIdentityLookupInfo *> *)userIdentityLookupInfos;
/// Who to look for.
@property (copy, nonatomic) NSArray<CKUserIdentityLookupInfo *> * _Nonnull userIdentityLookupInfos;
/// Called for each person that is found.
@property (copy, nonatomic, nullable) void (^userIdentityDiscoveredBlock)(CKUserIdentity * _Nonnull __strong, CKUserIdentityLookupInfo * _Nonnull);
/// Called at the end.
@property (copy, nonatomic, nullable) void (^discoverUserIdentitiesCompletionBlock)(NSError * _Nullable) API_DEPRECATED("No longer supported.", ios(10.0, 17.0), macos(10.12, 14.0), tvos(10.0, 17.0), watchos(3.0, 10.0));
@end

#ifdef __cplusplus
}
#endif
