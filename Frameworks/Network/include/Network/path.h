#pragma once
#include <os/availability.h>
#include <Network/endpoint.h>
#include <Network/interface.h>
#include <Network/nw_object.h>
#include <stdbool.h>
#ifdef __OBJC__

@protocol OS_nw_path <NSObject>
@end

typedef NSObject<OS_nw_path> *nw_path_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_path;
typedef struct nw_path *nw_path_t;
#endif

typedef enum {
    nw_path_status_invalid = 0,
    nw_path_status_satisfied = 1,
    nw_path_status_unsatisfied = 2,
    nw_path_status_satisfiable = 3
} nw_path_status_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_path_status_t nw_path_get_status(nw_path_t _Nonnull path);

typedef enum {
    nw_path_unsatisfied_reason_not_available = 0,
    nw_path_unsatisfied_reason_cellular_denied = 1,
    nw_path_unsatisfied_reason_wifi_denied = 2,
    nw_path_unsatisfied_reason_local_network_denied = 3,
    nw_path_unsatisfied_reason_vpn_inactive API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) = 4
} nw_path_unsatisfied_reason_t;
API_AVAILABLE(macos(11.0), ios(14.2), watchos(7.1), tvos(14.2)) nw_path_unsatisfied_reason_t nw_path_get_unsatisfied_reason(nw_path_t _Nonnull path);
typedef bool (^nw_path_enumerate_interfaces_block_t)(nw_interface_t _Nonnull);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_enumerate_interfaces(nw_path_t _Nonnull path, __attribute__((noescape)) nw_path_enumerate_interfaces_block_t _Nonnull enumerate_block);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_is_equal(nw_path_t _Nonnull path, nw_path_t _Nonnull other_path);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_is_expensive(nw_path_t _Nonnull path);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_path_is_constrained(nw_path_t _Nonnull path);
API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) bool nw_path_is_ultra_constrained(nw_path_t _Nonnull path);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_has_ipv4(nw_path_t _Nonnull path);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_has_ipv6(nw_path_t _Nonnull path);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_has_dns(nw_path_t _Nonnull path);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_uses_interface_type(nw_path_t _Nonnull path, nw_interface_type_t interface_type);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nullable nw_path_copy_effective_local_endpoint(nw_path_t _Nonnull path);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nullable nw_path_copy_effective_remote_endpoint(nw_path_t _Nonnull path);
typedef bool (^nw_path_enumerate_gateways_block_t)(nw_endpoint_t _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_path_enumerate_gateways(nw_path_t _Nonnull path, __attribute__((noescape)) nw_path_enumerate_gateways_block_t _Nonnull enumerate_block);

typedef enum : uint8_t {
    nw_link_quality_unknown = 0,
    nw_link_quality_minimal = 10,
    nw_link_quality_moderate = 20,
    nw_link_quality_good = 30
} nw_link_quality_t;
API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) nw_link_quality_t nw_path_get_link_quality(nw_path_t _Nonnull path);

#ifdef __cplusplus
}
#endif
