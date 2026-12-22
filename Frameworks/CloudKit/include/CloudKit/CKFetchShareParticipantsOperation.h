#pragma once
#include <os/availability.h>
#import <CloudKit/CKOperation.h>

@class CKUserIdentityLookupInfo;
@class CKShareParticipant;
@class CKRecordID;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKFetchShareParticipantsOperation : CKOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithUserIdentityLookupInfos:(nonnull NSArray<CKUserIdentityLookupInfo *> *)userIdentityLookupInfos;
@property (copy, nonatomic, nullable) NSArray<CKUserIdentityLookupInfo *> *userIdentityLookupInfos;
@property (copy, nonatomic, nullable) void (^shareParticipantFetchedBlock)(CKShareParticipant * _Nonnull) API_DEPRECATED("No longer supported.", ios(10.0, 15.0), macos(10.12, 12.0), tvos(10.0, 15.0), watchos(3.0, 8.0));
@property (copy, nonatomic, nullable) void (^perShareParticipantCompletionBlock)(CKUserIdentityLookupInfo * _Nonnull __strong, CKShareParticipant * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private));
@property (copy, nonatomic, nullable) void (^fetchShareParticipantsCompletionBlock)(NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
