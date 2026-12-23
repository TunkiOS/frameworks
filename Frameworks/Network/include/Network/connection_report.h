#pragma once
#include <os/availability.h>
#include <Network/connection.h>
#include <Network/interface.h>
#ifdef __OBJC__

@protocol OS_nw_establishment_report <NSObject>
@end

/// A report on how a connection was made.
typedef NSObject<OS_nw_establishment_report> *nw_establishment_report_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_establishment_report;
/// A report on how a connection was made.
typedef struct nw_establishment_report *nw_establishment_report_t;
#endif
/// A block that gets the report, or `nil` if the connection was never ready.
typedef void (^nw_establishment_report_access_block_t)(nw_establishment_report_t _Nullable);
/// Asks for the report on how the connection was made.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_connection_access_establishment_report(nw_connection_t _Nonnull connection, dispatch_queue_t _Nonnull queue, nw_establishment_report_access_block_t _Nonnull access_block);
/// How long it took from the start until the connection was ready.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_establishment_report_get_duration_milliseconds(nw_establishment_report_t _Nonnull report);
/// How long after the start the attempt began that succeeded.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_establishment_report_get_attempt_started_after_milliseconds(nw_establishment_report_t _Nonnull report);
/// How many attempts failed before that.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint32_t nw_establishment_report_get_previous_attempt_count(nw_establishment_report_t _Nonnull report);
/// Whether the connection goes through a proxy.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_establishment_report_get_used_proxy(nw_establishment_report_t _Nonnull report);
/// Whether there was a proxy to use.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_establishment_report_get_proxy_configured(nw_establishment_report_t _Nonnull report);
/// The proxy that is used, if there is one.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_endpoint_t _Nullable nw_establishment_report_copy_proxy_endpoint(nw_establishment_report_t _Nonnull report);
#ifdef __OBJC__

@protocol OS_nw_resolution_report <NSObject>
@end

/// A report on how a name became addresses.
typedef NSObject<OS_nw_resolution_report> *nw_resolution_report_t __attribute__((objc_independent_class));
#else
struct nw_resolution_report;
/// A report on how a name became addresses.
typedef struct nw_resolution_report *nw_resolution_report_t;
#endif

/// Where the addresses of a name came from.
typedef enum {
    /// A server was asked.
    nw_report_resolution_source_query = 1,
    /// They were known.
    nw_report_resolution_source_cache = 2,
    /// They were known, though the answer was out of date.
    nw_report_resolution_source_expired_cache = 3
} nw_report_resolution_source_t;
/// Where the addresses came from.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_report_resolution_source_t nw_resolution_report_get_source(nw_resolution_report_t _Nonnull resolution_report);
/// How long it took to get them.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) uint64_t nw_resolution_report_get_milliseconds(nw_resolution_report_t _Nonnull resolution_report);
/// How many addresses there were.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) uint32_t nw_resolution_report_get_endpoint_count(nw_resolution_report_t _Nonnull resolution_report);
/// The address that the connection has.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_endpoint_t _Nonnull nw_resolution_report_copy_successful_endpoint(nw_resolution_report_t _Nonnull resolution_report);
/// The address that was tried first.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_endpoint_t _Nonnull nw_resolution_report_copy_preferred_endpoint(nw_resolution_report_t _Nonnull resolution_report);

/// How a server was asked for a name.
typedef enum {
    /// That isn't known.
    nw_report_resolution_protocol_unknown = 0,
    /// Over UDP.
    nw_report_resolution_protocol_udp = 1,
    /// Over TCP.
    nw_report_resolution_protocol_tcp = 2,
    /// Over TLS.
    nw_report_resolution_protocol_tls = 3,
    /// Over HTTPS.
    nw_report_resolution_protocol_https = 4
} nw_report_resolution_protocol_t;
/// How the server was asked.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) nw_report_resolution_protocol_t nw_resolution_report_get_protocol(nw_resolution_report_t _Nonnull resolution_report);
#ifdef __OBJC__
/// A block that gets the source, the time in milliseconds, the number of addresses, the one that succeeded and the one tried first, and says whether it wants the next.
typedef bool (^nw_report_resolution_enumerator_t)(nw_report_resolution_source_t, uint64_t, uint32_t, nw_endpoint_t _Nonnull __strong, nw_endpoint_t _Nonnull);
#else
/// A block that gets the source, the time in milliseconds, the number of addresses, the one that succeeded and the one tried first, and says whether it wants the next.
typedef bool (^nw_report_resolution_enumerator_t)(nw_report_resolution_source_t, uint64_t, uint32_t, nw_endpoint_t _Nonnull, nw_endpoint_t _Nonnull);
#endif
/// Gives what is known of each name that became addresses.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_establishment_report_enumerate_resolutions(nw_establishment_report_t _Nonnull report, __attribute__((noescape)) nw_report_resolution_enumerator_t _Nonnull enumerate_block);
/// A block that gets a report, and says whether it wants the next.
typedef bool (^nw_report_resolution_report_enumerator_t)(nw_resolution_report_t _Nonnull);
/// Gives the report on each name that became addresses.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_establishment_report_enumerate_resolution_reports(nw_establishment_report_t _Nonnull report, __attribute__((noescape)) nw_report_resolution_report_enumerator_t _Nonnull enumerate_block);
#ifdef __OBJC__
/// A block that gets a protocol, and how long its handshake and a round trip took in milliseconds, and says whether it wants the next.
typedef bool (^nw_report_protocol_enumerator_t)(nw_protocol_definition_t _Nonnull __strong, uint64_t, uint64_t);
#else
/// A block that gets a protocol, and how long its handshake and a round trip took in milliseconds, and says whether it wants the next.
typedef bool (^nw_report_protocol_enumerator_t)(nw_protocol_definition_t _Nonnull, uint64_t, uint64_t);
#endif
/// Gives each protocol that had a handshake.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_establishment_report_enumerate_protocols(nw_establishment_report_t _Nonnull report, __attribute__((noescape)) nw_report_protocol_enumerator_t _Nonnull enumerate_block);
#ifdef __OBJC__

@protocol OS_nw_data_transfer_report <NSObject>
@end

/// A report on what went over a connection in some time.
typedef NSObject<OS_nw_data_transfer_report> *nw_data_transfer_report_t __attribute__((objc_independent_class));
#else
struct nw_data_transfer_report;
/// A report on what went over a connection in some time.
typedef struct nw_data_transfer_report *nw_data_transfer_report_t;
#endif
/// Begins a report on what goes over the connection from now on.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_data_transfer_report_t _Nonnull nw_connection_create_new_data_transfer_report(nw_connection_t _Nonnull connection);

/// Whether a report is finished.
typedef enum {
    /// It still counts.
    nw_data_transfer_report_state_collecting = 1,
    /// It is finished, and has its numbers.
    nw_data_transfer_report_state_collected = 2
} nw_data_transfer_report_state_t;
/// Whether the report is finished.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_data_transfer_report_state_t nw_data_transfer_report_get_state(nw_data_transfer_report_t _Nonnull report);
/// A block that gets the finished report.
typedef void (^nw_data_transfer_report_collect_block_t)(nw_data_transfer_report_t _Nonnull);
/// Finishes the report.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_data_transfer_report_collect(nw_data_transfer_report_t _Nonnull report, dispatch_queue_t _Nonnull queue, nw_data_transfer_report_collect_block_t _Nonnull collect_block);
/// The number behind `NW_ALL_PATHS`.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) extern const uint32_t _nw_data_transfer_report_all_paths;
/// In place of the index of a path: all of them together.
#define NW_ALL_PATHS (_nw_data_transfer_report_all_paths)
/// How long the report counted.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_duration_milliseconds(nw_data_transfer_report_t _Nonnull report);
/// How many paths the connection had in that time.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint32_t nw_data_transfer_report_get_path_count(nw_data_transfer_report_t _Nonnull report);
/// How many packets came over a path.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_received_ip_packet_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// How many packets were sent over a path.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_sent_ip_packet_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// How many bytes the transport protocol received.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_received_transport_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// How many bytes came more than once.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_received_transport_duplicate_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// How many bytes came before others that belong before them.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_received_transport_out_of_order_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// How many bytes the transport protocol sent.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_sent_transport_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// How many bytes had to be sent again.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_sent_transport_retransmitted_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// The time of a round trip, evened out over several.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_transport_smoothed_rtt_milliseconds(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// The least time that a round trip took.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_transport_minimum_rtt_milliseconds(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// How much the time of a round trip varies.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_transport_rtt_variance(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// How many bytes the program received.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_received_application_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// How many bytes the program sent.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) uint64_t nw_data_transfer_report_get_sent_application_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// The interface of a path.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_interface_t _Nonnull nw_data_transfer_report_copy_path_interface(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);
/// The kind of radio that a path had.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_interface_radio_type_t nw_data_transfer_report_get_path_radio_type(nw_data_transfer_report_t _Nonnull report, uint32_t path_index);

#ifdef __cplusplus
}
#endif
