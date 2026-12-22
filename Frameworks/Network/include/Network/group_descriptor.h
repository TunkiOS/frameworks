#pragma once
#include <os/availability.h>
#include <Network/endpoint.h>
#ifdef __OBJC__

@protocol OS_nw_group_descriptor <NSObject>
@end

typedef NSObject<OS_nw_group_descriptor> *nw_group_descriptor_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_group_descriptor;
typedef struct nw_group_descriptor *nw_group_descriptor_t;
#endif
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_group_descriptor_t _Nonnull nw_group_descriptor_create_multiplex(nw_endpoint_t _Nonnull remote_endpoint);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_group_descriptor_t _Nonnull nw_group_descriptor_create_multicast(nw_endpoint_t _Nonnull multicast_group);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) bool nw_group_descriptor_add_endpoint(nw_group_descriptor_t _Nonnull descriptor, nw_endpoint_t _Nonnull endpoint);
typedef bool (^nw_group_descriptor_enumerate_endpoints_block_t)(nw_endpoint_t _Nonnull);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_group_descriptor_enumerate_endpoints(nw_group_descriptor_t _Nonnull descriptor, __attribute__((noescape)) nw_group_descriptor_enumerate_endpoints_block_t _Nonnull enumerate_block);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_multicast_group_descriptor_set_specific_source(nw_group_descriptor_t _Nonnull multicast_descriptor, nw_endpoint_t _Nonnull source);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_multicast_group_descriptor_set_disable_unicast_traffic(nw_group_descriptor_t _Nonnull multicast_descriptor, bool disable_unicast_traffic);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) bool nw_multicast_group_descriptor_get_disable_unicast_traffic(nw_group_descriptor_t _Nonnull multicast_descriptor);

#ifdef __cplusplus
}
#endif
