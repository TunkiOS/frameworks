#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <Network/parameters.h>
#include <uuid/uuid.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The definition of IP.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_definition_t _Nonnull nw_protocol_copy_ip_definition(void);

/// The versions of IP.
typedef enum {
    /// Either.
    nw_ip_version_any = 0,
    /// IPv4.
    nw_ip_version_4 = 4,
    /// IPv6.
    nw_ip_version_6 = 6
} nw_ip_version_t;
/// Sets the only version that is used.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_options_set_version(nw_protocol_options_t _Nonnull options, nw_ip_version_t version);
/// Sets how many routers a packet can pass.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_options_set_hop_limit(nw_protocol_options_t _Nonnull options, uint8_t hop_limit);
/// Says whether packets are only as large as every network has to take.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_options_set_use_minimum_mtu(nw_protocol_options_t _Nonnull options, bool use_minimum_mtu);
/// Says whether packets that are too large are dropped, and not divided.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_options_set_disable_fragmentation(nw_protocol_options_t _Nonnull options, bool disable_fragmentation);
/// Says whether the time is kept at which each packet came.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_options_set_calculate_receive_time(nw_protocol_options_t _Nonnull options, bool calculate_receive_time);

/// Which of the machine's own addresses to use.
typedef enum {
    /// Whichever the system takes.
    nw_ip_local_address_preference_default = 0,
    /// One that changes from time to time.
    nw_ip_local_address_preference_temporary = 1,
    /// One that stays.
    nw_ip_local_address_preference_stable = 2
} nw_ip_local_address_preference_t;
/// Sets which of the machine's own addresses to use.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ip_options_set_local_address_preference(nw_protocol_options_t _Nonnull options, nw_ip_local_address_preference_t preference);
/// Says whether multicast messages don't come back to the machine that sent them.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_ip_options_set_disable_multicast_loopback(nw_protocol_options_t _Nonnull options, bool disable_multicast_loopback);
/// Makes metadata of IP, for a packet to send.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_metadata_t _Nonnull nw_ip_create_metadata(void);
/// Whether metadata is IP's.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_protocol_metadata_is_ip(nw_protocol_metadata_t _Nonnull metadata);

/// The marks by which routers tell of congestion.
typedef enum {
    /// The packet doesn't take part in that.
    nw_ip_ecn_flag_non_ect = 0,
    /// The packet takes part, by code 0.
    nw_ip_ecn_flag_ect_0 = 2,
    /// The packet takes part, by code 1.
    nw_ip_ecn_flag_ect_1 = 1,
    /// There was congestion.
    nw_ip_ecn_flag_ce = 3
} nw_ip_ecn_flag_t;
/// Sets the packet's mark for congestion.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_metadata_set_ecn_flag(nw_protocol_metadata_t _Nonnull metadata, nw_ip_ecn_flag_t ecn_flag);
/// The packet's mark for congestion.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_ip_ecn_flag_t nw_ip_metadata_get_ecn_flag(nw_protocol_metadata_t _Nonnull metadata);
/// Sets how urgent the packet is.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_metadata_set_service_class(nw_protocol_metadata_t _Nonnull metadata, nw_service_class_t service_class);
/// How urgent the packet is.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_service_class_t nw_ip_metadata_get_service_class(nw_protocol_metadata_t _Nonnull metadata);
/// When the packet came, or 0 if that wasn't asked for.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint64_t nw_ip_metadata_get_receive_time(nw_protocol_metadata_t _Nonnull metadata);

#ifdef __cplusplus
}
#endif
