#pragma once
#include <os/availability.h>
#include <Network/endpoint.h>
#include <Network/parameters.h>
#include <Network/path.h>
#include <Network/content_context.h>
#include <Network/error.h>
#ifdef __OBJC__

@protocol OS_nw_connection <NSObject>
@end

/// A connection with an endpoint, which sends and receives data.
typedef NSObject<OS_nw_connection> *nw_connection_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_connection;
/// A connection with an endpoint, which sends and receives data.
typedef struct nw_connection *nw_connection_t;
#endif

/// How far a connection is.
typedef enum {
    /// It hasn't started.
    nw_connection_state_invalid = 0,
    /// There is no way to the endpoint now. The connection can be started again.
    nw_connection_state_waiting = 1,
    /// It is being made.
    nw_connection_state_preparing = 2,
    /// It is there, and data can go over it.
    nw_connection_state_ready = 3,
    /// It is broken, and can't be used any more.
    nw_connection_state_failed = 4,
    /// It was cancelled, and its blocks aren't called again.
    nw_connection_state_cancelled = 5
} nw_connection_state_t;
/// Makes a connection to an endpoint. It begins with `nw_connection_start`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_connection_t _Nonnull nw_connection_create(nw_endpoint_t _Nonnull endpoint, nw_parameters_t _Nonnull parameters);
/// The endpoint that the connection was made for.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nonnull nw_connection_copy_endpoint(nw_connection_t _Nonnull connection);
/// A copy of the parameters that the connection was made with.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_t _Nonnull nw_connection_copy_parameters(nw_connection_t _Nonnull connection);
/// A block that gets the new state, with an error if there is one.
typedef void (^nw_connection_state_changed_handler_t)(nw_connection_state_t, nw_error_t _Nullable);
/// Sets the block that hears of the connection's states.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_set_state_changed_handler(nw_connection_t _Nonnull connection, nw_connection_state_changed_handler_t _Nullable handler);
/// A block that hears whether something is so now.
typedef void (^nw_connection_boolean_event_handler_t)(bool);
/// Sets the block that hears whether data can get through now.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_set_viability_changed_handler(nw_connection_t _Nonnull connection, nw_connection_boolean_event_handler_t _Nullable handler);
/// Sets the block that hears whether a new connection would have a better way.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_set_better_path_available_handler(nw_connection_t _Nonnull connection, nw_connection_boolean_event_handler_t _Nullable handler);
/// A block that gets the new path.
typedef void (^nw_connection_path_event_handler_t)(nw_path_t _Nonnull);
/// Sets the block that hears of the paths that the connection takes.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_set_path_changed_handler(nw_connection_t _Nonnull connection, nw_connection_path_event_handler_t _Nullable handler);
/// Sets the queue for the connection's blocks. That comes before the start.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_set_queue(nw_connection_t _Nonnull connection, dispatch_queue_t _Nonnull queue);
/// Begins to connect.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_start(nw_connection_t _Nonnull connection);
/// Tries again to connect, if the connection waits.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_restart(nw_connection_t _Nonnull connection);
/// Ends the connection in an orderly way. What the program has sent already is still delivered.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_cancel(nw_connection_t _Nonnull connection);
/// Ends the connection at once, without a word to the other side.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_force_cancel(nw_connection_t _Nonnull connection);
/// Gives up the address that is in use, or being tried.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_cancel_current_endpoint(nw_connection_t _Nonnull connection);
#ifdef __OBJC__
/// A block that gets data, its context, whether the message (or the stream) is complete with it, and an error if there is one.
typedef void (^nw_connection_receive_completion_t)(dispatch_data_t _Nullable __strong, nw_content_context_t _Nullable __strong, bool, nw_error_t _Nullable);
#else
/// A block that gets data, its context, whether the message (or the stream) is complete with it, and an error if there is one.
typedef void (^nw_connection_receive_completion_t)(dispatch_data_t _Nullable, nw_content_context_t _Nullable, bool, nw_error_t _Nullable);
#endif
/// Receives data once there are as many bytes as the least length says, or the message ends. It is never more than the greatest length.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_receive(nw_connection_t _Nonnull connection, uint32_t minimum_incomplete_length, uint32_t maximum_length, nw_connection_receive_completion_t _Nonnull completion);
/// Receives one whole message. Of a stream that is everything up to its end.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_receive_message(nw_connection_t _Nonnull connection, nw_connection_receive_completion_t _Nonnull completion);
/// A block that is called when data was taken for sending, or couldn't be sent.
typedef void (^nw_connection_send_completion_t)(nw_error_t _Nullable);
/// The block behind `NW_CONNECTION_SEND_IDEMPOTENT_CONTENT`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_connection_send_completion_t _Nonnull _nw_connection_send_idempotent_content;
/// In place of a completion block: nobody wants to know, and the content may be sent early, and more than once.
#define NW_CONNECTION_SEND_IDEMPOTENT_CONTENT (_nw_connection_send_idempotent_content)
/// The context behind `NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_content_context_t _Nonnull _nw_content_context_default_message;
/// The context of a message that has nothing special about it.
#define NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT (_nw_content_context_default_message)
/// The context behind `NW_CONNECTION_FINAL_MESSAGE_CONTEXT`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_content_context_t _Nonnull _nw_content_context_final_send;
/// The context of the last message: nothing is sent after it.
#define NW_CONNECTION_FINAL_MESSAGE_CONTEXT (_nw_content_context_final_send)
/// The context behind `NW_CONNECTION_DEFAULT_STREAM_CONTEXT`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_content_context_t _Nonnull _nw_content_context_default_stream;
/// The context of a stream, which ends with its last content.
#define NW_CONNECTION_DEFAULT_STREAM_CONTEXT (_nw_content_context_default_stream)
/// Sends data that belongs to a context. A message can be sent in parts, of which the last is complete.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_async(none))) void nw_connection_send(nw_connection_t _Nonnull connection, dispatch_data_t _Nullable content, nw_content_context_t _Nonnull context, bool is_complete, nw_connection_send_completion_t _Nonnull completion);
/// Runs a block whose sends and receives belong together.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_batch(nw_connection_t _Nonnull connection, __attribute__((noescape)) dispatch_block_t _Nonnull batch_block);
/// A text about the connection, for logs. The caller frees it.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) char * _Nonnull nw_connection_copy_description(nw_connection_t _Nonnull connection);
/// The path that the connection takes, if it has one.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_path_t _Nullable nw_connection_copy_current_path(nw_connection_t _Nonnull connection);
/// What one of the connection's protocols knows of the connection.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_metadata_t _Nullable nw_connection_copy_protocol_metadata(nw_connection_t _Nonnull connection, nw_protocol_definition_t _Nonnull definition);
/// The most bytes that a single datagram can have on this connection.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint32_t nw_connection_get_maximum_datagram_size(nw_connection_t _Nonnull connection);

#ifdef __cplusplus
}
#endif
