#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __CSIdentityAuthority;
typedef struct __CSIdentityAuthority *CSIdentityAuthorityRef;
extern CFTypeID CSIdentityAuthorityGetTypeID(void) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern CSIdentityAuthorityRef CSGetDefaultIdentityAuthority(void) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CSIdentityAuthorityRef CSGetLocalIdentityAuthority(void) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CSIdentityAuthorityRef CSGetManagedIdentityAuthority(void) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef CSIdentityAuthorityCopyLocalizedName(CSIdentityAuthorityRef authority) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));

#ifdef __cplusplus
}
#endif
