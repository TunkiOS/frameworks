#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <Security/Security.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_protocol_definition_t _Nonnull nw_protocol_copy_quic_definition(void);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_protocol_options_t _Nonnull nw_quic_create_options(void);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) bool nw_protocol_options_is_quic(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_add_tls_application_protocol(nw_protocol_options_t _Nonnull options, const char * _Nonnull application_protocol);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) sec_protocol_options_t _Nonnull nw_quic_copy_sec_protocol_options(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) bool nw_quic_get_stream_is_unidirectional(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_stream_is_unidirectional(nw_protocol_options_t _Nonnull options, bool is_unidirectional);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) bool nw_quic_get_stream_is_datagram(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) void nw_quic_set_stream_is_datagram(nw_protocol_options_t _Nonnull options, bool is_datagram);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_data(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_data(nw_protocol_options_t _Nonnull options, uint64_t initial_max_data);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint16_t nw_quic_get_max_udp_payload_size(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_max_udp_payload_size(nw_protocol_options_t _Nonnull options, uint16_t max_udp_payload_size);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint32_t nw_quic_get_idle_timeout(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_idle_timeout(nw_protocol_options_t _Nonnull options, uint32_t idle_timeout);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_streams_bidirectional(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_streams_bidirectional(nw_protocol_options_t _Nonnull options, uint64_t initial_max_streams_bidirectional);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_streams_unidirectional(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_streams_unidirectional(nw_protocol_options_t _Nonnull options, uint64_t initial_max_streams_unidirectional);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_stream_data_bidirectional_local(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_stream_data_bidirectional_local(nw_protocol_options_t _Nonnull options, uint64_t initial_max_stream_data_bidirectional_local);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_stream_data_bidirectional_remote(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_stream_data_bidirectional_remote(nw_protocol_options_t _Nonnull options, uint64_t initial_max_stream_data_bidirectional_remote);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_stream_data_unidirectional(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_stream_data_unidirectional(nw_protocol_options_t _Nonnull options, uint64_t initial_max_stream_data_unidirectional);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) uint16_t nw_quic_get_max_datagram_frame_size(nw_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) void nw_quic_set_max_datagram_frame_size(nw_protocol_options_t _Nonnull options, uint16_t max_datagram_frame_size);

typedef enum {
    nw_quic_stream_type_unknown = 0,
    nw_quic_stream_type_bidirectional = 1,
    nw_quic_stream_type_unidirectional = 2,
    nw_quic_stream_type_datagram = 3
} nw_quic_stream_type_t;
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) bool nw_protocol_metadata_is_quic(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) sec_protocol_metadata_t _Nonnull nw_quic_copy_sec_protocol_metadata(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_stream_id(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint8_t nw_quic_get_stream_type(nw_protocol_metadata_t _Nonnull stream_metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_stream_application_error(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_stream_application_error(nw_protocol_metadata_t _Nonnull metadata, uint64_t application_error);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_local_max_streams_bidirectional(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_local_max_streams_bidirectional(nw_protocol_metadata_t _Nonnull metadata, uint64_t max_streams_bidirectional);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_local_max_streams_unidirectional(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_local_max_streams_unidirectional(nw_protocol_metadata_t _Nonnull metadata, uint64_t max_streams_unidirectional);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_remote_max_streams_bidirectional(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_remote_max_streams_unidirectional(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) uint16_t nw_quic_get_stream_usable_datagram_frame_size(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_application_error(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) const char * _Nullable nw_quic_get_application_error_reason(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_application_error(nw_protocol_metadata_t _Nonnull metadata, uint64_t application_error, const char * _Nullable reason);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint16_t nw_quic_get_keepalive_interval(nw_protocol_metadata_t _Nonnull metadata);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_keepalive_interval(nw_protocol_metadata_t _Nonnull metadata, uint16_t keepalive_interval);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_remote_idle_timeout(nw_protocol_metadata_t _Nonnull metadata);

#ifdef __cplusplus
}
#endif
