#pragma once
#include <os/availability.h>
#import <CloudKit/CKDefines.h>
#import <CloudKit/CKShareParticipant.h>

@class CKShare;
@class CKRecord;
@class CKRecordID;

#ifdef __cplusplus
extern "C" {
#endif

/// What a link shares.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKShareMetadata : NSObject <NSCopying, NSSecureCoding>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The container that it is in.
@property (readonly, copy) NSString * _Nonnull containerIdentifier;
/// The share.
@property (readonly, copy) CKShare * _Nonnull share;
/// The record that is shared, or nil if it is a zone.
@property (readonly, copy, nullable) CKRecordID *hierarchicalRootRecordID API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// What part the user has in it.
@property (readonly, assign) CKShareParticipantRole participantRole API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
/// Whether the user has joined.
@property (readonly, assign) CKShareParticipantAcceptanceStatus participantStatus;
/// What the user can do.
@property (readonly, assign) CKShareParticipantPermission participantPermission;
/// Who shares it.
@property (readonly, copy) CKUserIdentity * _Nonnull ownerIdentity;
/// The record that is shared, if it was asked for.
@property (readonly, copy, nullable) CKRecord *rootRecord;
/// What part the user has in it, under its older name.
@property (readonly, assign) CKShareParticipantType participantType API_OBSOLETED("No longer supported.", ios(10.0, 12.0, 26.0), macos(10.12, 10.14, 26.0), tvos(10.0, 12.0, 26.0), watchos(3.0, 5.0, 26.0));
/// The record that is shared, under its older name.
@property (readonly, copy) CKRecordID * _Nonnull rootRecordID API_DEPRECATED("No longer supported.", ios(10.0, 16.0), macos(10.12, 13.0), tvos(10.0, 16.0), watchos(3.0, 9.0));
@end

#ifdef __cplusplus
}
#endif
