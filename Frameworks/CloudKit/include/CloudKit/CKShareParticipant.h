#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CKUserIdentity;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CKShareParticipantAcceptanceStatus : NSInteger;
typedef enum CKShareParticipantAcceptanceStatus CKShareParticipantAcceptanceStatus;

/// Whether someone has joined.
enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) CKShareParticipantAcceptanceStatus : NSInteger {
    /// It isn't known.
    CKShareParticipantAcceptanceStatusUnknown,
    /// They were invited.
    CKShareParticipantAcceptanceStatusPending,
    /// They have.
    CKShareParticipantAcceptanceStatusAccepted,
    /// They left or were taken out.
    CKShareParticipantAcceptanceStatusRemoved
};
enum __attribute__((enum_extensibility(open))) CKShareParticipantPermission : NSInteger;
typedef enum CKShareParticipantPermission CKShareParticipantPermission;

/// What someone can do.
enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) CKShareParticipantPermission : NSInteger {
    /// It isn't known.
    CKShareParticipantPermissionUnknown,
    /// Nothing.
    CKShareParticipantPermissionNone,
    /// Read.
    CKShareParticipantPermissionReadOnly,
    /// Read and write.
    CKShareParticipantPermissionReadWrite
};
enum __attribute__((enum_extensibility(open))) CKShareParticipantRole : NSInteger;
typedef enum CKShareParticipantRole CKShareParticipantRole;

/// What part someone has in a share.
enum API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0)) CKShareParticipantRole : NSInteger {
    /// It isn't known.
    CKShareParticipantRoleUnknown = 0,
    /// They share it.
    CKShareParticipantRoleOwner = 1,
    /// They were invited.
    CKShareParticipantRolePrivateUser = 3,
    /// They have the link.
    CKShareParticipantRolePublicUser = 4,
    /// They can invite others.
    CKShareParticipantRoleAdministrator API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) = 2
};
enum __attribute__((enum_extensibility(open))) CKShareParticipantType : NSInteger;
typedef enum CKShareParticipantType CKShareParticipantType;

/// The older names for what part someone has in a share.
enum API_OBSOLETED("No longer supported.", macos(10.12, 10.14, 26.0), ios(10.0, 12.0, 26.0), tvos(10.0, 12.0, 26.0), watchos(3.0, 5.0, 26.0)) CKShareParticipantType : NSInteger {
    /// It isn't known.
    CKShareParticipantTypeUnknown = 0,
    /// They share it.
    CKShareParticipantTypeOwner = 1,
    /// They were invited.
    CKShareParticipantTypePrivateUser = 3,
    /// They have the link.
    CKShareParticipantTypePublicUser = 4
};

/// Someone who has joined a share or was invited.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKShareParticipant : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Who it is.
@property (readonly, copy) CKUserIdentity * _Nonnull userIdentity;
/// What part they have in it.
@property (assign) CKShareParticipantRole role API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
/// What part they have in it, under its older name.
@property (assign) CKShareParticipantType type API_OBSOLETED("No longer supported.", ios(10.0, 12.0, 26.0), macos(10.12, 10.14, 26.0), tvos(10.0, 12.0, 26.0), watchos(3.0, 5.0, 26.0));
/// Whether they have joined.
@property (readonly, assign) CKShareParticipantAcceptanceStatus acceptanceStatus;
/// What they can do.
@property (assign) CKShareParticipantPermission permission;
/// What tells them from others.
@property (readonly, copy) NSString *_Nonnull participantID __attribute__((swift_private)) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
/// Whether they had asked to join.
@property (readonly, assign, nonatomic) BOOL isApprovedRequester API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// When they were added.
@property (readonly, copy, nonatomic, nullable) NSDate *dateAddedToShare API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Makes a participant for whoever uses a link first.
+ (nonnull instancetype)oneTimeURLParticipant __attribute__((swift_name("oneTimeURLParticipant()"))) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Whether another object is the same participant with the same rights.
- (BOOL)isEqual:(nonnull id)object;
@end

#ifdef __cplusplus
}
#endif
