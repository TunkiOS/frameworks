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

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKShareMetadata : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy) NSString * _Nonnull containerIdentifier;
@property (readonly, copy) CKShare * _Nonnull share;
@property (readonly, copy, nullable) CKRecordID *hierarchicalRootRecordID API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (readonly, assign) CKShareParticipantRole participantRole API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (readonly, assign) CKShareParticipantAcceptanceStatus participantStatus;
@property (readonly, assign) CKShareParticipantPermission participantPermission;
@property (readonly, copy) CKUserIdentity * _Nonnull ownerIdentity;
@property (readonly, copy, nullable) CKRecord *rootRecord;
@property (readonly, assign) CKShareParticipantType participantType API_OBSOLETED("No longer supported.", ios(10.0, 12.0, 26.0), macos(10.12, 10.14, 26.0), tvos(10.0, 12.0, 26.0), watchos(3.0, 5.0, 26.0));
@property (readonly, copy) CKRecordID * _Nonnull rootRecordID API_DEPRECATED("No longer supported.", ios(10.0, 16.0), macos(10.12, 13.0), tvos(10.0, 16.0), watchos(3.0, 9.0));
@end

#ifdef __cplusplus
}
#endif
