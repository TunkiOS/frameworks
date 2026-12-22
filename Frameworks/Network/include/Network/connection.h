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

typedef NSObject<OS_nw_connection> *nw_connection_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_connection;
typedef struct nw_connection *nw_connection_t;
#endif

typedef enum {
    nw_connection_state_invalid = 0,
    nw_connection_state_waiting = 1,
    nw_connection_state_preparing = 2,
    nw_connection_state_ready = 3,
    nw_connection_state_failed = 4,
    nw_connection_state_cancelled = 5
} nw_connection_state_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_connection_t _Nonnull nw_connection_create(nw_endpoint_t _Nonnull endpoint, nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nonnull nw_connection_copy_endpoint(nw_connection_t _Nonnull connection);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_t _Nonnull nw_connection_copy_parameters(nw_connection_t _Nonnull connection);
typedef void (^nw_connection_state_changed_handler_t)(nw_connection_state_t, nw_error_t _Nullable);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_set_state_changed_handler(nw_connection_t _Nonnull connection, nw_connection_state_changed_handler_t _Nullable handler);
typedef void (^nw_connection_boolean_event_handler_t)(bool);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_set_viability_changed_handler(nw_connection_t _Nonnull connection, nw_connection_boolean_event_handler_t _Nullable handler);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_set_better_path_available_handler(nw_connection_t _Nonnull connection, nw_connection_boolean_event_handler_t _Nullable handler);
typedef void (^nw_connection_path_event_handler_t)(nw_path_t _Nonnull);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_set_path_changed_handler(nw_connection_t _Nonnull connection, nw_connection_path_event_handler_t _Nullable handler);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_set_queue(nw_connection_t _Nonnull connection, dispatch_queue_t _Nonnull queue);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_start(nw_connection_t _Nonnull connection);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_restart(nw_connection_t _Nonnull connection);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_cancel(nw_connection_t _Nonnull connection);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_force_cancel(nw_connection_t _Nonnull connection);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_cancel_current_endpoint(nw_connection_t _Nonnull connection);
#ifdef __OBJC__
typedef void (^nw_connection_receive_completion_t)(dispatch_data_t _Nullable __strong, nw_content_context_t _Nullable __strong, bool, nw_error_t _Nullable);
#else
typedef void (^nw_connection_receive_completion_t)(dispatch_data_t _Nullable, nw_content_context_t _Nullable, bool, nw_error_t _Nullable);
#endif
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_receive(nw_connection_t _Nonnull connection, uint32_t minimum_incomplete_length, uint32_t maximum_length, nw_connection_receive_completion_t _Nonnull completion);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_receive_message(nw_connection_t _Nonnull connection, nw_connection_receive_completion_t _Nonnull completion);
typedef void (^nw_connection_send_completion_t)(nw_error_t _Nullable);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_connection_send_completion_t _Nonnull _nw_connection_send_idempotent_content;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_content_context_t _Nonnull _nw_content_context_default_message;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_content_context_t _Nonnull _nw_content_context_final_send;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_content_context_t _Nonnull _nw_content_context_default_stream;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_async(none))) void nw_connection_send(nw_connection_t _Nonnull connection, dispatch_data_t _Nullable content, nw_content_context_t _Nonnull context, bool is_complete, nw_connection_send_completion_t _Nonnull completion);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_connection_batch(nw_connection_t _Nonnull connection, __attribute__((noescape)) dispatch_block_t _Nonnull batch_block);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) char * _Nonnull nw_connection_copy_description(nw_connection_t _Nonnull connection);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_path_t _Nullable nw_connection_copy_current_path(nw_connection_t _Nonnull connection);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_metadata_t _Nullable nw_connection_copy_protocol_metadata(nw_connection_t _Nonnull connection, nw_protocol_definition_t _Nonnull definition);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint32_t nw_connection_get_maximum_datagram_size(nw_connection_t _Nonnull connection);

#ifdef __cplusplus
}
#endif
