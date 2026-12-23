#pragma once
#include <os/availability.h>
#include <Security/SecProtocolObject.h>
#include <Security/SecProtocolTypes.h>
#include <Security/SecProtocolMetadata.h>
#include <Security/SecTrust.h>
#include <Security/SecCertificate.h>
#include <Security/SecIdentity.h>
#include <dispatch/dispatch.h>
#include <os/object.h>
#ifdef __OBJC__

@protocol OS_sec_protocol_options <NSObject>
@end

typedef NSObject<OS_sec_protocol_options> *sec_protocol_options_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct sec_protocol_options;
typedef struct sec_protocol_options *sec_protocol_options_t;
#endif
/// Tells whether two objects have the same options.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool sec_protocol_options_are_equal(sec_protocol_options_t _Nonnull optionsA, sec_protocol_options_t _Nonnull optionsB);
/// Sets the identity to show to the peer.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_local_identity(sec_protocol_options_t _Nonnull options, sec_identity_t _Nonnull identity);
/// Adds a cipher suite to offer.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_append_tls_ciphersuite(sec_protocol_options_t _Nonnull options, tls_ciphersuite_t ciphersuite);
/// Adds a cipher suite to offer.
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0), macCatalyst(13.0, 13.0)) void sec_protocol_options_add_tls_ciphersuite(sec_protocol_options_t _Nonnull options, SSLCipherSuite ciphersuite);
/// Adds a group of cipher suites to offer.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_append_tls_ciphersuite_group(sec_protocol_options_t _Nonnull options, tls_ciphersuite_group_t group);
/// Adds a group of cipher suites to offer.
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0), macCatalyst(13.0, 13.0)) void sec_protocol_options_add_tls_ciphersuite_group(sec_protocol_options_t _Nonnull options, SSLCiphersuiteGroup group);
/// Sets the lowest version that is allowed, as Secure Transport's number.
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0), macCatalyst(13.0, 13.0)) void sec_protocol_options_set_tls_min_version(sec_protocol_options_t _Nonnull options, SSLProtocol version);
/// Sets the lowest version that is allowed.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_set_min_tls_protocol_version(sec_protocol_options_t _Nonnull options, tls_protocol_version_t version);
/// The lowest version, unless another is set.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) tls_protocol_version_t sec_protocol_options_get_default_min_tls_protocol_version(void);
/// The lowest version for datagrams, unless another is set.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) tls_protocol_version_t sec_protocol_options_get_default_min_dtls_protocol_version(void);
/// Sets the highest version that is allowed, as Secure Transport's number.
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0), macCatalyst(13.0, 13.0)) void sec_protocol_options_set_tls_max_version(sec_protocol_options_t _Nonnull options, SSLProtocol version);
/// Sets the highest version that is allowed.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_set_max_tls_protocol_version(sec_protocol_options_t _Nonnull options, tls_protocol_version_t version);
/// The highest version, unless another is set.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) tls_protocol_version_t sec_protocol_options_get_default_max_tls_protocol_version(void);
/// The highest version for datagrams, unless another is set.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) tls_protocol_version_t sec_protocol_options_get_default_max_dtls_protocol_version(void);
/// Tells whether the client's first message may be encrypted.
API_UNAVAILABLE(macos, ios, watchos, tvos) bool sec_protocol_options_get_enable_encrypted_client_hello(sec_protocol_options_t _Nonnull options);
/// Tells whether QUIC's parameters are sent with the number they had in drafts.
API_UNAVAILABLE(macos, ios, watchos, tvos) bool sec_protocol_options_get_quic_use_legacy_codepoint(sec_protocol_options_t _Nonnull options);
/// Adds a protocol to offer, after those that are there.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_add_tls_application_protocol(sec_protocol_options_t _Nonnull options, const char * _Nonnull application_protocol);
/// Sets the name to ask the server for, which its certificate has to be for.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_server_name(sec_protocol_options_t _Nonnull options, const char * _Nonnull server_name);
/// Sets the numbers for a Diffie-Hellman exchange.
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0)) void sec_protocol_options_set_tls_diffie_hellman_parameters(sec_protocol_options_t _Nonnull options, dispatch_data_t _Nonnull params);
/// Adds a key that both sides know already, and the identity by which it is found.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_add_pre_shared_key(sec_protocol_options_t _Nonnull options, dispatch_data_t _Nonnull psk, dispatch_data_t _Nonnull psk_identity);
/// Sets what a server tells clients to help them choose a shared key.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_set_tls_pre_shared_key_identity_hint(sec_protocol_options_t _Nonnull options, dispatch_data_t _Nonnull psk_identity_hint);
typedef void (^sec_protocol_pre_shared_key_selection_complete_t)(dispatch_data_t _Nullable);
#ifdef __OBJC__
typedef void (^sec_protocol_pre_shared_key_selection_t)(sec_protocol_metadata_t _Nonnull __strong, dispatch_data_t _Nullable __strong, sec_protocol_pre_shared_key_selection_complete_t _Nonnull);
#else
typedef void (^sec_protocol_pre_shared_key_selection_t)(sec_protocol_metadata_t _Nonnull, dispatch_data_t _Nullable, sec_protocol_pre_shared_key_selection_complete_t _Nonnull);
#endif
/// Sets a block that chooses the identity of a shared key.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_set_pre_shared_key_selection_block(sec_protocol_options_t _Nonnull options, sec_protocol_pre_shared_key_selection_t _Nonnull psk_selection_block, dispatch_queue_t _Nonnull psk_selection_queue);
/// Sets whether sessions are taken up again by tickets.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_tickets_enabled(sec_protocol_options_t _Nonnull options, bool tickets_enabled);
/// Says that a try with a higher version failed before.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_is_fallback_attempt(sec_protocol_options_t _Nonnull options, bool is_fallback_attempt);
/// Sets whether an earlier session can be taken up again.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_resumption_enabled(sec_protocol_options_t _Nonnull options, bool resumption_enabled);
/// Sets whether a client sends data before the server ended the handshake.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_false_start_enabled(sec_protocol_options_t _Nonnull options, bool false_start_enabled);
/// Sets whether to ask the peer for an answer about revocation.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_ocsp_enabled(sec_protocol_options_t _Nonnull options, bool ocsp_enabled);
/// Sets whether to ask the peer for proofs that its certificate is in a public log.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_sct_enabled(sec_protocol_options_t _Nonnull options, bool sct_enabled);
/// Sets whether a second handshake is allowed.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_renegotiation_enabled(sec_protocol_options_t _Nonnull options, bool renegotiation_enabled);
/// Sets whether the peer has to show a certificate.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_peer_authentication_required(sec_protocol_options_t _Nonnull options, bool peer_authentication_required);
/// Sets whether a peer without a certificate is accepted after it was asked for one.
API_UNAVAILABLE(macos, ios, watchos, tvos) void sec_protocol_options_set_peer_authentication_optional(sec_protocol_options_t _Nonnull options, bool peer_authentication_optional);
/// Sets whether the client's first message may be encrypted.
API_UNAVAILABLE(macos, ios, watchos, tvos) void sec_protocol_options_set_enable_encrypted_client_hello(sec_protocol_options_t _Nonnull options, bool enable_encrypted_client_hello);
/// Sets whether QUIC's parameters are sent with the number they had in drafts.
API_UNAVAILABLE(macos, ios, watchos, tvos) void sec_protocol_options_set_quic_use_legacy_codepoint(sec_protocol_options_t _Nonnull options, bool quic_use_legacy_codepoint);
typedef void (^sec_protocol_key_update_complete_t)(void);
#ifdef __OBJC__
typedef void (^sec_protocol_key_update_t)(sec_protocol_metadata_t _Nonnull __strong, sec_protocol_key_update_complete_t _Nonnull);
#else
typedef void (^sec_protocol_key_update_t)(sec_protocol_metadata_t _Nonnull, sec_protocol_key_update_complete_t _Nonnull);
#endif
typedef void (^sec_protocol_challenge_complete_t)(sec_identity_t _Nullable);
#ifdef __OBJC__
typedef void (^sec_protocol_challenge_t)(sec_protocol_metadata_t _Nonnull __strong, sec_protocol_challenge_complete_t _Nonnull);
#else
typedef void (^sec_protocol_challenge_t)(sec_protocol_metadata_t _Nonnull, sec_protocol_challenge_complete_t _Nonnull);
#endif
typedef void (^sec_protocol_verify_complete_t)(bool);
#ifdef __OBJC__
typedef void (^sec_protocol_verify_t)(sec_protocol_metadata_t _Nonnull __strong, sec_trust_t _Nonnull __strong, sec_protocol_verify_complete_t _Nonnull);
#else
typedef void (^sec_protocol_verify_t)(sec_protocol_metadata_t _Nonnull, sec_trust_t _Nonnull, sec_protocol_verify_complete_t _Nonnull);
#endif
/// Sets a block that is called when the peer asks for new keys.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_key_update_block(sec_protocol_options_t _Nonnull options, sec_protocol_key_update_t _Nonnull key_update_block, dispatch_queue_t _Nonnull key_update_queue);
/// Sets a block that chooses an identity when the peer asks for one.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_challenge_block(sec_protocol_options_t _Nonnull options, sec_protocol_challenge_t _Nonnull challenge_block, dispatch_queue_t _Nonnull challenge_queue);
/// Sets a block that decides about the peer's certificates in place of the usual evaluation.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_verify_block(sec_protocol_options_t _Nonnull options, sec_protocol_verify_t _Nonnull verify_block, dispatch_queue_t _Nonnull verify_block_queue);

#ifdef __cplusplus
}
#endif
