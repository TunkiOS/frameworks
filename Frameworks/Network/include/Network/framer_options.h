#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <Network/endpoint.h>
#include <Network/parameters.h>
#include <dispatch/dispatch.h>
#ifdef __OBJC__

@protocol OS_nw_framer <NSObject>
@end

typedef NSObject<OS_nw_framer> *nw_framer_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_framer;
typedef struct nw_framer *nw_framer_t;
#endif
typedef nw_protocol_metadata_t nw_framer_message_t;
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_framer_message_t _Nonnull nw_framer_protocol_create_message(nw_protocol_definition_t _Nonnull definition);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_protocol_metadata_is_framer_message(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_framer_message_t _Nonnull nw_framer_message_create(nw_framer_t _Nonnull framer);
typedef void (^nw_framer_message_dispose_value_t)(void * _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_message_set_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key, void * _Nullable value, nw_framer_message_dispose_value_t _Nullable dispose_value);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_message_access_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key, __attribute__((noescape)) bool (^ _Nonnull access_value)(const void * _Nullable));
#ifdef __OBJC__
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_message_set_object_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key, id _Nullable value);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) id _Nullable nw_framer_message_copy_object_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key);
#endif

typedef enum {
    nw_framer_start_result_ready = 1,
    nw_framer_start_result_will_mark_ready = 2
} nw_framer_start_result_t;
typedef nw_framer_start_result_t (^nw_framer_start_handler_t)(nw_framer_t _Nonnull);

#define NW_FRAMER_CREATE_FLAGS_DEFAULT 0x00

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_protocol_definition_t _Nonnull nw_framer_create_definition(const char * _Nonnull identifier, uint32_t flags, nw_framer_start_handler_t _Nonnull start_handler);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_protocol_options_t _Nonnull nw_framer_create_options(nw_protocol_definition_t _Nonnull framer_definition);
#ifdef __OBJC__
API_AVAILABLE(macos(12.3), ios(15.4), watchos(8.4), tvos(15.4)) void nw_framer_options_set_object_value(nw_protocol_options_t _Nonnull options, const char * _Nonnull key, id _Nullable value);
API_AVAILABLE(macos(12.3), ios(15.4), watchos(8.4), tvos(15.4)) id _Nullable nw_framer_options_copy_object_value(nw_protocol_options_t _Nonnull options, const char * _Nonnull key);
#endif
typedef size_t (^nw_framer_input_handler_t)(nw_framer_t _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_set_input_handler(nw_framer_t _Nonnull framer, nw_framer_input_handler_t _Nonnull input_handler);
#ifdef __OBJC__
typedef void (^nw_framer_output_handler_t)(nw_framer_t _Nonnull __strong, nw_framer_message_t _Nonnull __strong, size_t, bool);
#else
typedef void (^nw_framer_output_handler_t)(nw_framer_t _Nonnull, nw_framer_message_t _Nonnull, size_t, bool);
#endif
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_set_output_handler(nw_framer_t _Nonnull framer, nw_framer_output_handler_t _Nonnull output_handler);
typedef void (^nw_framer_wakeup_handler_t)(nw_framer_t _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_set_wakeup_handler(nw_framer_t _Nonnull framer, nw_framer_wakeup_handler_t _Nonnull wakeup_handler);
typedef bool (^nw_framer_stop_handler_t)(nw_framer_t _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_set_stop_handler(nw_framer_t _Nonnull framer, nw_framer_stop_handler_t _Nonnull stop_handler);
typedef void (^nw_framer_cleanup_handler_t)(nw_framer_t _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_set_cleanup_handler(nw_framer_t _Nonnull framer, nw_framer_cleanup_handler_t _Nonnull cleanup_handler);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_mark_ready(nw_framer_t _Nonnull framer);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_prepend_application_protocol(nw_framer_t _Nonnull framer, nw_protocol_options_t _Nonnull protocol_options);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_mark_failed_with_error(nw_framer_t _Nonnull framer, int error_code);
typedef size_t (^nw_framer_parse_completion_t)(uint8_t * _Nullable, size_t, bool);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_parse_input(nw_framer_t _Nonnull framer, size_t minimum_incomplete_length, size_t maximum_length, uint8_t * _Nullable temp_buffer, __attribute__((noescape)) nw_framer_parse_completion_t _Nonnull parse);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_deliver_input(nw_framer_t _Nonnull framer, const uint8_t * _Nonnull input_buffer, size_t input_length, nw_framer_message_t _Nonnull message, bool is_complete);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_deliver_input_no_copy(nw_framer_t _Nonnull framer, size_t input_length, nw_framer_message_t _Nonnull message, bool is_complete);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_pass_through_input(nw_framer_t _Nonnull framer);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_parse_output(nw_framer_t _Nonnull framer, size_t minimum_incomplete_length, size_t maximum_length, uint8_t * _Nullable temp_buffer, __attribute__((noescape)) nw_framer_parse_completion_t _Nonnull parse);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_write_output(nw_framer_t _Nonnull framer, const uint8_t * _Nonnull output_buffer, size_t output_length);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_write_output_data(nw_framer_t _Nonnull framer, dispatch_data_t _Nonnull output_data);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_write_output_no_copy(nw_framer_t _Nonnull framer, size_t output_length);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_pass_through_output(nw_framer_t _Nonnull framer);

#define NW_FRAMER_WAKEUP_TIME_FOREVER (~0ull)

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_schedule_wakeup(nw_framer_t _Nonnull framer, uint64_t milliseconds);
typedef void (^nw_framer_block_t)(void);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_async(nw_framer_t _Nonnull framer, nw_framer_block_t _Nonnull async_block);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_endpoint_t _Nonnull nw_framer_copy_remote_endpoint(nw_framer_t _Nonnull framer);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_endpoint_t _Nonnull nw_framer_copy_local_endpoint(nw_framer_t _Nonnull framer);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_parameters_t _Nonnull nw_framer_copy_parameters(nw_framer_t _Nonnull framer);
API_AVAILABLE(macos(12.3), ios(15.4), watchos(8.4), tvos(15.4)) nw_protocol_options_t _Nonnull nw_framer_copy_options(nw_framer_t _Nonnull framer);

#ifdef __cplusplus
}
#endif
