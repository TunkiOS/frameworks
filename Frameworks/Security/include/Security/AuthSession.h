#pragma once
#include <os/availability.h>

#define __AuthSession__ 1

#include <Security/Authorization.h>

typedef UInt32 SecuritySessionId;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : SecuritySessionId {
    noSecuritySession = 0,
    callerSecuritySession = ((SecuritySessionId)-1)
};
#else

enum {
    noSecuritySession = 0,
    callerSecuritySession = ((SecuritySessionId)-1)
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SessionAttributeBits : UInt32;
typedef enum SessionAttributeBits SessionAttributeBits;

enum SessionAttributeBits : UInt32 {
    sessionIsRoot = 1,
    sessionHasGraphicAccess = 16,
    sessionHasTTY = 32,
    sessionIsRemote = 4096
};
#else
typedef UInt32 SessionAttributeBits;

enum {
    sessionIsRoot = 1,
    sessionHasGraphicAccess = 16,
    sessionHasTTY = 32,
    sessionIsRemote = 4096
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SessionCreationFlags : UInt32;
typedef enum SessionCreationFlags SessionCreationFlags;

enum SessionCreationFlags : UInt32 {
    sessionKeepCurrentBootstrap = 32768
};
#else
typedef UInt32 SessionCreationFlags;

enum {
    sessionKeepCurrentBootstrap = 32768
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    errSessionSuccess = 0,
    errSessionInvalidId = -60500,
    errSessionInvalidAttributes = -60501,
    errSessionAuthorizationDenied = -60502,
    errSessionValueNotSet = -60503,
    errSessionInternal = -60008,
    errSessionInvalidFlags = -60011
};
#else

enum {
    errSessionSuccess = 0,
    errSessionInvalidId = -60500,
    errSessionInvalidAttributes = -60501,
    errSessionAuthorizationDenied = -60502,
    errSessionValueNotSet = -60503,
    errSessionInternal = -60008,
    errSessionInvalidFlags = -60011
};
#endif
/// Gives the number of the session that the program is in, and what kind it is. Others aren't known.
OSStatus SessionGetInfo(SecuritySessionId session, SecuritySessionId * _Nullable sessionId, SessionAttributeBits * _Nullable attributes);
OSStatus SessionCreate(SessionCreationFlags flags, SessionAttributeBits attributes);

#ifdef __cplusplus
}
#endif
