#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <dns_sd.h>
#include <CoreFoundation/CoreFoundation.h>
#ifdef __OBJC__

@protocol OS_nw_error <NSObject>
@end

/// What went wrong: a number, and what kind of number it is.
typedef NSObject<OS_nw_error> *nw_error_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_error;
/// What went wrong: a number, and what kind of number it is.
typedef struct nw_error *nw_error_t;
#endif

/// The kinds of error numbers.
typedef enum {
    /// None.
    nw_error_domain_invalid = 0,
    /// Those of `errno`.
    nw_error_domain_posix = 1,
    /// Those of DNS service discovery.
    nw_error_domain_dns = 2,
    /// Those of Security, for TLS.
    nw_error_domain_tls = 3,
    /// Those of Wi-Fi Aware.
    nw_error_domain_wifi_aware API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) = 4
} nw_error_domain_t;
/// The kind of the error's number.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_error_domain_t nw_error_get_error_domain(nw_error_t _Nonnull error);
/// The number of the error.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) int nw_error_get_error_code(nw_error_t _Nonnull error);
/// The domain of a `CFErrorRef` with a number of `errno`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const CFStringRef _Nonnull kNWErrorDomainPOSIX;
/// The domain of a `CFErrorRef` with a number of DNS service discovery.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const CFStringRef _Nonnull kNWErrorDomainDNS;
/// The domain of a `CFErrorRef` with a number of Security, for TLS.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const CFStringRef _Nonnull kNWErrorDomainTLS;
/// The domain of a `CFErrorRef` with a number of Wi-Fi Aware.
API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) extern const CFStringRef _Nonnull kNWErrorDomainWiFiAware;
/// The error as a `CFErrorRef`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) CFErrorRef _Nonnull nw_error_copy_cf_error(nw_error_t _Nonnull error);

#ifdef __cplusplus
}
#endif
