#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <Network/endpoint.h>
#include <Network/protocol_options.h>
#ifdef __OBJC__

@protocol OS_nw_proxy_config <NSObject>
@end

/// A proxy, and what it is used for.
typedef NSObject<OS_nw_proxy_config> *nw_proxy_config_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_proxy_config;
/// A proxy, and what it is used for.
typedef struct nw_proxy_config *nw_proxy_config_t;
#else

@protocol OS_nw_relay_hop <NSObject>
@end

/// A relay: a server that carries connections in secret.
typedef NSObject<OS_nw_relay_hop> *nw_relay_hop_t __attribute__((objc_independent_class));
#endif
#ifndef __OBJC__
struct nw_relay_hop;
/// A relay: a server that carries connections in secret.
typedef struct nw_relay_hop *nw_relay_hop_t;
#endif
/// Makes a relay from its endpoints for HTTP/3 and HTTP/2, of which there has to be one, and options for TLS.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) nw_relay_hop_t _Nonnull nw_relay_hop_create(nw_endpoint_t _Nullable http3_relay_endpoint, nw_endpoint_t _Nullable http2_relay_endpoint, nw_protocol_options_t _Nullable relay_tls_options);
/// Adds a field to the requests to the relay.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_relay_hop_add_additional_http_header_field(nw_relay_hop_t _Nonnull relay_hop, const char * _Nonnull field_name, const char * _Nonnull field_value);
/// Makes a proxy of one relay, or of two behind each other.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) nw_proxy_config_t _Nonnull nw_proxy_config_create_relay(nw_relay_hop_t _Nonnull first_hop, nw_relay_hop_t _Nullable second_hop);
/// Makes a proxy for oblivious HTTP, from a relay, the path of its resource and the key of the gateway.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) nw_proxy_config_t _Nonnull nw_proxy_config_create_oblivious_http(nw_relay_hop_t _Nonnull relay, const char * _Nonnull relay_resource_path, const uint8_t * _Nonnull gateway_key_config, size_t gateway_key_config_length);
/// Makes an HTTP proxy that is asked with CONNECT, with TLS if there are options for it.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) nw_proxy_config_t _Nonnull nw_proxy_config_create_http_connect(nw_endpoint_t _Nonnull proxy_endpoint, nw_protocol_options_t _Nullable proxy_tls_options);
/// Makes a SOCKS 5 proxy.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) nw_proxy_config_t _Nonnull nw_proxy_config_create_socksv5(nw_endpoint_t _Nonnull proxy_endpoint);
/// Sets the name and the password for the proxy.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_set_username_and_password(nw_proxy_config_t _Nonnull proxy_config, const char * _Nonnull username, const char * _Nullable password);
/// Says whether connections can do without the proxy when it doesn't work.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_set_failover_allowed(nw_proxy_config_t _Nonnull proxy_config, bool failover_allowed);
/// Whether connections can do without the proxy when it doesn't work.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) bool nw_proxy_config_get_failover_allowed(nw_proxy_config_t _Nonnull proxy_config);
/// Adds a domain that the proxy is used for. With none it is used for all.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_add_match_domain(nw_proxy_config_t _Nonnull config, const char * _Nonnull match_domain);
/// Takes away the domains that the proxy is used for.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_clear_match_domains(nw_proxy_config_t _Nonnull config);
/// Adds a domain that the proxy isn't used for.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_add_excluded_domain(nw_proxy_config_t _Nonnull config, const char * _Nonnull excluded_domain);
/// Takes away the domains that the proxy isn't used for.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_clear_excluded_domains(nw_proxy_config_t _Nonnull config);
/// A block that gets a domain.
typedef void (^nw_proxy_domain_enumerator_t)(const char * _Nonnull);
/// Gives each domain that the proxy is used for.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_enumerate_match_domains(nw_proxy_config_t _Nonnull config, __attribute__((noescape)) nw_proxy_domain_enumerator_t _Nonnull enumerator);
/// Gives each domain that the proxy isn't used for.
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_enumerate_excluded_domains(nw_proxy_config_t _Nonnull config, __attribute__((noescape)) nw_proxy_domain_enumerator_t _Nonnull enumerator);

#ifdef __cplusplus
}
#endif
