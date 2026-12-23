#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecAsn1Types.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const SecAsn1Oid CSSMOID_MD2 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_MD4 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_MD5 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_RSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_MD2WithRSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_MD4WithRSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_MD5WithRSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA1WithRSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA224WithRSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA256WithRSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA384WithRSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA512WithRSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA1WithRSA_OIW API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_RSAWithOAEP API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_OAEP_MGF1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_OAEP_ID_PSPECIFIED API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DES_CBC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_PUB_NUMBER API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_STATIC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_ONE_FLOW API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_EPHEM API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_HYBRID1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_HYBRID2 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_HYBRID_ONEFLOW API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_MQV1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_MQV2 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_STATIC_SHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_ONE_FLOW_SHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_EPHEM_SHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_HYBRID1_SHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_DH_HYBRID2_SHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_MQV1_SHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ANSI_MQV2_SHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS3 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DH API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DSA_CMS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DSA_JDK API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA1WithDSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA1WithDSA_CMS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA1WithDSA_JDK API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA224 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA256 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA384 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SHA512 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ecPublicKey API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ECDSA_WithSHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ECDSA_WithSHA224 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ECDSA_WithSHA256 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ECDSA_WithSHA384 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ECDSA_WithSHA512 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ECDSA_WithSpecified API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_HYBRID_COMPOSITE_MLDSA87_RSA3072_WithSHA512 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_HYBRID_COMPOSITE_MLDSA87_RSA3072_WithSHA512_draft_13 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_ISIGN API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_X509_BASIC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_SSL API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_LOCAL_CERT_GEN API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_CSR_GEN API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_REVOCATION_CRL API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_REVOCATION_OCSP API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_SMIME API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_EAP API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_CODE_SIGN API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_SW_UPDATE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_IP_SEC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_ICHAT API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_RESOURCE_SIGN API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_PKINIT_CLIENT API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_PKINIT_SERVER API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_CODE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_PACKAGE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_MACAPPSTORE_RECEIPT API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_APPLEID_SHARING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_TIMESTAMPING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_REVOCATION API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_PASSBOOK_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_MOBILE_STORE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_ESCROW_SERVICE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_PROFILE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_QA_PROFILE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_TEST_MOBILE_STORE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_PCS_ESCROW_SERVICE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_TP_PROVISIONING_PROFILE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_FEE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_ASC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_FEE_MD5 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_FEE_SHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_FEED API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_FEEDEXP API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_ECDSA API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_IDENTITY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_EMAIL_SIGN API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_EMAIL_ENCRYPT API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_ARCHIVE_LIST API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_ARCHIVE_STORE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_ARCHIVE_FETCH API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_ARCHIVE_REMOVE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_SHARED_SERVICES API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_VALUE_USERNAME API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_VALUE_PASSWORD API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_VALUE_HOSTNAME API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_VALUE_RENEW API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_VALUE_ASYNC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_REQ_VALUE_IS_PENDING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_DIGEST_ALG API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_ENCRYPT_ALG API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_HMAC_SHA1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_pbeWithMD2AndDES API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_pbeWithMD2AndRC2 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_pbeWithMD5AndDES API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_pbeWithMD5AndRC2 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_pbeWithSHA1AndDES API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_pbeWithSHA1AndRC2 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_PBKDF2 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_PBES2 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_PBMAC1 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_RC2_CBC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_DES_EDE3_CBC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS5_RC5_CBC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS12_pbeWithSHAAnd128BitRC4 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS12_pbeWithSHAAnd40BitRC4 API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS12_pbeWithSHAAnd3Key3DESCBC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS12_pbeWithSHAAnd2Key3DESCBC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS12_pbeWithSHAAnd128BitRC2CBC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKCS12_pbewithSHAAnd40BitRC2CBC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
