#pragma once
#include <os/availability.h>
#include <Network/connection.h>
#include <Network/error.h>
#include <Network/group_descriptor.h>
#include <Network/parameters.h>
#ifdef __OBJC__

@protocol OS_nw_connection_group <NSObject>
@end

typedef NSObject<OS_nw_connection_group> *nw_connection_group_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_connection_group;
typedef struct nw_connection_group *nw_connection_group_t;
#endif

typedef enum {
    nw_connection_group_state_invalid = 0,
    nw_connection_group_state_waiting = 1,
    nw_connection_group_state_ready = 2,
    nw_connection_group_state_failed = 3,
    nw_connection_group_state_cancelled = 4
} nw_connection_group_state_t;
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_connection_group_t _Nonnull nw_connection_group_create(nw_group_descriptor_t _Nonnull group_descriptor, nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_group_descriptor_t _Nonnull nw_connection_group_copy_descriptor(nw_connection_group_t _Nonnull group);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_parameters_t _Nonnull nw_connection_group_copy_parameters(nw_connection_group_t _Nonnull group);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_set_queue(nw_connection_group_t _Nonnull group, dispatch_queue_t _Nonnull queue);
typedef void (^nw_connection_group_state_changed_handler_t)(nw_connection_group_state_t, nw_error_t _Nullable);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_set_state_changed_handler(nw_connection_group_t _Nonnull group, nw_connection_group_state_changed_handler_t _Nullable state_changed_handler);
#ifdef __OBJC__
typedef void (^nw_connection_group_receive_handler_t)(dispatch_data_t _Nullable __strong, nw_content_context_t _Nonnull __strong, bool);
#else
typedef void (^nw_connection_group_receive_handler_t)(dispatch_data_t _Nullable, nw_content_context_t _Nonnull, bool);
#endif
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_set_receive_handler(nw_connection_group_t _Nonnull group, uint32_t maximum_message_size, bool reject_oversized_messages, nw_connection_group_receive_handler_t _Nullable receive_handler);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_start(nw_connection_group_t _Nonnull group);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_cancel(nw_connection_group_t _Nonnull group);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_endpoint_t _Nullable nw_connection_group_copy_remote_endpoint_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_endpoint_t _Nullable nw_connection_group_copy_local_endpoint_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_path_t _Nullable nw_connection_group_copy_path_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_protocol_metadata_t _Nullable nw_connection_group_copy_protocol_metadata_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context, nw_protocol_definition_t _Nonnull definition);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_connection_t _Nullable nw_connection_group_extract_connection_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_connection_group_reply(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull inbound_message, nw_content_context_t _Nonnull outbound_message, dispatch_data_t _Nullable content);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_connection_t _Nullable nw_connection_group_extract_connection(nw_connection_group_t _Nonnull group, nw_endpoint_t _Nullable endpoint, nw_protocol_options_t _Nullable protocol_options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) bool nw_connection_group_reinsert_extracted_connection(nw_connection_group_t _Nonnull group, nw_connection_t _Nonnull connection);
typedef void (^nw_connection_group_send_completion_t)(nw_error_t _Nullable);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_async(none))) void nw_connection_group_send_message(nw_connection_group_t _Nonnull group, dispatch_data_t _Nullable content, nw_endpoint_t _Nullable endpoint, nw_content_context_t _Nonnull context, nw_connection_group_send_completion_t _Nonnull completion);
typedef void (^nw_connection_group_new_connection_handler_t)(nw_connection_t _Nonnull);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_connection_group_set_new_connection_handler(nw_connection_group_t _Nonnull group, nw_connection_group_new_connection_handler_t _Nullable new_connection_handler);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_protocol_metadata_t _Nullable nw_connection_group_copy_protocol_metadata(nw_connection_group_t _Nonnull group, nw_protocol_definition_t _Nonnull definition);

#ifdef __cplusplus
}
#endif
