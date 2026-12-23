#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <Security/Security.h>

/// In place of a number of seconds: what the protocol takes for the time between messages that keep a connection open.
#define NW_QUIC_CONNECTION_DEFAULT_KEEPALIVE UINT16_MAX

#ifdef __cplusplus
extern "C" {
#endif

/// The definition of QUIC.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_protocol_definition_t _Nonnull nw_protocol_copy_quic_definition(void);
/// Makes options of QUIC.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) nw_protocol_options_t _Nonnull nw_quic_create_options(void);
/// Whether options are QUIC's.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) bool nw_protocol_options_is_quic(nw_protocol_options_t _Nonnull options);
/// Adds a protocol that the program speaks over QUIC, by its name for TLS.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_add_tls_application_protocol(nw_protocol_options_t _Nonnull options, const char * _Nonnull application_protocol);
/// The options for the TLS in QUIC.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) sec_protocol_options_t _Nonnull nw_quic_copy_sec_protocol_options(nw_protocol_options_t _Nonnull options);
/// Whether a stream only goes one way.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) bool nw_quic_get_stream_is_unidirectional(nw_protocol_options_t _Nonnull options);
/// Says whether a stream only goes one way.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_stream_is_unidirectional(nw_protocol_options_t _Nonnull options, bool is_unidirectional);
/// Whether a stream carries datagrams, which can get lost.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) bool nw_quic_get_stream_is_datagram(nw_protocol_options_t _Nonnull options);
/// Says whether a stream carries datagrams, which can get lost.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) void nw_quic_set_stream_is_datagram(nw_protocol_options_t _Nonnull options, bool is_datagram);
/// How many bytes the other side can send at first on all streams.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_data(nw_protocol_options_t _Nonnull options);
/// Sets how many bytes the other side can send at first on all streams.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_data(nw_protocol_options_t _Nonnull options, uint64_t initial_max_data);
/// The most bytes that a packet of UDP should have.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint16_t nw_quic_get_max_udp_payload_size(nw_protocol_options_t _Nonnull options);
/// Sets the most bytes that a packet of UDP should have.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_max_udp_payload_size(nw_protocol_options_t _Nonnull options, uint16_t max_udp_payload_size);
/// After how many milliseconds of silence the connection ends.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint32_t nw_quic_get_idle_timeout(nw_protocol_options_t _Nonnull options);
/// Sets after how many milliseconds of silence the connection ends.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_idle_timeout(nw_protocol_options_t _Nonnull options, uint32_t idle_timeout);
/// How many two-way streams the other side can open at first.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_streams_bidirectional(nw_protocol_options_t _Nonnull options);
/// Sets how many two-way streams the other side can open at first.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_streams_bidirectional(nw_protocol_options_t _Nonnull options, uint64_t initial_max_streams_bidirectional);
/// How many one-way streams the other side can open at first.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_streams_unidirectional(nw_protocol_options_t _Nonnull options);
/// Sets how many one-way streams the other side can open at first.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_streams_unidirectional(nw_protocol_options_t _Nonnull options, uint64_t initial_max_streams_unidirectional);
/// How many bytes the other side can send at first on a two-way stream that this side opened.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_stream_data_bidirectional_local(nw_protocol_options_t _Nonnull options);
/// Sets how many bytes the other side can send at first on a two-way stream that this side opened.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_stream_data_bidirectional_local(nw_protocol_options_t _Nonnull options, uint64_t initial_max_stream_data_bidirectional_local);
/// How many bytes the other side can send at first on a two-way stream that it opened.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_stream_data_bidirectional_remote(nw_protocol_options_t _Nonnull options);
/// Sets how many bytes the other side can send at first on a two-way stream that it opened.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_stream_data_bidirectional_remote(nw_protocol_options_t _Nonnull options, uint64_t initial_max_stream_data_bidirectional_remote);
/// How many bytes the other side can send at first on a one-way stream.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_initial_max_stream_data_unidirectional(nw_protocol_options_t _Nonnull options);
/// Sets how many bytes the other side can send at first on a one-way stream.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_initial_max_stream_data_unidirectional(nw_protocol_options_t _Nonnull options, uint64_t initial_max_stream_data_unidirectional);
/// The most bytes of a datagram that is accepted. 0 is for none at all.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) uint16_t nw_quic_get_max_datagram_frame_size(nw_protocol_options_t _Nonnull options);
/// Sets the most bytes of a datagram that is accepted. 0 is for none at all.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) void nw_quic_set_max_datagram_frame_size(nw_protocol_options_t _Nonnull options, uint16_t max_datagram_frame_size);

/// The kinds of streams.
typedef enum {
    /// That isn't known.
    nw_quic_stream_type_unknown = 0,
    /// One that goes both ways.
    nw_quic_stream_type_bidirectional = 1,
    /// One that goes one way.
    nw_quic_stream_type_unidirectional = 2,
    /// One for datagrams.
    nw_quic_stream_type_datagram = 3
} nw_quic_stream_type_t;
/// Whether metadata is QUIC's.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) bool nw_protocol_metadata_is_quic(nw_protocol_metadata_t _Nonnull metadata);
/// What the TLS in QUIC knows of the connection.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) sec_protocol_metadata_t _Nonnull nw_quic_copy_sec_protocol_metadata(nw_protocol_metadata_t _Nonnull metadata);
/// The number of the stream.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_stream_id(nw_protocol_metadata_t _Nonnull metadata);
/// The kind of the stream.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint8_t nw_quic_get_stream_type(nw_protocol_metadata_t _Nonnull stream_metadata);
/// The error number that the other side ended the stream with.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_stream_application_error(nw_protocol_metadata_t _Nonnull metadata);
/// Sets the error number to end the stream with.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_stream_application_error(nw_protocol_metadata_t _Nonnull metadata, uint64_t application_error);
/// How many two-way streams the other side can open.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_local_max_streams_bidirectional(nw_protocol_metadata_t _Nonnull metadata);
/// Sets how many two-way streams the other side can open.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_local_max_streams_bidirectional(nw_protocol_metadata_t _Nonnull metadata, uint64_t max_streams_bidirectional);
/// How many one-way streams the other side can open.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_local_max_streams_unidirectional(nw_protocol_metadata_t _Nonnull metadata);
/// Sets how many one-way streams the other side can open.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_local_max_streams_unidirectional(nw_protocol_metadata_t _Nonnull metadata, uint64_t max_streams_unidirectional);
/// How many two-way streams this side can open.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_remote_max_streams_bidirectional(nw_protocol_metadata_t _Nonnull metadata);
/// How many one-way streams this side can open.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_remote_max_streams_unidirectional(nw_protocol_metadata_t _Nonnull metadata);
/// The most bytes that a datagram can have now.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) uint16_t nw_quic_get_stream_usable_datagram_frame_size(nw_protocol_metadata_t _Nonnull metadata);
/// The error number that the other side ended the connection with.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_application_error(nw_protocol_metadata_t _Nonnull metadata);
/// The reason that the other side gave for that, or `NULL`.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) const char * _Nullable nw_quic_get_application_error_reason(nw_protocol_metadata_t _Nonnull metadata);
/// Sets the error number and the reason to end the connection with.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_application_error(nw_protocol_metadata_t _Nonnull metadata, uint64_t application_error, const char * _Nullable reason);
/// After how many seconds of silence a message keeps the connection open. 0 is for never.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint16_t nw_quic_get_keepalive_interval(nw_protocol_metadata_t _Nonnull metadata);
/// Sets after how many seconds of silence a message keeps the connection open. 0 is for never.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_quic_set_keepalive_interval(nw_protocol_metadata_t _Nonnull metadata, uint16_t keepalive_interval);
/// After how many milliseconds of silence the other side ends the connection.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) uint64_t nw_quic_get_remote_idle_timeout(nw_protocol_metadata_t _Nonnull metadata);

#ifdef __cplusplus
}
#endif
