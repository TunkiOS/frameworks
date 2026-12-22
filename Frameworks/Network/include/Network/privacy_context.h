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

typedef NSObject<OS_nw_privacy_context> *nw_privacy_context_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_privacy_context;
typedef struct nw_privacy_context *nw_privacy_context_t;
#endif
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_privacy_context_t _Nonnull nw_privacy_context_create(const char * _Nonnull description);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) extern const nw_privacy_context_t _Nonnull _nw_privacy_context_default_context;
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_privacy_context_flush_cache(nw_privacy_context_t _Nonnull privacy_context);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_privacy_context_disable_logging(nw_privacy_context_t _Nonnull privacy_context);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_privacy_context_require_encrypted_name_resolution(nw_privacy_context_t _Nonnull privacy_context, bool require_encrypted_name_resolution, nw_resolver_config_t _Nullable fallback_resolver_config);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_privacy_context_add_proxy(nw_privacy_context_t _Nonnull privacy_context, nw_proxy_config_t _Nonnull proxy_config);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_privacy_context_clear_proxies(nw_privacy_context_t _Nonnull privacy_context);

#ifdef __cplusplus
}
#endif
