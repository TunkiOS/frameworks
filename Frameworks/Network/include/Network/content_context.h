#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <Network/nw_object.h>
#include <dispatch/dispatch.h>
#ifdef __OBJC__

@protocol OS_nw_content_context <NSObject>
@end

/// What a piece of data belongs to: a message, or a stream, and what the protocols know of it.
typedef NSObject<OS_nw_content_context> *nw_content_context_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_content_context;
/// What a piece of data belongs to: a message, or a stream, and what the protocols know of it.
typedef struct nw_content_context *nw_content_context_t;
#endif
/// Makes a context for one message. The identifier is for the program and for logs.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_content_context_t _Nonnull nw_content_context_create(const char * _Nonnull context_identifier);
/// The identifier of the context.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_content_context_get_identifier(nw_content_context_t _Nonnull context);
/// Whether nothing follows this context in its direction.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_content_context_get_is_final(nw_content_context_t _Nonnull context);
/// Says whether nothing follows this context in its direction.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_set_is_final(nw_content_context_t _Nonnull context, bool is_final);
/// How long the data is worth sending. 0 is for ever.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint64_t nw_content_context_get_expiration_milliseconds(nw_content_context_t _Nonnull context);
/// Sets how long the data is worth sending. 0 is for ever.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_set_expiration_milliseconds(nw_content_context_t _Nonnull context, uint64_t expiration_milliseconds);
/// How important the data is, from 0 to 1.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) double nw_content_context_get_relative_priority(nw_content_context_t _Nonnull context);
/// Sets how important the data is. A number outside 0 to 1 changes nothing.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_set_relative_priority(nw_content_context_t _Nonnull context, double relative_priority);
/// Sets the context whose data has to be sent before this one's.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_set_antecedent(nw_content_context_t _Nonnull context, nw_content_context_t _Nullable antecedent_context);
/// The context whose data has to be sent before this one's.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_content_context_t _Nullable nw_content_context_copy_antecedent(nw_content_context_t _Nonnull context);
/// Sets what a protocol should know of the message. It takes the place of what the same protocol had.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_set_metadata_for_protocol(nw_content_context_t _Nonnull context, nw_protocol_metadata_t _Nonnull protocol_metadata);
#ifdef __OBJC__
/// What a protocol knows of the message, or `nil`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_metadata_t _Nullable nw_content_context_copy_protocol_metadata(nw_content_context_t _Nonnull context, nw_protocol_definition_t _Nonnull protocol);
#else
/// What a protocol knows of the message, or `nil`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_metadata_t _Nullable nw_content_context_copy_protocol_metadata(nw_content_context_t _Nonnull context, nw_protocol_definition_t _Nonnull protocol);
#endif
#ifdef __OBJC__
/// Gives each protocol that knows something of the message, with that.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_foreach_protocol_metadata(nw_content_context_t _Nonnull context, void (^ _Nonnull foreach_block)(nw_protocol_definition_t _Nonnull __strong, nw_protocol_metadata_t _Nonnull));
#else
/// Gives each protocol that knows something of the message, with that.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_foreach_protocol_metadata(nw_content_context_t _Nonnull context, void (^ _Nonnull foreach_block)(nw_protocol_definition_t _Nonnull, nw_protocol_metadata_t _Nonnull));
#endif

#ifdef __cplusplus
}
#endif
