#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CKSharingParticipantAccessOption : NSUInteger;
typedef enum CKSharingParticipantAccessOption CKSharingParticipantAccessOption;

enum API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos) CKSharingParticipantAccessOption : NSUInteger {
    CKSharingParticipantAccessOptionAnyoneWithLink = 1 << 0,
    CKSharingParticipantAccessOptionSpecifiedRecipientsOnly = 1 << 1,
    CKSharingParticipantAccessOptionAny = CKSharingParticipantAccessOptionAnyoneWithLink | CKSharingParticipantAccessOptionSpecifiedRecipientsOnly
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CKSharingParticipantPermissionOption : NSUInteger;
typedef enum CKSharingParticipantPermissionOption CKSharingParticipantPermissionOption;

enum API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos) CKSharingParticipantPermissionOption : NSUInteger {
    CKSharingParticipantPermissionOptionReadOnly = 1 << 0,
    CKSharingParticipantPermissionOptionReadWrite = 1 << 1,
    CKSharingParticipantPermissionOptionAny = CKSharingParticipantPermissionOptionReadOnly | CKSharingParticipantPermissionOptionReadWrite
};

API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos)
@interface CKAllowedSharingOptions : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithAllowedParticipantPermissionOptions:(CKSharingParticipantPermissionOption)allowedParticipantPermissionOptions allowedParticipantAccessOptions:(CKSharingParticipantAccessOption)allowedParticipantAccessOptions;
@property (assign) CKSharingParticipantPermissionOption allowedParticipantPermissionOptions;
@property (assign) CKSharingParticipantAccessOption allowedParticipantAccessOptions;
@property (assign) BOOL allowsParticipantsToInviteOthers API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, strong, class) CKAllowedSharingOptions * _Nonnull standardOptions;
@property (assign) BOOL allowsAccessRequests API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
