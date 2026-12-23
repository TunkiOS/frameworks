#pragma once
#include <os/availability.h>
#include <Network/endpoint.h>
#include <Network/interface.h>
#include <Network/nw_object.h>
#include <stdbool.h>
#ifdef __OBJC__

@protocol OS_nw_path <NSObject>
@end

/// What is known of the network, for a connection or for the machine.
typedef NSObject<OS_nw_path> *nw_path_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_path;
/// What is known of the network, for a connection or for the machine.
typedef struct nw_path *nw_path_t;
#endif

/// Whether there is a way.
typedef enum {
    /// That isn't known.
    nw_path_status_invalid = 0,
    /// There is one.
    nw_path_status_satisfied = 1,
    /// There is none.
    nw_path_status_unsatisfied = 2,
    /// There is none now, but a connection could bring one about.
    nw_path_status_satisfiable = 3
} nw_path_status_t;
/// Whether there is a way.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_path_status_t nw_path_get_status(nw_path_t _Nonnull path);

/// Why there is no way.
typedef enum {
    /// There is no network, or the reason isn't known.
    nw_path_unsatisfied_reason_not_available = 0,
    /// The user doesn't let the program use the mobile network.
    nw_path_unsatisfied_reason_cellular_denied = 1,
    /// The user doesn't let the program use Wi-Fi.
    nw_path_unsatisfied_reason_wifi_denied = 2,
    /// The user doesn't let the program use the local network.
    nw_path_unsatisfied_reason_local_network_denied = 3,
    /// The VPN that is needed isn't on.
    nw_path_unsatisfied_reason_vpn_inactive API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) = 4
} nw_path_unsatisfied_reason_t;
/// Why there is no way.
API_AVAILABLE(macos(11.0), ios(14.2), watchos(7.1), tvos(14.2)) nw_path_unsatisfied_reason_t nw_path_get_unsatisfied_reason(nw_path_t _Nonnull path);
/// A block that gets an interface, and says whether it wants the next.
typedef bool (^nw_path_enumerate_interfaces_block_t)(nw_interface_t _Nonnull);
/// Gives each interface that can be used, the best first.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_enumerate_interfaces(nw_path_t _Nonnull path, __attribute__((noescape)) nw_path_enumerate_interfaces_block_t _Nonnull enumerate_block);
/// Whether two paths say the same.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_is_equal(nw_path_t _Nonnull path, nw_path_t _Nonnull other_path);
/// Whether the network costs money.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_is_expensive(nw_path_t _Nonnull path);
/// Whether the user wants to save data on the network.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_path_is_constrained(nw_path_t _Nonnull path);
/// Whether the network is very narrow, such as that of a satellite.
API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) bool nw_path_is_ultra_constrained(nw_path_t _Nonnull path);
/// Whether there is a way for IPv4.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_has_ipv4(nw_path_t _Nonnull path);
/// Whether there is a way for IPv6.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_has_ipv6(nw_path_t _Nonnull path);
/// Whether there is a DNS server.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_has_dns(nw_path_t _Nonnull path);
/// Whether an interface of a kind can be used.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_path_uses_interface_type(nw_path_t _Nonnull path, nw_interface_type_t interface_type);
/// The local end of the connection that has the path, or `nil`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nullable nw_path_copy_effective_local_endpoint(nw_path_t _Nonnull path);
/// The other end of the connection that has the path, or `nil`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nullable nw_path_copy_effective_remote_endpoint(nw_path_t _Nonnull path);
/// A block that gets a router, and says whether it wants the next.
typedef bool (^nw_path_enumerate_gateways_block_t)(nw_endpoint_t _Nonnull);
/// Gives each router that leads out of the network.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_path_enumerate_gateways(nw_path_t _Nonnull path, __attribute__((noescape)) nw_path_enumerate_gateways_block_t _Nonnull enumerate_block);

/// How good a link is.
typedef enum : uint8_t {
    /// That isn't known.
    nw_link_quality_unknown = 0,
    /// Bad: hardly anything gets through.
    nw_link_quality_minimal = 10,
    /// So-so: large data can take long.
    nw_link_quality_moderate = 20,
    /// Good.
    nw_link_quality_good = 30
} nw_link_quality_t;
/// How good the link is.
API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) nw_link_quality_t nw_path_get_link_quality(nw_path_t _Nonnull path);

#ifdef __cplusplus
}
#endif
