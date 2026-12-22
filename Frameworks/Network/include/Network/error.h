#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <dns_sd.h>
#include <CoreFoundation/CoreFoundation.h>
#ifdef __OBJC__

@protocol OS_nw_error <NSObject>
@end

typedef NSObject<OS_nw_error> *nw_error_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_error;
typedef struct nw_error *nw_error_t;
#endif

typedef enum {
    nw_error_domain_invalid = 0,
    nw_error_domain_posix = 1,
    nw_error_domain_dns = 2,
    nw_error_domain_tls = 3,
    nw_error_domain_wifi_aware API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) = 4
} nw_error_domain_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_error_domain_t nw_error_get_error_domain(nw_error_t _Nonnull error);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) int nw_error_get_error_code(nw_error_t _Nonnull error);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const CFStringRef _Nonnull kNWErrorDomainPOSIX;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const CFStringRef _Nonnull kNWErrorDomainDNS;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const CFStringRef _Nonnull kNWErrorDomainTLS;
API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) extern const CFStringRef _Nonnull kNWErrorDomainWiFiAware;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) CFErrorRef _Nonnull nw_error_copy_cf_error(nw_error_t _Nonnull error);

#ifdef __cplusplus
}
#endif
