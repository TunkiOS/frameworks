#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <Network/endpoint.h>
#include <Network/parameters.h>
#include <dispatch/dispatch.h>
#ifdef __OBJC__

@protocol OS_nw_framer <NSObject>
@end

/// A protocol of the program's own at work in a connection.
typedef NSObject<OS_nw_framer> *nw_framer_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_framer;
/// A protocol of the program's own at work in a connection.
typedef struct nw_framer *nw_framer_t;
#endif
/// A message of such a protocol, with values that the program gives it.
typedef nw_protocol_metadata_t nw_framer_message_t;
/// Makes a message to send with the protocol.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_framer_message_t _Nonnull nw_framer_protocol_create_message(nw_protocol_definition_t _Nonnull definition);
/// Whether metadata is a message of a protocol of the program's own.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_protocol_metadata_is_framer_message(nw_protocol_metadata_t _Nonnull metadata);
/// Makes a message to deliver, inside the protocol.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_framer_message_t _Nonnull nw_framer_message_create(nw_framer_t _Nonnull framer);
/// A block that gets a value which a message doesn't need any more.
typedef void (^nw_framer_message_dispose_value_t)(void * _Nonnull);
/// Gives a message a value under a key. The block gets rid of it later.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_message_set_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key, void * _Nullable value, nw_framer_message_dispose_value_t _Nullable dispose_value);
/// Calls a block with the value under a key, or `NULL`, and returns what it says.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_message_access_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key, __attribute__((noescape)) bool (^ _Nonnull access_value)(const void * _Nullable));
#ifdef __OBJC__
/// Gives a message an object under a key.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_message_set_object_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key, id _Nullable value);
/// The object under a key of a message, or `nil`.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) id _Nullable nw_framer_message_copy_object_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key);
#endif

/// What the block that starts a protocol says.
typedef enum {
    /// The protocol is ready.
    nw_framer_start_result_ready = 1,
    /// The protocol has something to do first, and calls `nw_framer_mark_ready` then.
    nw_framer_start_result_will_mark_ready = 2
} nw_framer_start_result_t;
/// A block that sets up the protocol for one connection.
typedef nw_framer_start_result_t (^nw_framer_start_handler_t)(nw_framer_t _Nonnull);

#define NW_FRAMER_CREATE_FLAGS_DEFAULT 0x00

/// Defines a protocol. The block is called for each connection that uses it.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_protocol_definition_t _Nonnull nw_framer_create_definition(const char * _Nonnull identifier, uint32_t flags, nw_framer_start_handler_t _Nonnull start_handler);
/// Makes options of the protocol, to put into the protocols of a connection.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_protocol_options_t _Nonnull nw_framer_create_options(nw_protocol_definition_t _Nonnull framer_definition);
#ifdef __OBJC__
/// Gives the options an object under a key.
API_AVAILABLE(macos(12.3), ios(15.4), watchos(8.4), tvos(15.4)) void nw_framer_options_set_object_value(nw_protocol_options_t _Nonnull options, const char * _Nonnull key, id _Nullable value);
/// The object under a key of the options, or `nil`.
API_AVAILABLE(macos(12.3), ios(15.4), watchos(8.4), tvos(15.4)) id _Nullable nw_framer_options_copy_object_value(nw_protocol_options_t _Nonnull options, const char * _Nonnull key);
#endif
/// A block that takes received bytes, and says how many it needs before it is called again.
typedef size_t (^nw_framer_input_handler_t)(nw_framer_t _Nonnull);
/// Sets the block that is called when bytes have come.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_set_input_handler(nw_framer_t _Nonnull framer, nw_framer_input_handler_t _Nonnull input_handler);
#ifdef __OBJC__
/// A block that gets a message to send, the length of the data, and whether the message is complete with it.
typedef void (^nw_framer_output_handler_t)(nw_framer_t _Nonnull __strong, nw_framer_message_t _Nonnull __strong, size_t, bool);
#else
/// A block that gets a message to send, the length of the data, and whether the message is complete with it.
typedef void (^nw_framer_output_handler_t)(nw_framer_t _Nonnull, nw_framer_message_t _Nonnull, size_t, bool);
#endif
/// Sets the block that is called when the program sends.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_set_output_handler(nw_framer_t _Nonnull framer, nw_framer_output_handler_t _Nonnull output_handler);
/// A block that is called at a time that the protocol asked for.
typedef void (^nw_framer_wakeup_handler_t)(nw_framer_t _Nonnull);
/// Sets the block for `nw_framer_schedule_wakeup`.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_set_wakeup_handler(nw_framer_t _Nonnull framer, nw_framer_wakeup_handler_t _Nonnull wakeup_handler);
/// A block that is called when the connection ends, and says whether the protocol is done.
typedef bool (^nw_framer_stop_handler_t)(nw_framer_t _Nonnull);
/// Sets the block that is called when the connection ends.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_set_stop_handler(nw_framer_t _Nonnull framer, nw_framer_stop_handler_t _Nonnull stop_handler);
/// A block that is called when the protocol isn't used any more.
typedef void (^nw_framer_cleanup_handler_t)(nw_framer_t _Nonnull);
/// Sets the block that is called last of all.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_set_cleanup_handler(nw_framer_t _Nonnull framer, nw_framer_cleanup_handler_t _Nonnull cleanup_handler);
/// Says that the protocol is ready, so that the connection can be.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_mark_ready(nw_framer_t _Nonnull framer);
/// Puts another protocol on top of this one, before it is ready. Returns whether that was possible.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_prepend_application_protocol(nw_framer_t _Nonnull framer, nw_protocol_options_t _Nonnull protocol_options);
/// Says that the protocol can't go on, for a reason of `errno`.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_mark_failed_with_error(nw_framer_t _Nonnull framer, int error_code);
/// A block that gets bytes, how many they are, and whether the message is complete with them. It returns how many of them are done with.
typedef size_t (^nw_framer_parse_completion_t)(uint8_t * _Nullable, size_t, bool);
/// Lets a block look at received bytes. Returns `false` if there are fewer than the least length. With a buffer, the bytes are copied there.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_parse_input(nw_framer_t _Nonnull framer, size_t minimum_incomplete_length, size_t maximum_length, uint8_t * _Nullable temp_buffer, __attribute__((noescape)) nw_framer_parse_completion_t _Nonnull parse);
/// Delivers bytes of the caller's as part of a message.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_deliver_input(nw_framer_t _Nonnull framer, const uint8_t * _Nonnull input_buffer, size_t input_length, nw_framer_message_t _Nonnull message, bool is_complete);
/// Delivers the next received bytes as part of a message, also those that are still to come. Returns whether they were all there.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_deliver_input_no_copy(nw_framer_t _Nonnull framer, size_t input_length, nw_framer_message_t _Nonnull message, bool is_complete);
/// Delivers everything that is received from now on as it is.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_pass_through_input(nw_framer_t _Nonnull framer);
/// Lets a block look at the bytes to send. Returns `false` if there are fewer than the least length. With a buffer, the bytes are copied there.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_parse_output(nw_framer_t _Nonnull framer, size_t minimum_incomplete_length, size_t maximum_length, uint8_t * _Nullable temp_buffer, __attribute__((noescape)) nw_framer_parse_completion_t _Nonnull parse);
/// Sends bytes of the caller's.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_write_output(nw_framer_t _Nonnull framer, const uint8_t * _Nonnull output_buffer, size_t output_length);
/// Sends data of the caller's.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_write_output_data(nw_framer_t _Nonnull framer, dispatch_data_t _Nonnull output_data);
/// Sends the next bytes of the message as they are. Returns `false` if there are fewer.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_framer_write_output_no_copy(nw_framer_t _Nonnull framer, size_t output_length);
/// Sends everything that the program sends from now on as it is.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_pass_through_output(nw_framer_t _Nonnull framer);

#define NW_FRAMER_WAKEUP_TIME_FOREVER (~0ull)

/// Asks for the wakeup block to be called after some time. A new time takes the place of the old one.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_schedule_wakeup(nw_framer_t _Nonnull framer, uint64_t milliseconds);
/// A block that does something for the protocol.
typedef void (^nw_framer_block_t)(void);
/// Runs a block where the protocol's other blocks run.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_framer_async(nw_framer_t _Nonnull framer, nw_framer_block_t _Nonnull async_block);
/// The other end of the connection.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_endpoint_t _Nonnull nw_framer_copy_remote_endpoint(nw_framer_t _Nonnull framer);
/// This end of the connection.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_endpoint_t _Nonnull nw_framer_copy_local_endpoint(nw_framer_t _Nonnull framer);
/// A copy of the connection's parameters.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_parameters_t _Nonnull nw_framer_copy_parameters(nw_framer_t _Nonnull framer);
/// The options of the protocol in this connection.
API_AVAILABLE(macos(12.3), ios(15.4), watchos(8.4), tvos(15.4)) nw_protocol_options_t _Nonnull nw_framer_copy_options(nw_framer_t _Nonnull framer);

#ifdef __cplusplus
}
#endif
