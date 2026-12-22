#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <Network/parameters.h>
#include <uuid/uuid.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_definition_t _Nonnull nw_protocol_copy_ip_definition(void);

typedef enum {
    nw_ip_version_any = 0,
    nw_ip_version_4 = 4,
    nw_ip_version_6 = 6
} nw_ip_version_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_options_set_version(nw_protocol_options_t _Nonnull options, nw_ip_version_t version);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_options_set_hop_limit(nw_protocol_options_t _Nonnull options, uint8_t hop_limit);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_options_set_use_minimum_mtu(nw_protocol_options_t _Nonnull options, bool use_minimum_mtu);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_options_set_disable_fragmentation(nw_protocol_options_t _Nonnull options, bool disable_fragmentation);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_options_set_calculate_receive_time(nw_protocol_options_t _Nonnull options, bool calculate_receive_time);

typedef enum {
    nw_ip_local_address_preference_default = 0,
    nw_ip_local_address_preference_temporary = 1,
    nw_ip_local_address_preference_stable = 2
} nw_ip_local_address_preference_t;
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_ip_options_set_local_address_preference(nw_protocol_options_t _Nonnull options, nw_ip_local_address_preference_t preference);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_ip_options_set_disable_multicast_loopback(nw_protocol_options_t _Nonnull options, bool disable_multicast_loopback);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_metadata_t _Nonnull nw_ip_create_metadata(void);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_protocol_metadata_is_ip(nw_protocol_metadata_t _Nonnull metadata);

typedef enum {
    nw_ip_ecn_flag_non_ect = 0,
    nw_ip_ecn_flag_ect_0 = 2,
    nw_ip_ecn_flag_ect_1 = 1,
    nw_ip_ecn_flag_ce = 3
} nw_ip_ecn_flag_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_metadata_set_ecn_flag(nw_protocol_metadata_t _Nonnull metadata, nw_ip_ecn_flag_t ecn_flag);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_ip_ecn_flag_t nw_ip_metadata_get_ecn_flag(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_ip_metadata_set_service_class(nw_protocol_metadata_t _Nonnull metadata, nw_service_class_t service_class);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_service_class_t nw_ip_metadata_get_service_class(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint64_t nw_ip_metadata_get_receive_time(nw_protocol_metadata_t _Nonnull metadata);

#ifdef __cplusplus
}
#endif
