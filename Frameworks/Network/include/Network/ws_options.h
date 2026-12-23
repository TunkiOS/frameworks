#pragma once
#include <os/availability.h>
#include <Network/error.h>
#include <Network/protocol_options.h>

/// The kinds of messages.
typedef enum {
    /// None.
    nw_ws_opcode_invalid = -1,
    /// The next part of a message.
    nw_ws_opcode_cont = 0,
    /// Text in UTF-8.
    nw_ws_opcode_text = 1,
    /// Any bytes.
    nw_ws_opcode_binary = 2,
    /// The end of the connection, with a reason.
    nw_ws_opcode_close = 8,
    /// A question whether the other side is there.
    nw_ws_opcode_ping = 9,
    /// The answer to that.
    nw_ws_opcode_pong = 10
} nw_ws_opcode_t;

/// The reasons for the end of a connection, by RFC 6455.
typedef enum {
    /// Everything is done.
    nw_ws_close_code_normal_closure = 1000,
    /// A side goes away, such as a server that stops.
    nw_ws_close_code_going_away = 1001,
    /// The other side broke the protocol.
    nw_ws_close_code_protocol_error = 1002,
    /// A message was of a kind that isn't understood.
    nw_ws_close_code_unsupported_data = 1003,
    /// The other side gave no reason. It is never sent.
    nw_ws_close_code_no_status_received = 1005,
    /// The connection ended without a message to say so. It is never sent.
    nw_ws_close_code_abnormal_closure = 1006,
    /// A message wasn't what its kind says, such as text that isn't UTF-8.
    nw_ws_close_code_invalid_frame_payload_data = 1007,
    /// A message isn't allowed.
    nw_ws_close_code_policy_violation = 1008,
    /// A message was too long.
    nw_ws_close_code_message_too_big = 1009,
    /// The server didn't agree to an extension that the client needs.
    nw_ws_close_code_mandatory_extension = 1010,
    /// Something went wrong in the server.
    nw_ws_close_code_internal_server_error = 1011,
    /// TLS failed. It is never sent.
    nw_ws_close_code_tls_handshake = 1015
} nw_ws_close_code_t;

/// The versions of the protocol.
typedef enum {
    /// None.
    nw_ws_version_invalid = 0,
    /// That of RFC 6455.
    nw_ws_version_13 = 1
} nw_ws_version_t;

#ifdef __cplusplus
extern "C" {
#endif

/// The definition of WebSocket.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_protocol_definition_t _Nonnull nw_protocol_copy_ws_definition(void);
/// Makes options of WebSocket.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_protocol_options_t _Nonnull nw_ws_create_options(nw_ws_version_t version);
/// Adds a field to the request, or to the server's answer.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_add_additional_header(nw_protocol_options_t _Nonnull options, const char * _Nonnull name, const char * _Nonnull value);
/// Adds a protocol that the client can speak over WebSocket.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_add_subprotocol(nw_protocol_options_t _Nonnull options, const char * _Nonnull subprotocol);
/// Says whether pings are answered without the program.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_set_auto_reply_ping(nw_protocol_options_t _Nonnull options, bool auto_reply_ping);
/// Says whether the connection begins without the request and answer of HTTP.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_set_skip_handshake(nw_protocol_options_t _Nonnull options, bool skip_handshake);
/// Sets the most bytes that a received message can have. 0 is for any number.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_set_maximum_message_size(nw_protocol_options_t _Nonnull options, size_t maximum_message_size);
/// Whether metadata is WebSocket's.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_protocol_metadata_is_ws(nw_protocol_metadata_t _Nonnull metadata);
/// Makes metadata for a message of a kind.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_protocol_metadata_t _Nonnull nw_ws_create_metadata(nw_ws_opcode_t opcode);
/// The kind of the message.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_ws_opcode_t nw_ws_metadata_get_opcode(nw_protocol_metadata_t _Nonnull metadata);
/// Sets the reason for the end of the connection.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_metadata_set_close_code(nw_protocol_metadata_t _Nonnull metadata, nw_ws_close_code_t close_code);
/// The reason for the end of the connection.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_ws_close_code_t nw_ws_metadata_get_close_code(nw_protocol_metadata_t _Nonnull metadata);
/// A block that is called when a ping was answered, or with an error if it won't be.
typedef void (^nw_ws_pong_handler_t)(nw_error_t _Nullable);
/// Sets the block that hears of the answer to a ping.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_metadata_set_pong_handler(nw_protocol_metadata_t _Nonnull metadata, dispatch_queue_t _Nonnull client_queue, nw_ws_pong_handler_t _Nonnull pong_handler);
#ifdef __OBJC__

@protocol OS_nw_ws_request <NSObject>
@end

/// What a client asked of a server.
typedef NSObject<OS_nw_ws_request> *nw_ws_request_t __attribute__((objc_independent_class));
#else
struct nw_ws_request;
/// What a client asked of a server.
typedef struct nw_ws_request *nw_ws_request_t;
#endif
/// A block that gets the name of a protocol, and says whether it wants the next.
typedef bool (^nw_ws_subprotocol_enumerator_t)(const char * _Nonnull);
/// Gives each protocol that the client can speak. Returns `false` if the block wanted no more.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_ws_request_enumerate_subprotocols(nw_ws_request_t _Nonnull request, __attribute__((noescape)) nw_ws_subprotocol_enumerator_t _Nonnull enumerator);
/// A block that gets the name and the value of a field, and says whether it wants the next.
typedef bool (^nw_ws_additional_header_enumerator_t)(const char * _Nonnull, const char * _Nonnull);
/// Gives each other field of the client's request. Returns `false` if the block wanted no more.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_ws_request_enumerate_additional_headers(nw_ws_request_t _Nonnull request, __attribute__((noescape)) nw_ws_additional_header_enumerator_t _Nonnull enumerator);
#ifdef __OBJC__

@protocol OS_nw_ws_response <NSObject>
@end

/// What a server answers to that.
typedef NSObject<OS_nw_ws_response> *nw_ws_response_t __attribute__((objc_independent_class));
#else
struct nw_ws_response;
/// What a server answers to that.
typedef struct nw_ws_response *nw_ws_response_t;
#endif

/// Whether a server wants a client.
typedef enum {
    /// There is no answer.
    nw_ws_response_status_invalid = 0,
    /// It does.
    nw_ws_response_status_accept = 1,
    /// It doesn't.
    nw_ws_response_status_reject = 2
} nw_ws_response_status_t;
/// Makes an answer, with the protocol that the server chose of the client's.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_ws_response_t _Nonnull nw_ws_response_create(nw_ws_response_status_t status, const char * _Nullable selected_subprotocol);
/// Whether the server wants the client.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_ws_response_status_t nw_ws_response_get_status(nw_ws_response_t _Nullable response);
/// The protocol that the server chose, or `NULL`.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) const char * _Nullable nw_ws_response_get_selected_subprotocol(nw_ws_response_t _Nonnull response);
/// Adds a field to the answer.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_response_add_additional_header(nw_ws_response_t _Nonnull response, const char * _Nonnull name, const char * _Nonnull value);
/// What the server answered when the connection was made.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_ws_response_t _Nonnull nw_ws_metadata_copy_server_response(nw_protocol_metadata_t _Nonnull metadata);
/// Gives each other field of the answer. Returns `false` if the block wanted no more.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_ws_response_enumerate_additional_headers(nw_ws_response_t _Nonnull response, __attribute__((noescape)) nw_ws_additional_header_enumerator_t _Nonnull enumerator);
/// A block that gets a client's request, and returns the answer to it.
typedef nw_ws_response_t _Nonnull (^nw_ws_client_request_handler_t)(nw_ws_request_t _Nonnull);
/// Sets the block that answers clients.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ws_options_set_client_request_handler(nw_protocol_options_t _Nonnull options, dispatch_queue_t _Nonnull client_queue, nw_ws_client_request_handler_t _Nonnull handler);

#ifdef __cplusplus
}
#endif
