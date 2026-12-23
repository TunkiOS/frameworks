#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKRecordID;
@class CKUserIdentityLookupInfo;

#ifdef __cplusplus
extern "C" {
#endif

/// Someone who uses the cloud.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKUserIdentity : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Their record.
@property (readonly, copy, nullable) CKRecordID *userRecordID;
/// How they were found.
@property (readonly, copy, nullable) CKUserIdentityLookupInfo *lookupInfo;
/// Their name.
@property (readonly, copy, nullable) NSPersonNameComponents *nameComponents;
/// Whether they have an account.
@property (readonly, assign) BOOL hasiCloudAccount;
/// Those of the user's contacts that are them.
@property (readonly, copy) NSArray<NSString *> * _Nonnull contactIdentifiers API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(10.13, 15.0), watchos(4.0, 11.0));
@end

#ifdef __cplusplus
}
#endif
