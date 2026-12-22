#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKUserIdentity;
@class CKUserIdentityLookupInfo;
@class CNContact;

#ifdef __cplusplus
extern "C" {
#endif

/// Someone who asks to join.
API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) __attribute__((swift_name("CKShare.AccessRequester"))) __attribute__((objc_subclassing_restricted))
@interface CKShareAccessRequester : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Who it is.
@property (readonly, copy) CKUserIdentity * _Nonnull userIdentity;
/// How to find them.
@property (readonly, copy, nonatomic) CKUserIdentityLookupInfo * _Nonnull participantLookupInfo;
/// A contact to show for them.
@property (readonly, copy, nonatomic) CNContact * _Nonnull contact;
@end

#ifdef __cplusplus
}
#endif
