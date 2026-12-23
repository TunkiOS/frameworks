#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <Network/endpoint.h>
#ifdef __OBJC__

@protocol OS_nw_resolver_config <NSObject>
@end

/// A server that looks up names in secret.
typedef NSObject<OS_nw_resolver_config> *nw_resolver_config_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_resolver_config;
/// A server that looks up names in secret.
typedef struct nw_resolver_config *nw_resolver_config_t;
#endif
/// Makes one for DNS over HTTPS, from its URL.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_resolver_config_t _Nonnull nw_resolver_config_create_https(nw_endpoint_t _Nonnull url_endpoint);
/// Makes one for DNS over TLS, from its host.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_resolver_config_t _Nonnull nw_resolver_config_create_tls(nw_endpoint_t _Nonnull server_endpoint);
/// Adds an address of the server, so that its own name needn't be looked up.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_resolver_config_add_server_address(nw_resolver_config_t _Nonnull config, nw_endpoint_t _Nonnull server_address);

#ifdef __cplusplus
}
#endif
