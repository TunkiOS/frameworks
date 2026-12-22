#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <Network/nw_object.h>
#include <dispatch/dispatch.h>
#ifdef __OBJC__

@protocol OS_nw_content_context <NSObject>
@end

typedef NSObject<OS_nw_content_context> *nw_content_context_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_content_context;
typedef struct nw_content_context *nw_content_context_t;
#endif
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_content_context_t _Nonnull nw_content_context_create(const char * _Nonnull context_identifier);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_content_context_get_identifier(nw_content_context_t _Nonnull context);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_content_context_get_is_final(nw_content_context_t _Nonnull context);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_set_is_final(nw_content_context_t _Nonnull context, bool is_final);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint64_t nw_content_context_get_expiration_milliseconds(nw_content_context_t _Nonnull context);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_set_expiration_milliseconds(nw_content_context_t _Nonnull context, uint64_t expiration_milliseconds);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) double nw_content_context_get_relative_priority(nw_content_context_t _Nonnull context);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_set_relative_priority(nw_content_context_t _Nonnull context, double relative_priority);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_set_antecedent(nw_content_context_t _Nonnull context, nw_content_context_t _Nullable antecedent_context);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_content_context_t _Nullable nw_content_context_copy_antecedent(nw_content_context_t _Nonnull context);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_set_metadata_for_protocol(nw_content_context_t _Nonnull context, nw_protocol_metadata_t _Nonnull protocol_metadata);
#ifdef __OBJC__
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_metadata_t nw_content_context_copy_protocol_metadata(nw_content_context_t _Nonnull context, nw_protocol_definition_t _Nonnull protocol);
#else
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_metadata_t _Nullable nw_content_context_copy_protocol_metadata(nw_content_context_t _Nonnull context, nw_protocol_definition_t _Nonnull protocol);
#endif
#ifdef __OBJC__
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_foreach_protocol_metadata(nw_content_context_t _Nonnull context, void (^ _Nonnull foreach_block)(nw_protocol_definition_t _Nonnull __strong, nw_protocol_metadata_t _Nonnull));
#else
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_content_context_foreach_protocol_metadata(nw_content_context_t _Nonnull context, void (^ _Nonnull foreach_block)(nw_protocol_definition_t _Nonnull, nw_protocol_metadata_t _Nonnull));
#endif

#ifdef __cplusplus
}
#endif
