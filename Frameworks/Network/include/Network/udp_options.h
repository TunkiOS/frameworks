#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <uuid/uuid.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The definition of UDP.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_definition_t _Nonnull nw_protocol_copy_udp_definition(void);
/// Makes options of UDP.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_options_t _Nonnull nw_udp_create_options(void);
/// Says whether datagrams go without a checksum where that is possible.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_udp_options_set_prefer_no_checksum(nw_protocol_options_t _Nonnull options, bool prefer_no_checksum);
/// Makes metadata of UDP.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_metadata_t _Nonnull nw_udp_create_metadata(void);
/// Whether metadata is UDP's.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_protocol_metadata_is_udp(nw_protocol_metadata_t _Nonnull metadata);

#ifdef __cplusplus
}
#endif
