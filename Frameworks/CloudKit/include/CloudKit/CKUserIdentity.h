#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKRecordID;
@class CKUserIdentityLookupInfo;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKUserIdentity : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nullable) CKRecordID *userRecordID;
@property (readonly, copy, nullable) CKUserIdentityLookupInfo *lookupInfo;
@property (readonly, copy, nullable) NSPersonNameComponents *nameComponents;
@property (readonly, assign) BOOL hasiCloudAccount;
@property (readonly, copy) NSArray<NSString *> * _Nonnull contactIdentifiers API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macos(10.13, 15.0), watchos(4.0, 11.0));
@end

#ifdef __cplusplus
}
#endif
