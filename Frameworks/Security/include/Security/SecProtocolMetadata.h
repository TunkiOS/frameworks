#pragma once
#include <os/availability.h>
#include <Security/SecProtocolObject.h>
#include <Security/SecProtocolTypes.h>
#include <dispatch/dispatch.h>
#include <os/object.h>
#ifdef __OBJC__

@protocol OS_sec_protocol_metadata <NSObject>
@end

typedef NSObject<OS_sec_protocol_metadata> *sec_protocol_metadata_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct sec_protocol_metadata;
typedef struct sec_protocol_metadata *sec_protocol_metadata_t;
#endif
/// Gives the protocol that was agreed on. The text is there as long as the object.
API_DEPRECATED("No longer supported.", macos(10.14, 15.5), ios(12.0, 18.5), watchos(5.0, 11.5), tvos(12.0, 18.5)) const char * _Nullable sec_protocol_metadata_get_negotiated_protocol(sec_protocol_metadata_t _Nonnull metadata);
/// Gives the protocol that was agreed on, for the caller to free.
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) const char * _Nullable sec_protocol_metadata_copy_negotiated_protocol(sec_protocol_metadata_t _Nonnull metadata);
/// Gives the bytes of the peer's public key.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) dispatch_data_t _Nullable sec_protocol_metadata_copy_peer_public_key(sec_protocol_metadata_t _Nonnull metadata);
/// Gives the version that was agreed on.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) tls_protocol_version_t sec_protocol_metadata_get_negotiated_tls_protocol_version(sec_protocol_metadata_t _Nonnull metadata);
/// Gives the version that was agreed on, as Secure Transport's number.
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0)) SSLProtocol sec_protocol_metadata_get_negotiated_protocol_version(sec_protocol_metadata_t _Nonnull metadata);
/// Gives the cipher suite that was agreed on.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) tls_ciphersuite_t sec_protocol_metadata_get_negotiated_tls_ciphersuite(sec_protocol_metadata_t _Nonnull metadata);
/// Gives the cipher suite that was agreed on.
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0), macCatalyst(13.0, 13.0)) SSLCipherSuite sec_protocol_metadata_get_negotiated_ciphersuite(sec_protocol_metadata_t _Nonnull metadata);
/// Tells whether data sent before the end of the handshake was accepted.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool sec_protocol_metadata_get_early_data_accepted(sec_protocol_metadata_t _Nonnull metadata);
/// Calls a block with each certificate of the peer, its own first. False says that there are none.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool sec_protocol_metadata_access_peer_certificate_chain(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(sec_certificate_t _Nonnull));
/// Calls a block with each answer about revocation that the peer sent. False says that there are none.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool sec_protocol_metadata_access_ocsp_response(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(dispatch_data_t _Nonnull));
/// Calls a block with each way to sign that the peer accepts. False says that there are none.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool sec_protocol_metadata_access_supported_signature_algorithms(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(uint16_t));
/// Calls a block with the name of each issuer that the peer accepts. False says that there are none.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool sec_protocol_metadata_access_distinguished_names(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(dispatch_data_t _Nonnull));
#ifdef __OBJC__
/// Calls a block with each shared key and its identity. False says that there are none.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool sec_protocol_metadata_access_pre_shared_keys(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(dispatch_data_t _Nonnull __strong, dispatch_data_t _Nonnull));
#else
/// Calls a block with each shared key and its identity. False says that there are none.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool sec_protocol_metadata_access_pre_shared_keys(sec_protocol_metadata_t _Nonnull metadata, void (^ _Nonnull handler)(dispatch_data_t _Nonnull, dispatch_data_t _Nonnull));
#endif
/// Gives the name that the client asked for. The text is there as long as the object.
API_DEPRECATED("No longer supported.", macos(10.14, 15.5), ios(12.0, 18.5), watchos(5.0, 11.5), tvos(12.0, 18.5)) const char * _Nullable sec_protocol_metadata_get_server_name(sec_protocol_metadata_t _Nonnull metadata);
/// Gives the name that the client asked for, for the caller to free.
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) const char * _Nullable sec_protocol_metadata_copy_server_name(sec_protocol_metadata_t _Nonnull metadata);
/// Tells whether two peers had the same certificates.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool sec_protocol_metadata_peers_are_equal(sec_protocol_metadata_t _Nonnull metadataA, sec_protocol_metadata_t _Nonnull metadataB);
/// Tells whether two peers asked for the same kind of certificate.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool sec_protocol_metadata_challenge_parameters_are_equal(sec_protocol_metadata_t _Nonnull metadataA, sec_protocol_metadata_t _Nonnull metadataB);
/// Makes a secret for a label that both sides of the connection can make.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) dispatch_data_t _Nullable sec_protocol_metadata_create_secret(sec_protocol_metadata_t _Nonnull metadata, size_t label_len, const char * _Nonnull label, size_t exporter_length);
/// Makes a secret for a label and context that both sides of the connection can make.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) dispatch_data_t _Nullable sec_protocol_metadata_create_secret_with_context(sec_protocol_metadata_t _Nonnull metadata, size_t label_len, const char * _Nonnull label, size_t context_len, const uint8_t * _Nonnull context, size_t exporter_length);

#ifdef __cplusplus
}
#endif
