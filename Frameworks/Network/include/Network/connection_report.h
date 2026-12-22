#pragma once
#include <os/availability.h>
#include <Network/connection.h>
#include <Network/interface.h>
#ifdef __OBJC__

@protocol OS_nw_establishment_report <NSObject>
@end

typedef NSObject<OS_nw_establishment_report> *nw_establishment_report_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_establishment_report;
typedef struct nw_establishment_report *nw_establishment_report_t;
#endif
typedef void (^nw_establishment_report_access_block_t)(nw_establishment_report_t _Nullable);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_connection_access_establishment_report(nw_connection_t _Nonnull connection, dispatch_queue_t _Nonnull queue, nw_establishment_report_access_block_t _Nonnull access_block);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_establishment_report_get_duration_milliseconds(nw_establishment_report_t _Nonnull report);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_establishment_report_get_attempt_started_after_milliseconds(nw_establishment_report_t _Nonnull report);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint32_t nw_establishment_report_get_previous_attempt_count(nw_establishment_report_t _Nonnull report);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_establishment_report_get_used_proxy(nw_establishment_report_t _Nonnull report);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_establishment_report_get_proxy_configured(nw_establishment_report_t _Nonnull report);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_endpoint_t _Nullable nw_establishment_report_copy_proxy_endpoint(nw_establishment_report_t _Nonnull report);
#ifdef __OBJC__

@protocol OS_nw_resolution_report <NSObject>
@end

typedef NSObject<OS_nw_resolution_report> *nw_resolution_report_t __attribute__((objc_independent_class));
#else
struct nw_resolution_report;
typedef struct nw_resolution_report *nw_resolution_report_t;
#endif

typedef enum {
    nw_report_resolution_source_query = 1,
    nw_report_resolution_source_cache = 2,
    nw_report_resolution_source_expired_cache = 3
} nw_report_resolution_source_t;
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_report_resolution_source_t nw_resolution_report_get_source(nw_resolution_report_t _Nonnull resolution_report);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) uint64_t nw_resolution_report_get_milliseconds(nw_resolution_report_t _Nonnull resolution_report);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) uint32_t nw_resolution_report_get_endpoint_count(nw_resolution_report_t _Nonnull resolution_report);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_endpoint_t _Nonnull nw_resolution_report_copy_successful_endpoint(nw_resolution_report_t _Nonnull resolution_report);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_endpoint_t _Nonnull nw_resolution_report_copy_preferred_endpoint(nw_resolution_report_t _Nonnull resolution_report);

typedef enum {
    nw_report_resolution_protocol_unknown = 0,
    nw_report_resolution_protocol_udp = 1,
    nw_report_resolution_protocol_tcp = 2,
    nw_report_resolution_protocol_tls = 3,
    nw_report_resolution_protocol_https = 4
} nw_report_resolution_protocol_t;
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_report_resolution_protocol_t nw_resolution_report_get_protocol(nw_resolution_report_t _Nonnull resolution_report);
#ifdef __OBJC__
typedef bool (^nw_report_resolution_enumerator_t)(nw_report_resolution_source_t, uint64_t, uint32_t, nw_endpoint_t _Nonnull __strong, nw_endpoint_t _Nonnull);
#else
typedef bool (^nw_report_resolution_enumerator_t)(nw_report_resolution_source_t, uint64_t, uint32_t, nw_endpoint_t _Nonnull, nw_endpoint_t _Nonnull);
#endif
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_establishment_report_enumerate_resolutions(nw_establishment_report_t _Nonnull report, __attribute__((noescape)) nw_report_resolution_enumerator_t _Nonnull enumerate_block);
typedef bool (^nw_report_resolution_report_enumerator_t)(nw_resolution_report_t _Nonnull);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_establishment_report_enumerate_resolution_reports(nw_establishment_report_t _Nonnull report, __attribute__((noescape)) nw_report_resolution_report_enumerator_t _Nonnull enumerate_block);
#ifdef __OBJC__
typedef bool (^nw_report_protocol_enumerator_t)(nw_protocol_definition_t _Nonnull __strong, uint64_t, uint64_t);
#else
typedef bool (^nw_report_protocol_enumerator_t)(nw_protocol_definition_t _Nonnull, uint64_t, uint64_t);
#endif
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_establishment_report_enumerate_protocols(nw_establishment_report_t _Nonnull report, __attribute__((noescape)) nw_report_protocol_enumerator_t _Nonnull enumerate_block);
#ifdef __OBJC__

@protocol OS_nw_data_transfer_report <NSObject>
@end

typedef NSObject<OS_nw_data_transfer_report> *nw_data_transfer_report_t __attribute__((objc_independent_class));
#else
struct nw_data_transfer_report;
typedef struct nw_data_transfer_report *nw_data_transfer_report_t;
#endif
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_data_transfer_report_t _Nonnull nw_connection_create_new_data_transfer_report(nw_connection_t _Nonnull connection);

typedef enum {
    nw_data_transfer_report_state_collecting = 1,
    nw_data_transfer_report_state_collected = 2
} nw_data_transfer_report_state_t;
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_data_transfer_report_state_t nw_data_transfer_report_get_state(nw_data_transfer_report_t _Nonnull report);
typedef void (^nw_data_transfer_report_collect_block_t)(nw_data_transfer_report_t _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_data_transfer_report_collect(nw_data_transfer_report_t _Nonnull report, dispatch_queue_t _Nonnull queue, nw_data_transfer_report_collect_block_t _Nonnull collect_block);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) extern const uint32_t _nw_data_transfer_report_all_paths;
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_duration_milliseconds(nw_data_transfer_report_t _Nonnull report);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint32_t nw_data_transfer_report_get_path_count(nw_data_transfer_report_t _Nonnull report);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_received_ip_packet_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_sent_ip_packet_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_received_transport_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_received_transport_duplicate_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_received_transport_out_of_order_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_sent_transport_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_sent_transport_retransmitted_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_transport_smoothed_rtt_milliseconds(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_transport_minimum_rtt_milliseconds(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_transport_rtt_variance(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_received_application_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_sent_application_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_interface_t _Nonnull nw_data_transfer_report_copy_path_interface(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_interface_radio_type_t nw_data_transfer_report_get_path_radio_type(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);

#ifdef __cplusplus
}
#endif
