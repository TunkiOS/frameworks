#pragma once
#include <os/availability.h>
#include <Network/connection.h>
#include <Network/error.h>
#include <Network/group_descriptor.h>
#include <Network/parameters.h>
#ifdef __OBJC__

@protocol OS_nw_connection_group <NSObject>
@end

/// A group of connections, or everyone at some multicast addresses.
typedef NSObject<OS_nw_connection_group> *nw_connection_group_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_connection_group;
/// A group of connections, or everyone at some multicast addresses.
typedef struct nw_connection_group *nw_connection_group_t;
#endif

/// How far a group is.
typedef enum {
    /// It hasn't started.
    nw_connection_group_state_invalid = 0,
    /// It waits for a network.
    nw_connection_group_state_waiting = 1,
    /// It can send and receive.
    nw_connection_group_state_ready = 2,
    /// It can't go on.
    nw_connection_group_state_failed = 3,
    /// It was cancelled, and its blocks aren't called again.
    nw_connection_group_state_cancelled = 4
} nw_connection_group_state_t;
/// Makes a group. The parameters have to have a protocol that fits: UDP for multicast.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_connection_group_t _Nonnull nw_connection_group_create(nw_group_descriptor_t _Nonnull group_descriptor, nw_parameters_t _Nonnull parameters);
/// A copy of the description that the group was made with.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_group_descriptor_t _Nonnull nw_connection_group_copy_descriptor(nw_connection_group_t _Nonnull group);
/// A copy of the parameters that the group was made with.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_parameters_t _Nonnull nw_connection_group_copy_parameters(nw_connection_group_t _Nonnull group);
/// Sets the queue for the group's blocks. That comes before the start.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_set_queue(nw_connection_group_t _Nonnull group, dispatch_queue_t _Nonnull queue);
/// A block that gets the new state, with an error if there is one.
typedef void (^nw_connection_group_state_changed_handler_t)(nw_connection_group_state_t, nw_error_t _Nullable);
/// Sets the block that hears of the group's states.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_set_state_changed_handler(nw_connection_group_t _Nonnull group, nw_connection_group_state_changed_handler_t _Nullable state_changed_handler);
#ifdef __OBJC__
/// A block that gets data, its context, and whether that is the whole message.
typedef void (^nw_connection_group_receive_handler_t)(dispatch_data_t _Nullable __strong, nw_content_context_t _Nonnull __strong, bool);
#else
/// A block that gets data, its context, and whether that is the whole message.
typedef void (^nw_connection_group_receive_handler_t)(dispatch_data_t _Nullable, nw_content_context_t _Nonnull, bool);
#endif
/// Sets the block that gets messages, and what happens to longer ones: they are dropped, or cut.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_set_receive_handler(nw_connection_group_t _Nonnull group, uint32_t maximum_message_size, bool reject_oversized_messages, nw_connection_group_receive_handler_t _Nullable receive_handler);
/// Joins the group.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_start(nw_connection_group_t _Nonnull group);
/// Leaves the group, for good.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_cancel(nw_connection_group_t _Nonnull group);
/// Where a message came from.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_endpoint_t _Nullable nw_connection_group_copy_remote_endpoint_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context);
/// Where a message arrived.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_endpoint_t _Nullable nw_connection_group_copy_local_endpoint_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context);
/// The path that a message took.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_path_t _Nullable nw_connection_group_copy_path_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context);
/// What one of the protocols knows of a message.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_protocol_metadata_t _Nullable nw_connection_group_copy_protocol_metadata_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context, nw_protocol_definition_t _Nonnull definition);
/// Makes a connection with the sender of a message.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_connection_t _Nullable nw_connection_group_extract_connection_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context);
/// Sends data to the sender of a message.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_reply(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull inbound_message, nw_content_context_t _Nonnull outbound_message, dispatch_data_t _Nullable content);
/// Makes a connection with one endpoint of the group, or a new stream of it.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_connection_t _Nullable nw_connection_group_extract_connection(nw_connection_group_t _Nonnull group, nw_endpoint_t _Nullable endpoint, nw_protocol_options_t _Nullable protocol_options);
/// Gives a connection that was taken out back to the group.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) bool nw_connection_group_reinsert_extracted_connection(nw_connection_group_t _Nonnull group, nw_connection_t _Nonnull connection);
/// A block that is called when data was taken for sending, or couldn't be sent.
typedef void (^nw_connection_group_send_completion_t)(nw_error_t _Nullable);
/// Sends a message to an endpoint, or to the whole group.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_async(none))) void nw_connection_group_send_message(nw_connection_group_t _Nonnull group, dispatch_data_t _Nullable content, nw_endpoint_t _Nullable endpoint, nw_content_context_t _Nonnull context, nw_connection_group_send_completion_t _Nonnull completion);
/// A block that gets a new connection.
typedef void (^nw_connection_group_new_connection_handler_t)(nw_connection_t _Nonnull);
/// Sets the block that gets connections that the other side begins.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_connection_group_set_new_connection_handler(nw_connection_group_t _Nonnull group, nw_connection_group_new_connection_handler_t _Nullable new_connection_handler);
/// What one of the protocols knows of the group.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_protocol_metadata_t _Nullable nw_connection_group_copy_protocol_metadata(nw_connection_group_t _Nonnull group, nw_protocol_definition_t _Nonnull definition);

#ifdef __cplusplus
}
#endif
