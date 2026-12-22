#pragma once
#include <os/availability.h>
#include <Network/error.h>
#include <Network/parameters.h>
#ifdef __OBJC__

@protocol OS_nw_ethernet_channel <NSObject>
@end

typedef NSObject<OS_nw_ethernet_channel> *nw_ethernet_channel_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_ethernet_channel;
typedef struct nw_ethernet_channel *nw_ethernet_channel_t;
#endif

typedef enum {
    nw_ethernet_channel_state_invalid = 0,
    nw_ethernet_channel_state_waiting = 1,
    nw_ethernet_channel_state_preparing = 2,
    nw_ethernet_channel_state_ready = 3,
    nw_ethernet_channel_state_failed = 4,
    nw_ethernet_channel_state_cancelled = 5
} nw_ethernet_channel_state_t API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) nw_ethernet_channel_t _Nonnull nw_ethernet_channel_create(uint16_t ether_type, nw_interface_t _Nonnull interface);
API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos) nw_ethernet_channel_t _Nonnull nw_ethernet_channel_create_with_parameters(uint16_t ether_type, nw_interface_t _Nonnull interface, nw_parameters_t _Nonnull parameters);
typedef void (^nw_ethernet_channel_state_changed_handler_t)(nw_ethernet_channel_state_t, nw_error_t _Nullable) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) void nw_ethernet_channel_set_state_changed_handler(nw_ethernet_channel_t _Nonnull ethernet_channel, nw_ethernet_channel_state_changed_handler_t _Nullable handler);
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) void nw_ethernet_channel_set_queue(nw_ethernet_channel_t _Nonnull ethernet_channel, dispatch_queue_t _Nonnull queue);
API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos) uint32_t nw_ethernet_channel_get_maximum_payload_size(nw_ethernet_channel_t _Nonnull ethernet_channel);
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) void nw_ethernet_channel_start(nw_ethernet_channel_t _Nonnull ethernet_channel);
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) void nw_ethernet_channel_cancel(nw_ethernet_channel_t _Nonnull ethernet_channel);
typedef unsigned char nw_ethernet_address_t[6] API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
#ifdef __OBJC__
typedef void (^nw_ethernet_channel_receive_handler_t)(dispatch_data_t _Nonnull __strong, uint16_t, unsigned char * _Nonnull, unsigned char * _Nonnull) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
#else
typedef void (^nw_ethernet_channel_receive_handler_t)(dispatch_data_t _Nonnull, uint16_t, unsigned char * _Nonnull, unsigned char * _Nonnull) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
#endif
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) void nw_ethernet_channel_set_receive_handler(nw_ethernet_channel_t _Nonnull ethernet_channel, nw_ethernet_channel_receive_handler_t _Nullable handler);
typedef void (^nw_ethernet_channel_send_completion_t)(nw_error_t _Nullable) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_async(none))) void nw_ethernet_channel_send(nw_ethernet_channel_t _Nonnull ethernet_channel, dispatch_data_t _Nonnull content, uint16_t vlan_tag, nw_ethernet_address_t _Nonnull remote_address, nw_ethernet_channel_send_completion_t _Nonnull completion);

#ifdef __cplusplus
}
#endif
