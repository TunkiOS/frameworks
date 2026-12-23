#pragma once
#include <os/availability.h>
#include <Network/error.h>
#include <Network/parameters.h>
#ifdef __OBJC__

@protocol OS_nw_ethernet_channel <NSObject>
@end

/// Sends and receives Ethernet frames of one type on one interface. Only privileged programs can.
typedef NSObject<OS_nw_ethernet_channel> *nw_ethernet_channel_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_ethernet_channel;
/// Sends and receives Ethernet frames of one type on one interface. Only privileged programs can.
typedef struct nw_ethernet_channel *nw_ethernet_channel_t;
#endif

/// How far a channel is.
typedef enum {
    /// It hasn't started.
    nw_ethernet_channel_state_invalid = 0,
    /// It waits for the interface.
    nw_ethernet_channel_state_waiting = 1,
    /// It is being opened.
    nw_ethernet_channel_state_preparing = 2,
    /// It can send and receive.
    nw_ethernet_channel_state_ready = 3,
    /// It can't go on.
    nw_ethernet_channel_state_failed = 4,
    /// It was cancelled, and its blocks aren't called again.
    nw_ethernet_channel_state_cancelled = 5
} nw_ethernet_channel_state_t API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
/// Makes a channel for the frames of a type on an interface.
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) nw_ethernet_channel_t _Nonnull nw_ethernet_channel_create(uint16_t ether_type, nw_interface_t _Nonnull interface);
/// Makes a channel for the frames of a type on an interface, with parameters.
API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos) nw_ethernet_channel_t _Nonnull nw_ethernet_channel_create_with_parameters(uint16_t ether_type, nw_interface_t _Nonnull interface, nw_parameters_t _Nonnull parameters);
/// A block that gets the new state, with an error if there is one.
typedef void (^nw_ethernet_channel_state_changed_handler_t)(nw_ethernet_channel_state_t, nw_error_t _Nullable) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
/// Sets the block that hears of the channel's states.
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) void nw_ethernet_channel_set_state_changed_handler(nw_ethernet_channel_t _Nonnull ethernet_channel, nw_ethernet_channel_state_changed_handler_t _Nullable handler);
/// Sets the queue for the channel's blocks. That comes before the start.
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) void nw_ethernet_channel_set_queue(nw_ethernet_channel_t _Nonnull ethernet_channel, dispatch_queue_t _Nonnull queue);
/// The most bytes that a frame can carry.
API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos) uint32_t nw_ethernet_channel_get_maximum_payload_size(nw_ethernet_channel_t _Nonnull ethernet_channel);
/// Opens the channel.
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) void nw_ethernet_channel_start(nw_ethernet_channel_t _Nonnull ethernet_channel);
/// Closes the channel, for good.
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) void nw_ethernet_channel_cancel(nw_ethernet_channel_t _Nonnull ethernet_channel);
/// The address of an Ethernet interface.
typedef unsigned char nw_ethernet_address_t[6] API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
#ifdef __OBJC__
/// A block that gets what a frame carries, its VLAN tag (0 for none), and the addresses it was sent to and from.
typedef void (^nw_ethernet_channel_receive_handler_t)(dispatch_data_t _Nonnull __strong, uint16_t, unsigned char * _Nonnull, unsigned char * _Nonnull) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
#else
/// A block that gets what a frame carries, its VLAN tag (0 for none), and the addresses it was sent to and from.
typedef void (^nw_ethernet_channel_receive_handler_t)(dispatch_data_t _Nonnull, uint16_t, unsigned char * _Nonnull, unsigned char * _Nonnull) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
#endif
/// Sets the block that gets the frames.
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) void nw_ethernet_channel_set_receive_handler(nw_ethernet_channel_t _Nonnull ethernet_channel, nw_ethernet_channel_receive_handler_t _Nullable handler);
/// A block that is called when a frame was sent, or couldn't be.
typedef void (^nw_ethernet_channel_send_completion_t)(nw_error_t _Nullable) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
/// Sends a frame to an address, with a VLAN tag if that isn't 0.
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_async(none))) void nw_ethernet_channel_send(nw_ethernet_channel_t _Nonnull ethernet_channel, dispatch_data_t _Nonnull content, uint16_t vlan_tag, nw_ethernet_address_t _Nonnull remote_address, nw_ethernet_channel_send_completion_t _Nonnull completion);

#ifdef __cplusplus
}
#endif
