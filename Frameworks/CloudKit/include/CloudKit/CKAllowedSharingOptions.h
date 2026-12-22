#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CKSharingParticipantAccessOption : NSUInteger;
typedef enum CKSharingParticipantAccessOption CKSharingParticipantAccessOption;

/// Who may join.
enum API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos) CKSharingParticipantAccessOption : NSUInteger {
    /// Everyone who has the link.
    CKSharingParticipantAccessOptionAnyoneWithLink = 1 << 0,
    /// Only people who are invited.
    CKSharingParticipantAccessOptionSpecifiedRecipientsOnly = 1 << 1,
    /// The user can choose.
    CKSharingParticipantAccessOptionAny = CKSharingParticipantAccessOptionAnyoneWithLink | CKSharingParticipantAccessOptionSpecifiedRecipientsOnly
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CKSharingParticipantPermissionOption : NSUInteger;
typedef enum CKSharingParticipantPermissionOption CKSharingParticipantPermissionOption;

/// What those who join can do.
enum API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos) CKSharingParticipantPermissionOption : NSUInteger {
    /// They can only read.
    CKSharingParticipantPermissionOptionReadOnly = 1 << 0,
    /// They can read and write.
    CKSharingParticipantPermissionOptionReadWrite = 1 << 1,
    /// The user can choose.
    CKSharingParticipantPermissionOptionAny = CKSharingParticipantPermissionOptionReadOnly | CKSharingParticipantPermissionOptionReadWrite
};

/// What the user can choose from when sharing.
API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos)
@interface CKAllowedSharingOptions : NSObject <NSSecureCoding, NSCopying>
/// Makes options.
- (nonnull instancetype)initWithAllowedParticipantPermissionOptions:(CKSharingParticipantPermissionOption)allowedParticipantPermissionOptions allowedParticipantAccessOptions:(CKSharingParticipantAccessOption)allowedParticipantAccessOptions;
/// What those who join can do.
@property (assign) CKSharingParticipantPermissionOption allowedParticipantPermissionOptions;
/// Who may join.
@property (assign) CKSharingParticipantAccessOption allowedParticipantAccessOptions;
/// Whether the user can let others invite people.
@property (assign) BOOL allowsParticipantsToInviteOthers API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Everything can be chosen.
@property (readonly, nonatomic, strong, class) CKAllowedSharingOptions * _Nonnull standardOptions;
/// Whether people can ask to join.
@property (assign) BOOL allowsAccessRequests API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
