#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <uuid/uuid.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The definition of TCP.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_definition_t _Nonnull nw_protocol_copy_tcp_definition(void);
/// Makes options of TCP.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_options_t _Nonnull nw_tcp_create_options(void);
/// Says whether small pieces of data are sent at once, and not collected.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_no_delay(nw_protocol_options_t _Nonnull options, bool no_delay);
/// Says whether data only leaves in full packets.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_no_push(nw_protocol_options_t _Nonnull options, bool no_push);
/// Says whether packets go without the options of TCP.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_no_options(nw_protocol_options_t _Nonnull options, bool no_options);
/// Says whether a silent connection is checked from time to time.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_enable_keepalive(nw_protocol_options_t _Nonnull options, bool enable_keepalive);
/// Sets how many checks without an answer end the connection.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_keepalive_count(nw_protocol_options_t _Nonnull options, uint32_t keepalive_count);
/// Sets the seconds of silence before the first check.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_keepalive_idle_time(nw_protocol_options_t _Nonnull options, uint32_t keepalive_idle_time);
/// Sets the seconds between checks.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_keepalive_interval(nw_protocol_options_t _Nonnull options, uint32_t keepalive_interval);
/// Sets the most bytes that a packet carries.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_maximum_segment_size(nw_protocol_options_t _Nonnull options, uint32_t maximum_segment_size);
/// Sets the seconds after which an attempt to connect fails.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_connection_timeout(nw_protocol_options_t _Nonnull options, uint32_t connection_timeout);
/// Sets the seconds after which a connection ends whose other side takes no data.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_persist_timeout(nw_protocol_options_t _Nonnull options, uint32_t persist_timeout);
/// Sets the seconds after which a connection ends that has to send the same data again and again.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_retransmit_connection_drop_time(nw_protocol_options_t _Nonnull options, uint32_t retransmit_connection_drop_time);
/// Says whether a connection ends once its last packet was sent some times without an answer.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_retransmit_fin_drop(nw_protocol_options_t _Nonnull options, bool retransmit_fin_drop);
/// Says whether packets are confirmed one by one, and not several together.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_disable_ack_stretching(nw_protocol_options_t _Nonnull options, bool disable_ack_stretching);
/// Says whether data can go along with the first packet.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_enable_fast_open(nw_protocol_options_t _Nonnull options, bool enable_fast_open);
/// Says whether routers can't mark packets to tell of congestion.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_disable_ecn(nw_protocol_options_t _Nonnull options, bool disable_ecn);

/// The versions of Multipath TCP.
typedef enum {
    /// Whichever both sides know.
    nw_multipath_version_unspecified = -1,
    /// The experimental one.
    nw_multipath_version_0 = 0,
    /// The standard one.
    nw_multipath_version_1 = 1
} nw_multipath_version_t;
/// Sets the version of Multipath TCP to use.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_tcp_options_set_multipath_force_version(nw_protocol_options_t _Nonnull options, nw_multipath_version_t multipath_force_version);
/// Whether metadata is TCP's.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_protocol_metadata_is_tcp(nw_protocol_metadata_t _Nonnull metadata);
/// How many bytes the system has received that nobody has taken yet.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint32_t nw_tcp_get_available_receive_buffer(nw_protocol_metadata_t _Nonnull metadata);
/// How many bytes the system still has to send.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint32_t nw_tcp_get_available_send_buffer(nw_protocol_metadata_t _Nonnull metadata);
/// Sets the most bytes per second that the connection sends. Returns 0, or a number of `errno`.
__attribute__((visibility("default"))) API_AVAILABLE(anyappleos(27.0)) int nw_tcp_set_max_pacing_rate(nw_protocol_metadata_t _Nonnull metadata, uint64_t max_pacing_rate);

#ifdef __cplusplus
}
#endif
