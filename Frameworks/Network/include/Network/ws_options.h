#pragma once
#include <os/availability.h>
#include <Network/error.h>
#include <Network/protocol_options.h>

typedef enum {
    nw_ws_opcode_invalid = -1,
    nw_ws_opcode_cont = 0,
    nw_ws_opcode_text = 1,
    nw_ws_opcode_binary = 2,
    nw_ws_opcode_close = 8,
    nw_ws_opcode_ping = 9,
    nw_ws_opcode_pong = 10
} nw_ws_opcode_t;

typedef enum {
    nw_ws_close_code_normal_closure = 1000,
    nw_ws_close_code_going_away = 1001,
    nw_ws_close_code_protocol_error = 1002,
    nw_ws_close_code_unsupported_data = 1003,
    nw_ws_close_code_no_status_received = 1005,
    nw_ws_close_code_abnormal_closure = 1006,
    nw_ws_close_code_invalid_frame_payload_data = 1007,
    nw_ws_close_code_policy_violation = 1008,
    nw_ws_close_code_message_too_big = 1009,
    nw_ws_close_code_mandatory_extension = 1010,
    nw_ws_close_code_internal_server_error = 1011,
    nw_ws_close_code_tls_handshake = 1015
} nw_ws_close_code_t;

typedef enum {
    nw_ws_version_invalid = 0,
    nw_ws_version_13 = 1
} nw_ws_version_t;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_protocol_definition_t _Nonnull nw_protocol_copy_ws_definition(void);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_protocol_options_t _Nonnull nw_ws_create_options(nw_ws_version_t version);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_add_additional_header(nw_protocol_options_t _Nonnull options, const char * _Nonnull name, const char * _Nonnull value);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_add_subprotocol(nw_protocol_options_t _Nonnull options, const char * _Nonnull subprotocol);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_set_auto_reply_ping(nw_protocol_options_t _Nonnull options, bool auto_reply_ping);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_set_skip_handshake(nw_protocol_options_t _Nonnull options, bool skip_handshake);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_set_maximum_message_size(nw_protocol_options_t _Nonnull options, size_t maximum_message_size);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_protocol_metadata_is_ws(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_protocol_metadata_t _Nonnull nw_ws_create_metadata(nw_ws_opcode_t opcode);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_ws_opcode_t nw_ws_metadata_get_opcode(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_metadata_set_close_code(nw_protocol_metadata_t _Nonnull metadata, nw_ws_close_code_t close_code);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_ws_close_code_t nw_ws_metadata_get_close_code(nw_protocol_metadata_t _Nonnull metadata);
typedef void (^nw_ws_pong_handler_t)(nw_error_t _Nullable);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_metadata_set_pong_handler(nw_protocol_metadata_t _Nonnull metadata, dispatch_queue_t _Nonnull client_queue, nw_ws_pong_handler_t _Nonnull pong_handler);
#ifdef __OBJC__

@protocol OS_nw_ws_request <NSObject>
@end

typedef NSObject<OS_nw_ws_request> *nw_ws_request_t __attribute__((objc_independent_class));
#else
struct nw_ws_request;
typedef struct nw_ws_request *nw_ws_request_t;
#endif
typedef bool (^nw_ws_subprotocol_enumerator_t)(const char * _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_ws_request_enumerate_subprotocols(nw_ws_request_t _Nonnull request, __attribute__((noescape)) nw_ws_subprotocol_enumerator_t _Nonnull enumerator);
typedef bool (^nw_ws_additional_header_enumerator_t)(const char * _Nonnull, const char * _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_ws_request_enumerate_additional_headers(nw_ws_request_t _Nonnull request, __attribute__((noescape)) nw_ws_additional_header_enumerator_t _Nonnull enumerator);
#ifdef __OBJC__

@protocol OS_nw_ws_response <NSObject>
@end

typedef NSObject<OS_nw_ws_response> *nw_ws_response_t __attribute__((objc_independent_class));
#else
struct nw_ws_response;
typedef struct nw_ws_response *nw_ws_response_t;
#endif

typedef enum {
    nw_ws_response_status_invalid = 0,
    nw_ws_response_status_accept = 1,
    nw_ws_response_status_reject = 2
} nw_ws_response_status_t;
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_ws_response_t _Nonnull nw_ws_response_create(nw_ws_response_status_t status, const char * _Nullable selected_subprotocol);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_ws_response_status_t nw_ws_response_get_status(nw_ws_response_t _Nullable response);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) const char * _Nullable nw_ws_response_get_selected_subprotocol(nw_ws_response_t _Nonnull response);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_response_add_additional_header(nw_ws_response_t _Nonnull response, const char * _Nonnull name, const char * _Nonnull value);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_ws_response_t _Nonnull nw_ws_metadata_copy_server_response(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_ws_response_enumerate_additional_headers(nw_ws_response_t _Nonnull response, __attribute__((noescape)) nw_ws_additional_header_enumerator_t _Nonnull enumerator);
typedef nw_ws_response_t _Nonnull (^nw_ws_client_request_handler_t)(nw_ws_request_t _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_set_client_request_handler(nw_protocol_options_t _Nonnull options, dispatch_queue_t _Nonnull client_queue, nw_ws_client_request_handler_t _Nonnull handler);

#ifdef __cplusplus
}
#endif
