#pragma once
#include <os/availability.h>
#include <Network/protocol_options.h>
#include <Security/Security.h>
#include <uuid/uuid.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The definition of TLS.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_definition_t _Nonnull nw_protocol_copy_tls_definition(void);
/// Makes options of TLS.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_options_t _Nonnull nw_tls_create_options(void);
/// The options as Security's functions take them.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) sec_protocol_options_t _Nonnull nw_tls_copy_sec_protocol_options(nw_protocol_options_t _Nonnull options);
/// Whether metadata is TLS's.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_protocol_metadata_is_tls(nw_protocol_metadata_t _Nonnull metadata);
/// What TLS knows of the connection, as Security's functions take it.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) sec_protocol_metadata_t _Nonnull nw_tls_copy_sec_protocol_metadata(nw_protocol_metadata_t _Nonnull metadata);

#ifdef __cplusplus
}
#endif
