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

/// How a connection should be made: its protocols, and what networks it can use.
typedef NSObject<OS_nw_parameters> *nw_parameters_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_parameters;
/// How a connection should be made: its protocols, and what networks it can use.
typedef struct nw_parameters *nw_parameters_t;
#else

@protocol OS_nw_protocol_stack <NSObject>
@end

/// The protocols of a connection, one on top of the other.
typedef NSObject<OS_nw_protocol_stack> *nw_protocol_stack_t __attribute__((objc_independent_class));
#endif
#ifndef __OBJC__
struct nw_protocol_stack;
/// The protocols of a connection, one on top of the other.
typedef struct nw_protocol_stack *nw_protocol_stack_t;
#endif
/// A block that sets up the options of a protocol.
typedef void (^nw_parameters_configure_protocol_block_t)(nw_protocol_options_t _Nonnull);
/// The block behind `NW_PARAMETERS_DEFAULT_CONFIGURATION`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_parameters_configure_protocol_block_t _Nonnull _nw_parameters_configure_protocol_default_configuration;
/// In place of a block that sets up a protocol: it stays as it is by itself.
#define NW_PARAMETERS_DEFAULT_CONFIGURATION (_nw_parameters_configure_protocol_default_configuration)
/// The block behind `NW_PARAMETERS_DISABLE_PROTOCOL`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) extern const nw_parameters_configure_protocol_block_t _Nonnull _nw_parameters_configure_protocol_disable;
/// In place of a block that sets up a protocol: it is left out.
#define NW_PARAMETERS_DISABLE_PROTOCOL (_nw_parameters_configure_protocol_disable)
/// Makes parameters for TLS over TCP. TLS can be left out.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_t _Nonnull nw_parameters_create_secure_tcp(nw_parameters_configure_protocol_block_t _Nonnull configure_tls, nw_parameters_configure_protocol_block_t _Nonnull configure_tcp);
/// Makes parameters for DTLS over UDP. DTLS can be left out.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_t _Nonnull nw_parameters_create_secure_udp(nw_parameters_configure_protocol_block_t _Nonnull configure_dtls, nw_parameters_configure_protocol_block_t _Nonnull configure_udp);
/// Makes parameters for a protocol of the program's over IP.
API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) nw_parameters_t _Nonnull nw_parameters_create_custom_ip(uint8_t custom_ip_protocol_number, nw_parameters_configure_protocol_block_t _Nonnull configure_ip);
/// Makes parameters for QUIC.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_parameters_t _Nonnull nw_parameters_create_quic(nw_parameters_configure_protocol_block_t _Nonnull configure_quic);
/// Makes parameters for the service of an app on devices nearby.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) nw_parameters_t _Nonnull nw_parameters_create_application_service(void);
/// Makes parameters without a transport protocol.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_t _Nonnull nw_parameters_create(void);
/// Copies parameters, with the options of their protocols.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_t _Nonnull nw_parameters_copy(nw_parameters_t _Nonnull parameters);
/// Sets the privacy context of the connection.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_parameters_set_privacy_context(nw_parameters_t _Nonnull parameters, nw_privacy_context_t _Nonnull privacy_context);
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) nw_parameters_attribution_t : uint8_t;
/// Who a connection is for.
typedef enum nw_parameters_attribution_t nw_parameters_attribution_t;

enum nw_parameters_attribution_t : uint8_t {
    /// The developer of the program, who chose where it goes.
    nw_parameters_attribution_developer = 1,
    /// The user, who chose where it goes.
    nw_parameters_attribution_user = 2
};
#else
/// Who a connection is for.
typedef uint8_t nw_parameters_attribution_t;

enum {
    /// The developer of the program, who chose where it goes.
    nw_parameters_attribution_developer = 1,
    /// The user, who chose where it goes.
    nw_parameters_attribution_user = 2
};
#endif
/// Sets who the connection is for.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_parameters_set_attribution(nw_parameters_t _Nonnull parameters, nw_parameters_attribution_t attribution);
/// Who the connection is for.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_parameters_attribution_t nw_parameters_get_attribution(nw_parameters_t _Nonnull parameters);
/// Sets the only interface to use. `nil` is for any.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_require_interface(nw_parameters_t _Nonnull parameters, nw_interface_t _Nullable interface);
/// The only interface to use, or `nil`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_interface_t _Nullable nw_parameters_copy_required_interface(nw_parameters_t _Nonnull parameters);
/// Adds an interface not to use.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_prohibit_interface(nw_parameters_t _Nonnull parameters, nw_interface_t _Nonnull interface);
/// Allows all interfaces again.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_clear_prohibited_interfaces(nw_parameters_t _Nonnull parameters);
/// A block that gets an interface, and says whether it wants the next.
typedef bool (^nw_parameters_iterate_interfaces_block_t)(nw_interface_t _Nonnull);
/// Gives each interface not to use.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_iterate_prohibited_interfaces(nw_parameters_t _Nonnull parameters, __attribute__((noescape)) nw_parameters_iterate_interfaces_block_t _Nonnull iterate_block);
/// Sets the only kind of interface to use. `nw_interface_type_other` is for any.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_required_interface_type(nw_parameters_t _Nonnull parameters, nw_interface_type_t interface_type);
/// The only kind of interface to use.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_interface_type_t nw_parameters_get_required_interface_type(nw_parameters_t _Nonnull parameters);
/// Adds a kind of interface not to use.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_prohibit_interface_type(nw_parameters_t _Nonnull parameters, nw_interface_type_t interface_type);
/// Allows all kinds of interfaces again.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_clear_prohibited_interface_types(nw_parameters_t _Nonnull parameters);
/// A block that gets a kind of interface, and says whether it wants the next.
typedef bool (^nw_parameters_iterate_interface_types_block_t)(nw_interface_type_t);
/// Gives each kind of interface not to use.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_iterate_prohibited_interface_types(nw_parameters_t _Nonnull parameters, __attribute__((noescape)) nw_parameters_iterate_interface_types_block_t _Nonnull iterate_block);
/// Says whether networks that cost money are left out.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_prohibit_expensive(nw_parameters_t _Nonnull parameters, bool prohibit_expensive);
/// Whether networks that cost money are left out.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_prohibit_expensive(nw_parameters_t _Nonnull parameters);
/// Says whether networks are left out on which the user wants to save data.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_parameters_set_prohibit_constrained(nw_parameters_t _Nonnull parameters, bool prohibit_constrained);
/// Whether networks are left out on which the user wants to save data.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_parameters_get_prohibit_constrained(nw_parameters_t _Nonnull parameters);
/// Says whether very narrow networks can be used, such as those of satellites.
API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) void nw_parameters_set_allow_ultra_constrained(nw_parameters_t _Nonnull parameters, bool allow_ultra_constrained);
/// Whether very narrow networks can be used.
API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) bool nw_parameters_get_allow_ultra_constrained(nw_parameters_t _Nonnull parameters);
/// Says whether a local address can be used again right after another connection had it.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_reuse_local_address(nw_parameters_t _Nonnull parameters, bool reuse_local_address);
/// Whether a local address can be used again.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_reuse_local_address(nw_parameters_t _Nonnull parameters);
/// Sets the local address and port to use.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_local_endpoint(nw_parameters_t _Nonnull parameters, nw_endpoint_t _Nullable local_endpoint);
/// The local address and port to use, or `nil`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nullable nw_parameters_copy_local_endpoint(nw_parameters_t _Nonnull parameters);
/// Says whether direct links between devices can be used.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_include_peer_to_peer(nw_parameters_t _Nonnull parameters, bool include_peer_to_peer);
/// Whether direct links between devices can be used.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_include_peer_to_peer(nw_parameters_t _Nonnull parameters);
/// Says whether data can be sent while the connection is still being made.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_fast_open_enabled(nw_parameters_t _Nonnull parameters, bool fast_open_enabled);
/// Whether data can be sent while the connection is still being made.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_fast_open_enabled(nw_parameters_t _Nonnull parameters);

/// How urgent data is.
typedef enum {
    /// As usual.
    nw_service_class_best_effort = 0,
    /// Not urgent: nobody waits for it.
    nw_service_class_background = 1,
    /// Video of a conversation.
    nw_service_class_interactive_video = 2,
    /// Sound of a conversation.
    nw_service_class_interactive_voice = 3,
    /// Somebody waits for it.
    nw_service_class_responsive_data = 4,
    /// What sets up a conversation.
    nw_service_class_signaling = 5
} nw_service_class_t;
/// Sets how urgent the data of the connection is.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_service_class(nw_parameters_t _Nonnull parameters, nw_service_class_t service_class);
/// How urgent the data of the connection is.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_service_class_t nw_parameters_get_service_class(nw_parameters_t _Nonnull parameters);

/// How a connection uses more than one network.
typedef enum {
    /// It doesn't.
    nw_multipath_service_disabled = 0,
    /// It goes over to another when the first gets bad.
    nw_multipath_service_handover = 1,
    /// It takes the one that is faster.
    nw_multipath_service_interactive = 2,
    /// It uses all of them, for more speed.
    nw_multipath_service_aggregate = 3
} nw_multipath_service_t;
/// Sets how the connection uses more than one network.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_multipath_service(nw_parameters_t _Nonnull parameters, nw_multipath_service_t multipath_service);
/// How the connection uses more than one network.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_multipath_service_t nw_parameters_get_multipath_service(nw_parameters_t _Nonnull parameters);
/// The protocols of the parameters. Changes to them count for the parameters.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_stack_t _Nonnull nw_parameters_copy_default_protocol_stack(nw_parameters_t _Nonnull parameters);
/// Puts a protocol on top of the others.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_protocol_stack_prepend_application_protocol(nw_protocol_stack_t _Nonnull stack, nw_protocol_options_t _Nonnull protocol);
/// Takes away all protocols above the transport protocol.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_protocol_stack_clear_application_protocols(nw_protocol_stack_t _Nonnull stack);
/// A block that gets the options of a protocol.
typedef void (^nw_protocol_stack_iterate_protocols_block_t)(nw_protocol_options_t _Nonnull);
/// Gives the options of each protocol above the transport protocol, from the top.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_protocol_stack_iterate_application_protocols(nw_protocol_stack_t _Nonnull stack, __attribute__((noescape)) nw_protocol_stack_iterate_protocols_block_t _Nonnull iterate_block);
/// The options of the transport protocol, or `nil`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_options_t _Nullable nw_protocol_stack_copy_transport_protocol(nw_protocol_stack_t _Nonnull stack);
/// Sets the transport protocol, by its options.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_protocol_stack_set_transport_protocol(nw_protocol_stack_t _Nonnull stack, nw_protocol_options_t _Nonnull protocol);
/// The options of IP.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_options_t _Nullable nw_protocol_stack_copy_internet_protocol(nw_protocol_stack_t _Nonnull stack);
/// Says whether a listener only takes connections from the same link.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_local_only(nw_parameters_t _Nonnull parameters, bool local_only);
/// Whether a listener only takes connections from the same link.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_local_only(nw_parameters_t _Nonnull parameters);
/// Says whether proxies are only used when nothing else works.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_prefer_no_proxy(nw_parameters_t _Nonnull parameters, bool prefer_no_proxy);
/// Whether proxies are only used when nothing else works.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_parameters_get_prefer_no_proxy(nw_parameters_t _Nonnull parameters);

/// What happens with answers of DNS that are out of date.
typedef enum {
    /// What the system thinks best.
    nw_parameters_expired_dns_behavior_default = 0,
    /// They can be used, while a server is asked again.
    nw_parameters_expired_dns_behavior_allow = 1,
    /// They aren't used.
    nw_parameters_expired_dns_behavior_prohibit = 2,
    /// They can be used, and are kept for later runs of the program too.
    nw_parameters_expired_dns_behavior_persistent API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) = 3
} nw_parameters_expired_dns_behavior_t;
/// Sets what happens with answers of DNS that are out of date.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_parameters_set_expired_dns_behavior(nw_parameters_t _Nonnull parameters, nw_parameters_expired_dns_behavior_t expired_dns_behavior);
/// What happens with answers of DNS that are out of date.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_parameters_expired_dns_behavior_t nw_parameters_get_expired_dns_behavior(nw_parameters_t _Nonnull parameters);
/// Says whether answers of DNS need a valid signature.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) void nw_parameters_set_requires_dnssec_validation(nw_parameters_t _Nonnull parameters, bool requires_dnssec_validation);
/// Whether answers of DNS need a valid signature.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) bool nw_parameters_requires_dnssec_validation(nw_parameters_t _Nonnull parameters);

#ifdef __cplusplus
}
#endif
