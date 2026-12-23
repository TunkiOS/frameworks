#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKRecordID;

#ifdef __cplusplus
extern "C" {
#endif

/// How to find someone.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKUserIdentityLookupInfo : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// By an email address.
- (nonnull instancetype)initWithEmailAddress:(nonnull NSString *)emailAddress;
/// By a phone number.
- (nonnull instancetype)initWithPhoneNumber:(nonnull NSString *)phoneNumber;
/// By their record.
- (nonnull instancetype)initWithUserRecordID:(nonnull CKRecordID *)userRecordID;
/// Several people, by their email addresses.
+ (nonnull NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithEmails:(nonnull NSArray<NSString *> *)emails;
/// Several people, by their phone numbers.
+ (nonnull NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithPhoneNumbers:(nonnull NSArray<NSString *> *)phoneNumbers;
/// Several people, by their records.
+ (nonnull NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithRecordIDs:(nonnull NSArray<CKRecordID *> *)recordIDs;
/// The email address, or nil.
@property (readonly, copy, nullable) NSString *emailAddress;
/// The phone number, or nil.
@property (readonly, copy, nullable) NSString *phoneNumber;
/// The record, or nil.
@property (readonly, copy, nullable) CKRecordID *userRecordID;
@end

#ifdef __cplusplus
}
#endif
