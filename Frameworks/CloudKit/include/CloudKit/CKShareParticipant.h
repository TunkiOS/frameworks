#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CKUserIdentity;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CKShareParticipantAcceptanceStatus : NSInteger;
typedef enum CKShareParticipantAcceptanceStatus CKShareParticipantAcceptanceStatus;

enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) CKShareParticipantAcceptanceStatus : NSInteger {
    CKShareParticipantAcceptanceStatusUnknown,
    CKShareParticipantAcceptanceStatusPending,
    CKShareParticipantAcceptanceStatusAccepted,
    CKShareParticipantAcceptanceStatusRemoved
};
enum __attribute__((enum_extensibility(open))) CKShareParticipantPermission : NSInteger;
typedef enum CKShareParticipantPermission CKShareParticipantPermission;

enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) CKShareParticipantPermission : NSInteger {
    CKShareParticipantPermissionUnknown,
    CKShareParticipantPermissionNone,
    CKShareParticipantPermissionReadOnly,
    CKShareParticipantPermissionReadWrite
};
enum __attribute__((enum_extensibility(open))) CKShareParticipantRole : NSInteger;
typedef enum CKShareParticipantRole CKShareParticipantRole;

enum API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0)) CKShareParticipantRole : NSInteger {
    CKShareParticipantRoleUnknown = 0,
    CKShareParticipantRoleOwner = 1,
    CKShareParticipantRolePrivateUser = 3,
    CKShareParticipantRolePublicUser = 4,
    CKShareParticipantRoleAdministrator API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) = 2
};
enum __attribute__((enum_extensibility(open))) CKShareParticipantType : NSInteger;
typedef enum CKShareParticipantType CKShareParticipantType;

enum API_OBSOLETED("No longer supported.", macos(10.12, 10.14, 26.0), ios(10.0, 12.0, 26.0), tvos(10.0, 12.0, 26.0), watchos(3.0, 5.0, 26.0)) CKShareParticipantType : NSInteger {
    CKShareParticipantTypeUnknown = 0,
    CKShareParticipantTypeOwner = 1,
    CKShareParticipantTypePrivateUser = 3,
    CKShareParticipantTypePublicUser = 4
};

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKShareParticipant : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy) CKUserIdentity * _Nonnull userIdentity;
@property (assign) CKShareParticipantRole role API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (assign) CKShareParticipantType type API_OBSOLETED("No longer supported.", ios(10.0, 12.0, 26.0), macos(10.12, 10.14, 26.0), tvos(10.0, 12.0, 26.0), watchos(3.0, 5.0, 26.0));
@property (readonly, assign) CKShareParticipantAcceptanceStatus acceptanceStatus;
@property (assign) CKShareParticipantPermission permission;
@property (readonly, copy) NSString *_Nonnull participantID __attribute__((swift_private)) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@property (readonly, assign, nonatomic) BOOL isApprovedRequester API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, copy, nonatomic, nullable) NSDate *dateAddedToShare API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
+ (nonnull instancetype)oneTimeURLParticipant __attribute__((swift_name("oneTimeURLParticipant()"))) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
- (BOOL)isEqual:(nonnull id)object;
@end

#ifdef __cplusplus
}
#endif
