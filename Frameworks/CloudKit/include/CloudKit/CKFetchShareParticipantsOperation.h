#pragma once
#include <os/availability.h>
#import <CloudKit/CKOperation.h>

@class CKUserIdentityLookupInfo;
@class CKShareParticipant;
@class CKRecordID;

#ifdef __cplusplus
extern "C" {
#endif

/// Finds people to share with.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKFetchShareParticipantsOperation : CKOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation that looks for some people.
- (nonnull instancetype)initWithUserIdentityLookupInfos:(nonnull NSArray<CKUserIdentityLookupInfo *> *)userIdentityLookupInfos;
/// Who to look for.
@property (copy, nonatomic, nullable) NSArray<CKUserIdentityLookupInfo *> *userIdentityLookupInfos;
/// Called for each person that is found.
@property (copy, nonatomic, nullable) void (^shareParticipantFetchedBlock)(CKShareParticipant * _Nonnull) API_DEPRECATED("No longer supported.", ios(10.0, 15.0), macos(10.12, 12.0), tvos(10.0, 15.0), watchos(3.0, 8.0));
/// Called for each person, found or not.
@property (copy, nonatomic, nullable) void (^perShareParticipantCompletionBlock)(CKUserIdentityLookupInfo * _Nonnull __strong, CKShareParticipant * _Nullable __strong, NSError * _Nullable) __attribute__((swift_private));
/// Called at the end.
@property (copy, nonatomic, nullable) void (^fetchShareParticipantsCompletionBlock)(NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
