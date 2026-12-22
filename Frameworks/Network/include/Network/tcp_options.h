#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <uuid/uuid.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_definition_t _Nonnull nw_protocol_copy_tcp_definition(void);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_options_t _Nonnull nw_tcp_create_options(void);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_no_delay(nw_protocol_options_t _Nonnull options, bool no_delay);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_no_push(nw_protocol_options_t _Nonnull options, bool no_push);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_no_options(nw_protocol_options_t _Nonnull options, bool no_options);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_enable_keepalive(nw_protocol_options_t _Nonnull options, bool enable_keepalive);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_keepalive_count(nw_protocol_options_t _Nonnull options, uint32_t keepalive_count);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_keepalive_idle_time(nw_protocol_options_t _Nonnull options, uint32_t keepalive_idle_time);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_keepalive_interval(nw_protocol_options_t _Nonnull options, uint32_t keepalive_interval);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_maximum_segment_size(nw_protocol_options_t _Nonnull options, uint32_t maximum_segment_size);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_connection_timeout(nw_protocol_options_t _Nonnull options, uint32_t connection_timeout);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_persist_timeout(nw_protocol_options_t _Nonnull options, uint32_t persist_timeout);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_retransmit_connection_drop_time(nw_protocol_options_t _Nonnull options, uint32_t retransmit_connection_drop_time);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_retransmit_fin_drop(nw_protocol_options_t _Nonnull options, bool retransmit_fin_drop);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_disable_ack_stretching(nw_protocol_options_t _Nonnull options, bool disable_ack_stretching);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_enable_fast_open(nw_protocol_options_t _Nonnull options, bool enable_fast_open);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_tcp_options_set_disable_ecn(nw_protocol_options_t _Nonnull options, bool disable_ecn);

typedef enum {
    nw_multipath_version_unspecified = -1,
    nw_multipath_version_0 = 0,
    nw_multipath_version_1 = 1
} nw_multipath_version_t;
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_tcp_options_set_multipath_force_version(nw_protocol_options_t _Nonnull options, nw_multipath_version_t multipath_force_version);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_protocol_metadata_is_tcp(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint32_t nw_tcp_get_available_receive_buffer(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint32_t nw_tcp_get_available_send_buffer(nw_protocol_metadata_t _Nonnull metadata);
__attribute__((visibility("default"))) API_AVAILABLE(anyappleos(27.0)) int nw_tcp_set_max_pacing_rate(nw_protocol_metadata_t _Nonnull metadata, uint64_t max_pacing_rate);

#ifdef __cplusplus
}
#endif
