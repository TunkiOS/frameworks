#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <Network/interface.h>
#include <Network/endpoint.h>
#include <Network/privacy_context.h>
#include <Network/nw_object.h>
#include <stdint.h>
#include <stdbool.h>
#include <sys/socket.h>
#ifdef __OBJC__

@protocol OS_nw_parameters <NSObject>
@end

typedef NSObject<OS_nw_parameters> *nw_parameters_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_parameters;
typedef struct nw_parameters *nw_parameters_t;
#else

@protocol OS_nw_protocol_stack <NSObject>
@end

typedef NSObject<OS_nw_protocol_stack> *nw_protocol_stack_t __attribute__((objc_independent_class));
#endif
#ifndef __OBJC__
struct nw_protocol_stack;
typedef struct nw_protocol_stack *nw_protocol_stack_t;
#endif
typedef void (^nw_parameters_configure_protocol_block_t)(nw_protocol_options_t _Nonnull);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_parameters_configure_protocol_block_t _Nonnull _nw_parameters_configure_protocol_default_configuration;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_parameters_configure_protocol_block_t _Nonnull _nw_parameters_configure_protocol_disable;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_t _Nonnull nw_parameters_create_secure_tcp(nw_parameters_configure_protocol_block_t _Nonnull configure_tls, nw_parameters_configure_protocol_block_t _Nonnull configure_tcp);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_t _Nonnull nw_parameters_create_secure_udp(nw_parameters_configure_protocol_block_t _Nonnull configure_dtls, nw_parameters_configure_protocol_block_t _Nonnull configure_udp);
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) nw_parameters_t _Nonnull nw_parameters_create_custom_ip(uint8_t custom_ip_protocol_number, nw_parameters_configure_protocol_block_t _Nonnull configure_ip);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_parameters_t _Nonnull nw_parameters_create_quic(nw_parameters_configure_protocol_block_t _Nonnull configure_quic);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) nw_parameters_t _Nonnull nw_parameters_create_application_service(void);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_t _Nonnull nw_parameters_create(void);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_t _Nonnull nw_parameters_copy(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_parameters_set_privacy_context(nw_parameters_t _Nonnull parameters, nw_privacy_context_t _Nonnull privacy_context);
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) nw_parameters_attribution_t : uint8_t;
typedef enum nw_parameters_attribution_t nw_parameters_attribution_t;

enum nw_parameters_attribution_t : uint8_t {
    nw_parameters_attribution_developer = 1,
    nw_parameters_attribution_user = 2
};
#else
typedef uint8_t nw_parameters_attribution_t;

enum {
    nw_parameters_attribution_developer = 1,
    nw_parameters_attribution_user = 2
};
#endif
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_parameters_set_attribution(nw_parameters_t _Nonnull parameters, nw_parameters_attribution_t attribution);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_parameters_attribution_t nw_parameters_get_attribution(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_require_interface(nw_parameters_t _Nonnull parameters, nw_interface_t _Nullable interface);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_interface_t _Nullable nw_parameters_copy_required_interface(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_prohibit_interface(nw_parameters_t _Nonnull parameters, nw_interface_t _Nonnull interface);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_clear_prohibited_interfaces(nw_parameters_t _Nonnull parameters);
typedef bool (^nw_parameters_iterate_interfaces_block_t)(nw_interface_t _Nonnull);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_iterate_prohibited_interfaces(nw_parameters_t _Nonnull parameters, __attribute__((noescape)) nw_parameters_iterate_interfaces_block_t _Nonnull iterate_block);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_required_interface_type(nw_parameters_t _Nonnull parameters, nw_interface_type_t interface_type);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_interface_type_t nw_parameters_get_required_interface_type(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_prohibit_interface_type(nw_parameters_t _Nonnull parameters, nw_interface_type_t interface_type);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_clear_prohibited_interface_types(nw_parameters_t _Nonnull parameters);
typedef bool (^nw_parameters_iterate_interface_types_block_t)(nw_interface_type_t);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_iterate_prohibited_interface_types(nw_parameters_t _Nonnull parameters, __attribute__((noescape)) nw_parameters_iterate_interface_types_block_t _Nonnull iterate_block);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_prohibit_expensive(nw_parameters_t _Nonnull parameters, bool prohibit_expensive);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_prohibit_expensive(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_parameters_set_prohibit_constrained(nw_parameters_t _Nonnull parameters, bool prohibit_constrained);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_parameters_get_prohibit_constrained(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) void nw_parameters_set_allow_ultra_constrained(nw_parameters_t _Nonnull parameters, bool allow_ultra_constrained);
API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) bool nw_parameters_get_allow_ultra_constrained(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_reuse_local_address(nw_parameters_t _Nonnull parameters, bool reuse_local_address);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_reuse_local_address(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_local_endpoint(nw_parameters_t _Nonnull parameters, nw_endpoint_t _Nullable local_endpoint);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nullable nw_parameters_copy_local_endpoint(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_include_peer_to_peer(nw_parameters_t _Nonnull parameters, bool include_peer_to_peer);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_include_peer_to_peer(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_fast_open_enabled(nw_parameters_t _Nonnull parameters, bool fast_open_enabled);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_fast_open_enabled(nw_parameters_t _Nonnull parameters);

typedef enum {
    nw_service_class_best_effort = 0,
    nw_service_class_background = 1,
    nw_service_class_interactive_video = 2,
    nw_service_class_interactive_voice = 3,
    nw_service_class_responsive_data = 4,
    nw_service_class_signaling = 5
} nw_service_class_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_service_class(nw_parameters_t _Nonnull parameters, nw_service_class_t service_class);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_service_class_t nw_parameters_get_service_class(nw_parameters_t _Nonnull parameters);

typedef enum {
    nw_multipath_service_disabled = 0,
    nw_multipath_service_handover = 1,
    nw_multipath_service_interactive = 2,
    nw_multipath_service_aggregate = 3
} nw_multipath_service_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_multipath_service(nw_parameters_t _Nonnull parameters, nw_multipath_service_t multipath_service);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_multipath_service_t nw_parameters_get_multipath_service(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_stack_t _Nonnull nw_parameters_copy_default_protocol_stack(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_protocol_stack_prepend_application_protocol(nw_protocol_stack_t _Nonnull stack, nw_protocol_options_t _Nonnull protocol);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_protocol_stack_clear_application_protocols(nw_protocol_stack_t _Nonnull stack);
typedef void (^nw_protocol_stack_iterate_protocols_block_t)(nw_protocol_options_t _Nonnull);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_protocol_stack_iterate_application_protocols(nw_protocol_stack_t _Nonnull stack, __attribute__((noescape)) nw_protocol_stack_iterate_protocols_block_t _Nonnull iterate_block);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_options_t _Nullable nw_protocol_stack_copy_transport_protocol(nw_protocol_stack_t _Nonnull stack);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_protocol_stack_set_transport_protocol(nw_protocol_stack_t _Nonnull stack, nw_protocol_options_t _Nonnull protocol);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_options_t _Nullable nw_protocol_stack_copy_internet_protocol(nw_protocol_stack_t _Nonnull stack);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_local_only(nw_parameters_t _Nonnull parameters, bool local_only);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_local_only(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_prefer_no_proxy(nw_parameters_t _Nonnull parameters, bool prefer_no_proxy);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_prefer_no_proxy(nw_parameters_t _Nonnull parameters);

typedef enum {
    nw_parameters_expired_dns_behavior_default = 0,
    nw_parameters_expired_dns_behavior_allow = 1,
    nw_parameters_expired_dns_behavior_prohibit = 2,
    nw_parameters_expired_dns_behavior_persistent API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) = 3
} nw_parameters_expired_dns_behavior_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_expired_dns_behavior(nw_parameters_t _Nonnull parameters, nw_parameters_expired_dns_behavior_t expired_dns_behavior);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_expired_dns_behavior_t nw_parameters_get_expired_dns_behavior(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) void nw_parameters_set_requires_dnssec_validation(nw_parameters_t _Nonnull parameters, bool requires_dnssec_validation);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) bool nw_parameters_requires_dnssec_validation(nw_parameters_t _Nonnull parameters);

#ifdef __cplusplus
}
#endif
