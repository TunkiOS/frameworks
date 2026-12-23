#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <Network/resolver_config.h>
#include <Network/proxy_config.h>
#include <stdbool.h>
#include <stdint.h>
#ifdef __OBJC__

@protocol OS_nw_privacy_context <NSObject>
@end

/// Rules for names and proxies, which some connections of a program share.
typedef NSObject<OS_nw_privacy_context> *nw_privacy_context_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_privacy_context;
/// Rules for names and proxies, which some connections of a program share.
typedef struct nw_privacy_context *nw_privacy_context_t;
#endif
/// Makes a context. The description is for logs.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_privacy_context_t _Nonnull nw_privacy_context_create(const char * _Nonnull description);
/// The context behind `NW_DEFAULT_PRIVACY_CONTEXT`.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) extern const nw_privacy_context_t _Nonnull _nw_privacy_context_default_context;
/// The privacy context of what has no other.
#define NW_DEFAULT_PRIVACY_CONTEXT (_nw_privacy_context_default_context)
/// Forgets what is kept for the context, such as answers of DNS.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_privacy_context_flush_cache(nw_privacy_context_t _Nonnull privacy_context);
/// Stops the system from writing logs about the context's connections.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_privacy_context_disable_logging(nw_privacy_context_t _Nonnull privacy_context);
/// Says whether names are only looked up in secret, and with which server if the system has none.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_privacy_context_require_encrypted_name_resolution(nw_privacy_context_t _Nonnull privacy_context, bool require_encrypted_name_resolution, nw_resolver_config_t _Nullable fallback_resolver_config);
/// Adds a proxy for the context's connections.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_privacy_context_add_proxy(nw_privacy_context_t _Nonnull privacy_context, nw_proxy_config_t _Nonnull proxy_config);
/// Takes away all proxies of the context.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_privacy_context_clear_proxies(nw_privacy_context_t _Nonnull privacy_context);

#ifdef __cplusplus
}
#endif
