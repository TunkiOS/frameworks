#pragma once
#include <os/availability.h>
#include <Network/endpoint.h>
#ifdef __OBJC__

@protocol OS_nw_group_descriptor <NSObject>
@end

/// A description of who belongs to a group.
typedef NSObject<OS_nw_group_descriptor> *nw_group_descriptor_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_group_descriptor;
/// A description of who belongs to a group.
typedef struct nw_group_descriptor *nw_group_descriptor_t;
#endif
/// Describes the streams of one connection with an endpoint.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_group_descriptor_t _Nonnull nw_group_descriptor_create_multiplex(nw_endpoint_t _Nonnull remote_endpoint);
/// Describes everyone at a multicast address.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_group_descriptor_t _Nonnull nw_group_descriptor_create_multicast(nw_endpoint_t _Nonnull multicast_group);
/// Adds another multicast address. Returns `false` if it can't be in the group.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) bool nw_group_descriptor_add_endpoint(nw_group_descriptor_t _Nonnull descriptor, nw_endpoint_t _Nonnull endpoint);
/// A block that gets an endpoint, and says whether it wants the next.
typedef bool (^nw_group_descriptor_enumerate_endpoints_block_t)(nw_endpoint_t _Nonnull);
/// Gives each endpoint of the group.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_group_descriptor_enumerate_endpoints(nw_group_descriptor_t _Nonnull descriptor, __attribute__((noescape)) nw_group_descriptor_enumerate_endpoints_block_t _Nonnull enumerate_block);
/// Sets the only sender whose messages are wanted.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_multicast_group_descriptor_set_specific_source(nw_group_descriptor_t _Nonnull multicast_descriptor, nw_endpoint_t _Nonnull source);
/// Says whether only messages to the group are wanted, and not those to this machine alone.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_multicast_group_descriptor_set_disable_unicast_traffic(nw_group_descriptor_t _Nonnull multicast_descriptor, bool disable_unicast_traffic);
/// Whether only messages to the group are wanted.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) bool nw_multicast_group_descriptor_get_disable_unicast_traffic(nw_group_descriptor_t _Nonnull multicast_descriptor);

#ifdef __cplusplus
}
#endif
