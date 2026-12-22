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

__attribute__((visibility("default"))) extern const CKRecordType _Nonnull CKRecordTypeShare API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKRecordNameZoneWideShare API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKShareTitleKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKShareThumbnailImageDataKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
__attribute__((visibility("default"))) extern const CKRecordFieldKey _Nonnull CKShareTypeKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKShare : CKRecord <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithRootRecord:(nonnull CKRecord *)rootRecord;
- (nonnull instancetype)initWithRootRecord:(nonnull CKRecord *)rootRecord shareID:(nonnull CKRecordID *)shareID __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRecordZoneID:(nonnull CKRecordZoneID *)recordZoneID __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
@property (assign) CKShareParticipantPermission publicPermission;
@property (readonly, copy, nullable) NSURL *URL;
@property (readonly, copy) NSArray<CKShareParticipant *> * _Nonnull participants;
@property (readonly, copy) CKShareParticipant * _Nonnull owner;
@property (readonly, copy, nullable) CKShareParticipant *currentUserParticipant;
- (void)addParticipant:(nonnull CKShareParticipant *)participant;
- (void)removeParticipant:(nonnull CKShareParticipant *)participant;
- (nullable NSURL *)oneTimeURLForParticipantID:(nonnull NSString *)participantID API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType __attribute__((unavailable));
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType recordID:(nonnull CKRecordID *)recordID __attribute__((unavailable));
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType zoneID:(nonnull CKRecordZoneID *)zoneID __attribute__((unavailable));
@property (readonly, copy) NSArray<CKShareAccessRequester *> * _Nonnull requesters API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, copy) NSArray<CKShareBlockedIdentity *> * _Nonnull blockedIdentities API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (assign, readwrite) BOOL allowsAccessRequests API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (void)denyRequesters:(nonnull NSArray<CKShareAccessRequester *> *)requesters API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (void)blockRequesters:(nonnull NSArray<CKShareAccessRequester *> *)requesters API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (void)unblockIdentities:(nonnull NSArray<CKShareBlockedIdentity *> *)blockedIdentities API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

#ifdef __cplusplus
}
#endif
