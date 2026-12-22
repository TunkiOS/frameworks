#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKRecordID;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKUserIdentityLookupInfo : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithEmailAddress:(nonnull NSString *)emailAddress;
- (nonnull instancetype)initWithPhoneNumber:(nonnull NSString *)phoneNumber;
- (nonnull instancetype)initWithUserRecordID:(nonnull CKRecordID *)userRecordID;
+ (nonnull NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithEmails:(nonnull NSArray<NSString *> *)emails;
+ (nonnull NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithPhoneNumbers:(nonnull NSArray<NSString *> *)phoneNumbers;
+ (nonnull NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithRecordIDs:(nonnull NSArray<CKRecordID *> *)recordIDs;
@property (readonly, copy, nullable) NSString *emailAddress;
@property (readonly, copy, nullable) NSString *phoneNumber;
@property (readonly, copy, nullable) CKRecordID *userRecordID;
@end

#ifdef __cplusplus
}
#endif
