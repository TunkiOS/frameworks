#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <MacTypes.h>
#include <Availability.h>
#include <CoreFoundation/CFAvailability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>
#include <stdio.h>

#define kAuthorizationEmptyEnvironment NULL

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    errAuthorizationSuccess = 0,
    errAuthorizationInvalidSet = -60001,
    errAuthorizationInvalidRef = -60002,
    errAuthorizationInvalidTag = -60003,
    errAuthorizationInvalidPointer = -60004,
    errAuthorizationDenied = -60005,
    errAuthorizationCanceled = -60006,
    errAuthorizationInteractionNotAllowed = -60007,
    errAuthorizationInternal = -60008,
    errAuthorizationExternalizeNotAllowed = -60009,
    errAuthorizationInternalizeNotAllowed = -60010,
    errAuthorizationInvalidFlags = -60011,
    errAuthorizationToolExecuteFailure = -60031,
    errAuthorizationToolEnvironmentError = -60032,
    errAuthorizationBadAddress = -60033
};
#else

enum {
    errAuthorizationSuccess = 0,
    errAuthorizationInvalidSet = -60001,
    errAuthorizationInvalidRef = -60002,
    errAuthorizationInvalidTag = -60003,
    errAuthorizationInvalidPointer = -60004,
    errAuthorizationDenied = -60005,
    errAuthorizationCanceled = -60006,
    errAuthorizationInteractionNotAllowed = -60007,
    errAuthorizationInternal = -60008,
    errAuthorizationExternalizeNotAllowed = -60009,
    errAuthorizationInternalizeNotAllowed = -60010,
    errAuthorizationInvalidFlags = -60011,
    errAuthorizationToolExecuteFailure = -60031,
    errAuthorizationToolEnvironmentError = -60032,
    errAuthorizationBadAddress = -60033
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AuthorizationFlags : UInt32;
typedef enum AuthorizationFlags AuthorizationFlags;

enum AuthorizationFlags : UInt32 {
    kAuthorizationFlagDefaults = 0,
    kAuthorizationFlagInteractionAllowed = (1 << 0),
    kAuthorizationFlagExtendRights = (1 << 1),
    kAuthorizationFlagPartialRights = (1 << 2),
    kAuthorizationFlagDestroyRights = (1 << 3),
    kAuthorizationFlagPreAuthorize = (1 << 4),
    kAuthorizationFlagSkipInternalAuth = (1 << 9),
    kAuthorizationFlagNoData = (1 << 20)
};
#else
typedef UInt32 AuthorizationFlags;

enum {
    kAuthorizationFlagDefaults = 0,
    kAuthorizationFlagInteractionAllowed = (1 << 0),
    kAuthorizationFlagExtendRights = (1 << 1),
    kAuthorizationFlagPartialRights = (1 << 2),
    kAuthorizationFlagDestroyRights = (1 << 3),
    kAuthorizationFlagPreAuthorize = (1 << 4),
    kAuthorizationFlagSkipInternalAuth = (1 << 9),
    kAuthorizationFlagNoData = (1 << 20)
};
#endif

enum {
    kAuthorizationFlagCanNotPreAuthorize = (1 << 0)
};
struct AuthorizationOpaqueRef;
typedef const struct AuthorizationOpaqueRef *AuthorizationRef;
typedef const char *AuthorizationString;

typedef struct {
    AuthorizationString _Nonnull name;
    size_t valueLength;
    void * _Nullable value;
    UInt32 flags;
} AuthorizationItem;

typedef struct {
    UInt32 count;
    AuthorizationItem * _Nullable items;
} AuthorizationItemSet;

#define kAuthorizationExternalFormLength 32

typedef struct {
    char bytes[32];
} AuthorizationExternalForm;
typedef AuthorizationItemSet AuthorizationRights;
typedef AuthorizationItemSet AuthorizationEnvironment;
OSStatus AuthorizationCreate(const AuthorizationRights * _Nullable rights, const AuthorizationEnvironment * _Nullable environment, AuthorizationFlags flags, AuthorizationRef _Nullable * _Nullable authorization);
OSStatus AuthorizationFree(AuthorizationRef _Nonnull authorization, AuthorizationFlags flags);
OSStatus AuthorizationCopyRights(AuthorizationRef _Nonnull authorization, const AuthorizationRights * _Nonnull rights, const AuthorizationEnvironment * _Nullable environment, AuthorizationFlags flags, AuthorizationRights * _Nullable * _Nullable authorizedRights);
typedef void (^AuthorizationAsyncCallback)(OSStatus, AuthorizationRights * _Nullable);
void AuthorizationCopyRightsAsync(AuthorizationRef _Nonnull authorization, const AuthorizationRights * _Nonnull rights, const AuthorizationEnvironment * _Nullable environment, AuthorizationFlags flags, AuthorizationAsyncCallback _Nonnull callbackBlock);
OSStatus AuthorizationCopyInfo(AuthorizationRef _Nonnull authorization, AuthorizationString _Nullable tag, AuthorizationItemSet * _Nullable * _Nonnull info);
OSStatus AuthorizationMakeExternalForm(AuthorizationRef _Nonnull authorization, AuthorizationExternalForm * _Nonnull extForm);
OSStatus AuthorizationCreateFromExternalForm(const AuthorizationExternalForm * _Nonnull extForm, AuthorizationRef _Nullable * _Nonnull authorization);
OSStatus AuthorizationFreeItemSet(AuthorizationItemSet * _Nonnull set);
OSStatus AuthorizationExecuteWithPrivileges(AuthorizationRef _Nonnull authorization, const char * _Nonnull pathToTool, AuthorizationFlags options, char *const _Nonnull * _Nonnull arguments, FILE * _Nullable * _Nullable communicationsPipe) API_DEPRECATED("No longer supported.", macos(10.1, 10.7));
OSStatus AuthorizationCopyPrivilegedReference(AuthorizationRef _Nullable * _Nonnull authorization, AuthorizationFlags flags) API_DEPRECATED("No longer supported.", macos(10.1, 10.7));

#ifdef __cplusplus
}
#endif
