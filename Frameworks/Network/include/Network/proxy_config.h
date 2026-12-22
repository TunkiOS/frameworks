#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <Network/endpoint.h>
#include <Network/protocol_options.h>
#ifdef __OBJC__

@protocol OS_nw_proxy_config <NSObject>
@end

typedef NSObject<OS_nw_proxy_config> *nw_proxy_config_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_proxy_config;
typedef struct nw_proxy_config *nw_proxy_config_t;
#else

@protocol OS_nw_relay_hop <NSObject>
@end

typedef NSObject<OS_nw_relay_hop> *nw_relay_hop_t __attribute__((objc_independent_class));
#endif
#ifndef __OBJC__
struct nw_relay_hop;
typedef struct nw_relay_hop *nw_relay_hop_t;
#endif
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) nw_relay_hop_t _Nonnull nw_relay_hop_create(nw_endpoint_t _Nullable http3_relay_endpoint, nw_endpoint_t _Nullable http2_relay_endpoint, nw_protocol_options_t _Nullable relay_tls_options);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_relay_hop_add_additional_http_header_field(nw_relay_hop_t _Nonnull relay_hop, const char * _Nonnull field_name, const char * _Nonnull field_value);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) nw_proxy_config_t _Nonnull nw_proxy_config_create_relay(nw_relay_hop_t _Nonnull first_hop, nw_relay_hop_t _Nullable second_hop);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) nw_proxy_config_t _Nonnull nw_proxy_config_create_oblivious_http(nw_relay_hop_t _Nonnull relay, const char * _Nonnull relay_resource_path, const uint8_t * _Nonnull gateway_key_config, size_t gateway_key_config_length);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) nw_proxy_config_t _Nonnull nw_proxy_config_create_http_connect(nw_endpoint_t _Nonnull proxy_endpoint, nw_protocol_options_t _Nullable proxy_tls_options);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) nw_proxy_config_t _Nonnull nw_proxy_config_create_socksv5(nw_endpoint_t _Nonnull proxy_endpoint);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_set_username_and_password(nw_proxy_config_t _Nonnull proxy_config, const char * _Nonnull username, const char * _Nullable password);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_set_failover_allowed(nw_proxy_config_t _Nonnull proxy_config, bool failover_allowed);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) bool nw_proxy_config_get_failover_allowed(nw_proxy_config_t _Nonnull proxy_config);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_add_match_domain(nw_proxy_config_t _Nonnull config, const char * _Nonnull match_domain);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_clear_match_domains(nw_proxy_config_t _Nonnull config);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_add_excluded_domain(nw_proxy_config_t _Nonnull config, const char * _Nonnull excluded_domain);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_clear_excluded_domains(nw_proxy_config_t _Nonnull config);
typedef void (^nw_proxy_domain_enumerator_t)(const char * _Nonnull);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_enumerate_match_domains(nw_proxy_config_t _Nonnull config, __attribute__((noescape)) nw_proxy_domain_enumerator_t _Nonnull enumerator);
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) void nw_proxy_config_enumerate_excluded_domains(nw_proxy_config_t _Nonnull config, __attribute__((noescape)) nw_proxy_domain_enumerator_t _Nonnull enumerator);

#ifdef __cplusplus
}
#endif
