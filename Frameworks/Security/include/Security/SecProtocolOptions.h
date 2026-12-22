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
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool sec_protocol_options_are_equal(sec_protocol_options_t _Nonnull optionsA, sec_protocol_options_t _Nonnull optionsB);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_local_identity(sec_protocol_options_t _Nonnull options, sec_identity_t _Nonnull identity);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_append_tls_ciphersuite(sec_protocol_options_t _Nonnull options, tls_ciphersuite_t ciphersuite);
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0), macCatalyst(13.0, 13.0)) void sec_protocol_options_add_tls_ciphersuite(sec_protocol_options_t _Nonnull options, SSLCipherSuite ciphersuite);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_append_tls_ciphersuite_group(sec_protocol_options_t _Nonnull options, tls_ciphersuite_group_t group);
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0), macCatalyst(13.0, 13.0)) void sec_protocol_options_add_tls_ciphersuite_group(sec_protocol_options_t _Nonnull options, SSLCiphersuiteGroup group);
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0), macCatalyst(13.0, 13.0)) void sec_protocol_options_set_tls_min_version(sec_protocol_options_t _Nonnull options, SSLProtocol version);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_set_min_tls_protocol_version(sec_protocol_options_t _Nonnull options, tls_protocol_version_t version);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) tls_protocol_version_t sec_protocol_options_get_default_min_tls_protocol_version(void);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) tls_protocol_version_t sec_protocol_options_get_default_min_dtls_protocol_version(void);
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0), macCatalyst(13.0, 13.0)) void sec_protocol_options_set_tls_max_version(sec_protocol_options_t _Nonnull options, SSLProtocol version);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_set_max_tls_protocol_version(sec_protocol_options_t _Nonnull options, tls_protocol_version_t version);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) tls_protocol_version_t sec_protocol_options_get_default_max_tls_protocol_version(void);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) tls_protocol_version_t sec_protocol_options_get_default_max_dtls_protocol_version(void);
API_UNAVAILABLE(macos, ios, watchos, tvos) bool sec_protocol_options_get_enable_encrypted_client_hello(sec_protocol_options_t _Nonnull options);
API_UNAVAILABLE(macos, ios, watchos, tvos) bool sec_protocol_options_get_quic_use_legacy_codepoint(sec_protocol_options_t _Nonnull options);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_add_tls_application_protocol(sec_protocol_options_t _Nonnull options, const char * _Nonnull application_protocol);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_server_name(sec_protocol_options_t _Nonnull options, const char * _Nonnull server_name);
API_DEPRECATED("No longer supported.", macos(10.14, 10.15), ios(12.0, 13.0), watchos(5.0, 6.0), tvos(12.0, 13.0)) void sec_protocol_options_set_tls_diffie_hellman_parameters(sec_protocol_options_t _Nonnull options, dispatch_data_t _Nonnull params);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_add_pre_shared_key(sec_protocol_options_t _Nonnull options, dispatch_data_t _Nonnull psk, dispatch_data_t _Nonnull psk_identity);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_set_tls_pre_shared_key_identity_hint(sec_protocol_options_t _Nonnull options, dispatch_data_t _Nonnull psk_identity_hint);
typedef void (^sec_protocol_pre_shared_key_selection_complete_t)(dispatch_data_t _Nullable);
#ifdef __OBJC__
typedef void (^sec_protocol_pre_shared_key_selection_t)(sec_protocol_metadata_t _Nonnull __strong, dispatch_data_t _Nullable __strong, sec_protocol_pre_shared_key_selection_complete_t _Nonnull);
#else
typedef void (^sec_protocol_pre_shared_key_selection_t)(sec_protocol_metadata_t _Nonnull, dispatch_data_t _Nullable, sec_protocol_pre_shared_key_selection_complete_t _Nonnull);
#endif
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void sec_protocol_options_set_pre_shared_key_selection_block(sec_protocol_options_t _Nonnull options, sec_protocol_pre_shared_key_selection_t _Nonnull psk_selection_block, dispatch_queue_t _Nonnull psk_selection_queue);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_tickets_enabled(sec_protocol_options_t _Nonnull options, bool tickets_enabled);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_is_fallback_attempt(sec_protocol_options_t _Nonnull options, bool is_fallback_attempt);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_resumption_enabled(sec_protocol_options_t _Nonnull options, bool resumption_enabled);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_false_start_enabled(sec_protocol_options_t _Nonnull options, bool false_start_enabled);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_ocsp_enabled(sec_protocol_options_t _Nonnull options, bool ocsp_enabled);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_sct_enabled(sec_protocol_options_t _Nonnull options, bool sct_enabled);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_tls_renegotiation_enabled(sec_protocol_options_t _Nonnull options, bool renegotiation_enabled);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_peer_authentication_required(sec_protocol_options_t _Nonnull options, bool peer_authentication_required);
API_UNAVAILABLE(macos, ios, watchos, tvos) void sec_protocol_options_set_peer_authentication_optional(sec_protocol_options_t _Nonnull options, bool peer_authentication_optional);
API_UNAVAILABLE(macos, ios, watchos, tvos) void sec_protocol_options_set_enable_encrypted_client_hello(sec_protocol_options_t _Nonnull options, bool enable_encrypted_client_hello);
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
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_key_update_block(sec_protocol_options_t _Nonnull options, sec_protocol_key_update_t _Nonnull key_update_block, dispatch_queue_t _Nonnull key_update_queue);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_challenge_block(sec_protocol_options_t _Nonnull options, sec_protocol_challenge_t _Nonnull challenge_block, dispatch_queue_t _Nonnull challenge_queue);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void sec_protocol_options_set_verify_block(sec_protocol_options_t _Nonnull options, sec_protocol_verify_t _Nonnull verify_block, dispatch_queue_t _Nonnull verify_block_queue);

#ifdef __cplusplus
}
#endif
