#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKRecord.h>
#import <CloudKit/CKShareParticipant.h>

@class CKShareAccessRequester;
@class CKShareBlockedIdentity;
@class CKUserIdentityLookupInfo;

#ifdef __cplusplus
extern "C" {
#endif

/// The type of shares.
__attribute__((visibility("default"))) extern const CKRecordType _Nonnull CKRecordTypeShare API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// The name of the share of a whole zone.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKRecordNameZoneWideShare API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
/// The title to show for a share.
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKShareTitleKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// The image to show for a share.
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKShareThumbnailImageDataKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// What kind of thing is shared.
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKShareTypeKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));

/// The record that says who can see others.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKShare : CKRecord <NSSecureCoding, NSCopying>
/// Makes a share of a record and those under it.
- (nonnull instancetype)initWithRootRecord:(nonnull CKRecord *)rootRecord;
/// Makes a share of a record with an identifier.
- (nonnull instancetype)initWithRootRecord:(nonnull CKRecord *)rootRecord shareID:(nonnull CKRecordID *)shareID __attribute__((objc_designated_initializer));
/// Makes a share of a whole zone.
- (nonnull instancetype)initWithRecordZoneID:(nonnull CKRecordZoneID *)recordZoneID __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
/// Reads one from an archive.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// What everyone who has the link can do.
@property (assign) CKShareParticipantPermission publicPermission;
/// The link, once the share was saved.
@property (readonly, copy, nullable) NSURL *URL;
/// Who has joined or was invited.
@property (readonly, copy) NSArray<CKShareParticipant *> * _Nonnull participants;
/// Who shares it.
@property (readonly, copy) CKShareParticipant * _Nonnull owner;
/// The user, if they are among those.
@property (readonly, copy, nullable) CKShareParticipant *currentUserParticipant;
/// Invites someone, or changes what they can do.
- (void)addParticipant:(nonnull CKShareParticipant *)participant;
/// Takes someone out.
- (void)removeParticipant:(nonnull CKShareParticipant *)participant;
/// The link that only one person can use.
- (nullable NSURL *)oneTimeURLForParticipantID:(nonnull NSString *)participantID API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for shares.
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType __attribute__((unavailable));
/// Not for shares.
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType recordID:(nonnull CKRecordID *)recordID __attribute__((unavailable));
/// Not for shares.
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType zoneID:(nonnull CKRecordZoneID *)zoneID __attribute__((unavailable));
/// Who has asked to join.
@property (readonly, copy) NSArray<CKShareAccessRequester *> * _Nonnull requesters API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Who can't ask any more.
@property (readonly, copy) NSArray<CKShareBlockedIdentity *> * _Nonnull blockedIdentities API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Whether people can ask to join.
@property (assign, readwrite) BOOL allowsAccessRequests API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Says no to some who have asked.
- (void)denyRequesters:(nonnull NSArray<CKShareAccessRequester *> *)requesters API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Says no to some who have asked, and keeps them from asking again.
- (void)blockRequesters:(nonnull NSArray<CKShareAccessRequester *> *)requesters API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Lets people ask again.
- (void)unblockIdentities:(nonnull NSArray<CKShareBlockedIdentity *> *)blockedIdentities API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

#ifdef __cplusplus
}
#endif
