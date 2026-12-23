#pragma once
#include <os/availability.h>
#include <Security/SecProtocolObject.h>
#include <Security/SecTrust.h>
#include <Security/SecCertificate.h>
#include <Security/SecIdentity.h>
#include <Security/CipherSuite.h>
#include <Security/SecBase.h>
#ifdef __OBJC__

@protocol OS_sec_trust <NSObject>
@end

typedef NSObject<OS_sec_trust> *sec_trust_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct sec_trust;
typedef struct sec_trust *sec_trust_t;
#else

@protocol OS_sec_identity <NSObject>
@end

typedef NSObject<OS_sec_identity> *sec_identity_t __attribute__((objc_independent_class));
#endif
#ifndef __OBJC__
struct sec_identity;
typedef struct sec_identity *sec_identity_t;
#else

@protocol OS_sec_certificate <NSObject>
@end

typedef NSObject<OS_sec_certificate> *sec_certificate_t __attribute__((objc_independent_class));
#endif
#ifndef __OBJC__
struct sec_certificate;
typedef struct sec_certificate *sec_certificate_t;
#else
enum __attribute__((enum_extensibility(open))) tls_protocol_version_t : uint16_t;
typedef enum tls_protocol_version_t tls_protocol_version_t API_AVAILABLE(macos(10.15));

enum tls_protocol_version_t : uint16_t {
    /// TLS 1.0.
    tls_protocol_version_TLSv10 __attribute__((swift_name("TLSv10"))) API_DEPRECATED("No longer supported.", ios(13.0, 15.0), macos(10.15, 12.0)) = 769,
    /// TLS 1.1.
    tls_protocol_version_TLSv11 __attribute__((swift_name("TLSv11"))) API_DEPRECATED("No longer supported.", ios(13.0, 15.0), macos(10.15, 12.0)) = 770,
    /// TLS 1.2.
    tls_protocol_version_TLSv12 __attribute__((swift_name("TLSv12"))) = 771,
    /// TLS 1.3.
    tls_protocol_version_TLSv13 __attribute__((swift_name("TLSv13"))) = 772,
    /// DTLS 1.0.
    tls_protocol_version_DTLSv10 __attribute__((swift_name("DTLSv10"))) API_DEPRECATED("No longer supported.", ios(13.0, 15.0), macos(10.15, 12.0)) = 65279,
    /// DTLS 1.2.
    tls_protocol_version_DTLSv12 __attribute__((swift_name("DTLSv12"))) = 65277
};
#endif
#ifndef __OBJC__
typedef uint16_t tls_protocol_version_t API_AVAILABLE(macos(10.15));

enum {
    /// TLS 1.0.
    tls_protocol_version_TLSv10 __attribute__((swift_name("TLSv10"))) API_DEPRECATED("No longer supported.", ios(13.0, 15.0), macos(10.15, 12.0)) = 769,
    /// TLS 1.1.
    tls_protocol_version_TLSv11 __attribute__((swift_name("TLSv11"))) API_DEPRECATED("No longer supported.", ios(13.0, 15.0), macos(10.15, 12.0)) = 770,
    /// TLS 1.2.
    tls_protocol_version_TLSv12 __attribute__((swift_name("TLSv12"))) = 771,
    /// TLS 1.3.
    tls_protocol_version_TLSv13 __attribute__((swift_name("TLSv13"))) = 772,
    /// DTLS 1.0.
    tls_protocol_version_DTLSv10 __attribute__((swift_name("DTLSv10"))) API_DEPRECATED("No longer supported.", ios(13.0, 15.0), macos(10.15, 12.0)) = 65279,
    /// DTLS 1.2.
    tls_protocol_version_DTLSv12 __attribute__((swift_name("DTLSv12"))) = 65277
};
#else
enum __attribute__((enum_extensibility(open))) tls_ciphersuite_t : uint16_t;
typedef enum tls_ciphersuite_t tls_ciphersuite_t;

enum tls_ciphersuite_t : uint16_t {
    tls_ciphersuite_RSA_WITH_3DES_EDE_CBC_SHA API_DEPRECATED("No longer supported.", macos(10.15, 15.0)) __attribute__((swift_name("RSA_WITH_3DES_EDE_CBC_SHA"))) = 10,
    tls_ciphersuite_RSA_WITH_AES_128_CBC_SHA __attribute__((swift_name("RSA_WITH_AES_128_CBC_SHA"))) = 47,
    tls_ciphersuite_RSA_WITH_AES_256_CBC_SHA __attribute__((swift_name("RSA_WITH_AES_256_CBC_SHA"))) = 53,
    tls_ciphersuite_RSA_WITH_AES_128_GCM_SHA256 __attribute__((swift_name("RSA_WITH_AES_128_GCM_SHA256"))) = 156,
    tls_ciphersuite_RSA_WITH_AES_256_GCM_SHA384 __attribute__((swift_name("RSA_WITH_AES_256_GCM_SHA384"))) = 157,
    tls_ciphersuite_RSA_WITH_AES_128_CBC_SHA256 __attribute__((swift_name("RSA_WITH_AES_128_CBC_SHA256"))) = 60,
    tls_ciphersuite_RSA_WITH_AES_256_CBC_SHA256 __attribute__((swift_name("RSA_WITH_AES_256_CBC_SHA256"))) = 61,
    tls_ciphersuite_ECDHE_ECDSA_WITH_3DES_EDE_CBC_SHA API_DEPRECATED("No longer supported.", macos(10.15, 15.0)) __attribute__((swift_name("ECDHE_ECDSA_WITH_3DES_EDE_CBC_SHA"))) = 49160,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_128_CBC_SHA __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_128_CBC_SHA"))) = 49161,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_256_CBC_SHA __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_256_CBC_SHA"))) = 49162,
    tls_ciphersuite_ECDHE_RSA_WITH_3DES_EDE_CBC_SHA API_DEPRECATED("No longer supported.", macos(10.15, 15.0)) __attribute__((swift_name("ECDHE_RSA_WITH_3DES_EDE_CBC_SHA"))) = 49170,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_128_CBC_SHA __attribute__((swift_name("ECDHE_RSA_WITH_AES_128_CBC_SHA"))) = 49171,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_256_CBC_SHA __attribute__((swift_name("ECDHE_RSA_WITH_AES_256_CBC_SHA"))) = 49172,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_128_CBC_SHA256 __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_128_CBC_SHA256"))) = 49187,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_256_CBC_SHA384 __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_256_CBC_SHA384"))) = 49188,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_128_CBC_SHA256 __attribute__((swift_name("ECDHE_RSA_WITH_AES_128_CBC_SHA256"))) = 49191,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_256_CBC_SHA384 __attribute__((swift_name("ECDHE_RSA_WITH_AES_256_CBC_SHA384"))) = 49192,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256 __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_128_GCM_SHA256"))) = 49195,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384 __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_256_GCM_SHA384"))) = 49196,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_128_GCM_SHA256 __attribute__((swift_name("ECDHE_RSA_WITH_AES_128_GCM_SHA256"))) = 49199,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_256_GCM_SHA384 __attribute__((swift_name("ECDHE_RSA_WITH_AES_256_GCM_SHA384"))) = 49200,
    tls_ciphersuite_ECDHE_RSA_WITH_CHACHA20_POLY1305_SHA256 __attribute__((swift_name("ECDHE_RSA_WITH_CHACHA20_POLY1305_SHA256"))) = 52392,
    tls_ciphersuite_ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256 __attribute__((swift_name("ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256"))) = 52393,
    tls_ciphersuite_AES_128_GCM_SHA256 __attribute__((swift_name("AES_128_GCM_SHA256"))) = 4865,
    tls_ciphersuite_AES_256_GCM_SHA384 __attribute__((swift_name("AES_256_GCM_SHA384"))) = 4866,
    tls_ciphersuite_CHACHA20_POLY1305_SHA256 __attribute__((swift_name("CHACHA20_POLY1305_SHA256"))) = 4867
};
#endif
#ifndef __OBJC__
typedef uint16_t tls_ciphersuite_t;

enum {
    tls_ciphersuite_RSA_WITH_3DES_EDE_CBC_SHA API_DEPRECATED("No longer supported.", macos(10.15, 15.0)) __attribute__((swift_name("RSA_WITH_3DES_EDE_CBC_SHA"))) = 10,
    tls_ciphersuite_RSA_WITH_AES_128_CBC_SHA __attribute__((swift_name("RSA_WITH_AES_128_CBC_SHA"))) = 47,
    tls_ciphersuite_RSA_WITH_AES_256_CBC_SHA __attribute__((swift_name("RSA_WITH_AES_256_CBC_SHA"))) = 53,
    tls_ciphersuite_RSA_WITH_AES_128_GCM_SHA256 __attribute__((swift_name("RSA_WITH_AES_128_GCM_SHA256"))) = 156,
    tls_ciphersuite_RSA_WITH_AES_256_GCM_SHA384 __attribute__((swift_name("RSA_WITH_AES_256_GCM_SHA384"))) = 157,
    tls_ciphersuite_RSA_WITH_AES_128_CBC_SHA256 __attribute__((swift_name("RSA_WITH_AES_128_CBC_SHA256"))) = 60,
    tls_ciphersuite_RSA_WITH_AES_256_CBC_SHA256 __attribute__((swift_name("RSA_WITH_AES_256_CBC_SHA256"))) = 61,
    tls_ciphersuite_ECDHE_ECDSA_WITH_3DES_EDE_CBC_SHA API_DEPRECATED("No longer supported.", macos(10.15, 15.0)) __attribute__((swift_name("ECDHE_ECDSA_WITH_3DES_EDE_CBC_SHA"))) = 49160,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_128_CBC_SHA __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_128_CBC_SHA"))) = 49161,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_256_CBC_SHA __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_256_CBC_SHA"))) = 49162,
    tls_ciphersuite_ECDHE_RSA_WITH_3DES_EDE_CBC_SHA API_DEPRECATED("No longer supported.", macos(10.15, 15.0)) __attribute__((swift_name("ECDHE_RSA_WITH_3DES_EDE_CBC_SHA"))) = 49170,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_128_CBC_SHA __attribute__((swift_name("ECDHE_RSA_WITH_AES_128_CBC_SHA"))) = 49171,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_256_CBC_SHA __attribute__((swift_name("ECDHE_RSA_WITH_AES_256_CBC_SHA"))) = 49172,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_128_CBC_SHA256 __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_128_CBC_SHA256"))) = 49187,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_256_CBC_SHA384 __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_256_CBC_SHA384"))) = 49188,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_128_CBC_SHA256 __attribute__((swift_name("ECDHE_RSA_WITH_AES_128_CBC_SHA256"))) = 49191,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_256_CBC_SHA384 __attribute__((swift_name("ECDHE_RSA_WITH_AES_256_CBC_SHA384"))) = 49192,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256 __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_128_GCM_SHA256"))) = 49195,
    tls_ciphersuite_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384 __attribute__((swift_name("ECDHE_ECDSA_WITH_AES_256_GCM_SHA384"))) = 49196,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_128_GCM_SHA256 __attribute__((swift_name("ECDHE_RSA_WITH_AES_128_GCM_SHA256"))) = 49199,
    tls_ciphersuite_ECDHE_RSA_WITH_AES_256_GCM_SHA384 __attribute__((swift_name("ECDHE_RSA_WITH_AES_256_GCM_SHA384"))) = 49200,
    tls_ciphersuite_ECDHE_RSA_WITH_CHACHA20_POLY1305_SHA256 __attribute__((swift_name("ECDHE_RSA_WITH_CHACHA20_POLY1305_SHA256"))) = 52392,
    tls_ciphersuite_ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256 __attribute__((swift_name("ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256"))) = 52393,
    tls_ciphersuite_AES_128_GCM_SHA256 __attribute__((swift_name("AES_128_GCM_SHA256"))) = 4865,
    tls_ciphersuite_AES_256_GCM_SHA384 __attribute__((swift_name("AES_256_GCM_SHA384"))) = 4866,
    tls_ciphersuite_CHACHA20_POLY1305_SHA256 __attribute__((swift_name("CHACHA20_POLY1305_SHA256"))) = 4867
};
#else
enum __attribute__((enum_extensibility(open))) tls_ciphersuite_group_t : uint16_t;
typedef enum tls_ciphersuite_group_t tls_ciphersuite_group_t API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0), visionos(1.0));

enum tls_ciphersuite_group_t : uint16_t {
    tls_ciphersuite_group_default,
    tls_ciphersuite_group_compatibility,
    tls_ciphersuite_group_legacy,
    tls_ciphersuite_group_ats,
    tls_ciphersuite_group_ats_compatibility,
    tls_ciphersuite_group_ats_fcp_v2_1 API_AVAILABLE(macos(26.5), ios(26.5), tvos(26.5), watchos(26.5), visionos(26.5))
};
#endif
#ifndef __OBJC__
typedef uint16_t tls_ciphersuite_group_t API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0), visionos(1.0));

enum {
    tls_ciphersuite_group_default,
    tls_ciphersuite_group_compatibility,
    tls_ciphersuite_group_legacy,
    tls_ciphersuite_group_ats,
    tls_ciphersuite_group_ats_compatibility,
    tls_ciphersuite_group_ats_fcp_v2_1 API_AVAILABLE(macos(26.5), ios(26.5), tvos(26.5), watchos(26.5), visionos(26.5))
};
#else
enum __attribute__((enum_extensibility(open))) SSLProtocol : int;
typedef enum SSLProtocol SSLProtocol;

enum SSLProtocol : int {
    /// No version is known.
    kSSLProtocolUnknown API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 0,
    /// TLS 1.0.
    kTLSProtocol1 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 4,
    /// TLS 1.1.
    kTLSProtocol11 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 7,
    /// TLS 1.2.
    kTLSProtocol12 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 8,
    /// DTLS 1.0.
    kDTLSProtocol1 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 9,
    /// TLS 1.3.
    kTLSProtocol13 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 10,
    /// DTLS 1.2.
    kDTLSProtocol12 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 11,
    /// The highest version there is.
    kTLSProtocolMaxSupported API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 999,
    /// SSL 2, which can't be used.
    kSSLProtocol2 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 1,
    /// SSL 3, which can't be used.
    kSSLProtocol3 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 2,
    kSSLProtocol3Only API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 3,
    kTLSProtocol1Only API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 5,
    kSSLProtocolAll API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 6
};
#endif
#ifndef __OBJC__
typedef int SSLProtocol;

enum {
    /// No version is known.
    kSSLProtocolUnknown API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 0,
    /// TLS 1.0.
    kTLSProtocol1 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 4,
    /// TLS 1.1.
    kTLSProtocol11 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 7,
    /// TLS 1.2.
    kTLSProtocol12 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 8,
    /// DTLS 1.0.
    kDTLSProtocol1 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 9,
    /// TLS 1.3.
    kTLSProtocol13 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 10,
    /// DTLS 1.2.
    kDTLSProtocol12 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 11,
    /// The highest version there is.
    kTLSProtocolMaxSupported API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 999,
    /// SSL 2, which can't be used.
    kSSLProtocol2 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 1,
    /// SSL 3, which can't be used.
    kSSLProtocol3 API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 2,
    kSSLProtocol3Only API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 3,
    kTLSProtocol1Only API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 5,
    kSSLProtocolAll API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 6
};
#endif
/// Makes an object for TLS of a trust.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) sec_trust_t _Nullable sec_trust_create(SecTrustRef _Nonnull trust);
/// Gives the trust in an object for TLS.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) SecTrustRef _Nonnull sec_trust_copy_ref(sec_trust_t _Nonnull trust);
/// Makes an object for TLS of an identity.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) sec_identity_t _Nullable sec_identity_create(SecIdentityRef _Nonnull identity);
/// Makes an object for TLS of an identity and the certificates to send with it.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) sec_identity_t _Nullable sec_identity_create_with_certificates(SecIdentityRef _Nonnull identity, CFArrayRef _Nonnull certificates);
/// Calls a block with each certificate to send with an identity. False says that none were set.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool sec_identity_access_certificates(sec_identity_t _Nonnull identity, void (^ _Nonnull handler)(sec_certificate_t _Nonnull));
/// Gives the identity in an object for TLS.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) SecIdentityRef _Nullable sec_identity_copy_ref(sec_identity_t _Nonnull identity);
/// Gives the certificates to send with an identity, or NULL if none were set.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) CFArrayRef _Nullable sec_identity_copy_certificates_ref(sec_identity_t _Nonnull identity);
/// Makes an object for TLS of a certificate.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) sec_certificate_t _Nullable sec_certificate_create(SecCertificateRef _Nonnull certificate);
/// Gives the certificate in an object for TLS.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) SecCertificateRef _Nonnull sec_certificate_copy_ref(sec_certificate_t _Nonnull certificate);

#ifdef __cplusplus
}
#endif
