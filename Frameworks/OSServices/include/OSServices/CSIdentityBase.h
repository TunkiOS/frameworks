#pragma once
#include <os/availability.h>
#include <Security/SecBase.h>
#include <Availability.h>
#include <sys/types.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kCSIdentityErrorDomain API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(4.0));

enum {
    kCSIdentityUnknownAuthorityErr = -1,
    kCSIdentityAuthorityNotAccessibleErr = -2,
    kCSIdentityPermissionErr = -3,
    kCSIdentityDeletedErr = -4,
    kCSIdentityInvalidFullNameErr = -5,
    kCSIdentityDuplicateFullNameErr = -6,
    kCSIdentityInvalidPosixNameErr = -7,
    kCSIdentityDuplicatePosixNameErr = -8
};

#ifdef __cplusplus
}
#endif
