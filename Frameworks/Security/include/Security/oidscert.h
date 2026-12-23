#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/cssmconfig.h>
#include <Security/cssmtype.h>
#include <Security/oidsbase.h>

#define INTEL_X509V3_CERT_R08 INTEL_SEC_FORMATS, 1, 1
#define INTEL_X509V3_CERT_R08_LENGTH INTEL_SEC_FORMATS_LENGTH + 2
#define INTEL_X509V3_CERT_PRIVATE_EXTENSIONS INTEL_X509V3_CERT_R08, 50
#define INTEL_X509V3_CERT_PRIVATE_EXTENSIONS_LENGTH INTEL_X509V3_CERT_R08_LENGTH + 1
#define INTEL_X509V3_SIGN_R08 INTEL_SEC_FORMATS, 3, 2
#define INTEL_X509V3_SIGN_R08_LENGTH INTEL_SEC_FORMATS_LENGTH + 2
#define INTEL_X509_C_DATATYPE 1
#define INTEL_X509_LDAPSTRING_DATATYPE 2

#ifdef __cplusplus
extern "C" {
#endif

extern const SecAsn1Oid CSSMOID_X509V3SignedCertificate API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3SignedCertificateCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3Certificate API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3CertificateCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1Version API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SerialNumber API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1IssuerName API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1IssuerNameStd API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1IssuerNameCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1IssuerNameLDAP API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1ValidityNotBefore API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1ValidityNotAfter API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SubjectName API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SubjectNameStd API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SubjectNameCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SubjectNameLDAP API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_CSSMKeyStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SubjectPublicKeyCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SubjectPublicKeyAlgorithm API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SubjectPublicKeyAlgorithmParameters API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SubjectPublicKey API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CertificateIssuerUniqueId API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CertificateSubjectUniqueId API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3CertificateExtensionsStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3CertificateExtensionsCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3CertificateNumberOfExtensions API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3CertificateExtensionStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3CertificateExtensionCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3CertificateExtensionId API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3CertificateExtensionCritical API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3CertificateExtensionType API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V3CertificateExtensionValue API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SignatureStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SignatureCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SignatureAlgorithm API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SignatureAlgorithmTBS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1SignatureAlgorithmParameters API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1Signature API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SubjectSignatureBitmap API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SubjectPicture API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SubjectEmailAddress API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_UseExemptions API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SubjectDirectoryAttributes API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SubjectKeyIdentifier API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_KeyUsage API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PrivateKeyUsagePeriod API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SubjectAltName API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_IssuerAltName API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_BasicConstraints API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_CrlNumber API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_CrlReason API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_HoldInstructionCode API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_InvalidityDate API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DeltaCrlIndicator API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_IssuingDistributionPoint API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_IssuingDistributionPoints API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_CertIssuer API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_NameConstraints API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_CrlDistributionPoints API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_CertificatePolicies API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PolicyMappings API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PolicyConstraints API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_AuthorityKeyIdentifier API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ExtendedKeyUsage API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_InhibitAnyPolicy API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_AuthorityInfoAccess API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_BiometricInfo API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_QC_Statements API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_SubjectInfoAccess API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ExtendedKeyUsageAny API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ServerAuth API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ClientAuth API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ExtendedUseCodeSigning API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_EmailProtection API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_TimeStamping API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_OCSPSigning API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_KERBv5_PKINIT_KP_CLIENT_AUTH API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_KERBv5_PKINIT_KP_KDC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_EKU_IPSec API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_EXTENSION API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_IDENTITY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_EMAIL_SIGN API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_EMAIL_ENCRYPT API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_CERT_POLICY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_DOTMAC_CERT_POLICY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_ADC_CERT_POLICY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_MACAPPSTORE_CERT_POLICY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_MACAPPSTORE_RECEIPT_CERT_POLICY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLEID_CERT_POLICY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLEID_SHARING_CERT_POLICY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_MOBILE_STORE_SIGNING_POLICY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_TEST_MOBILE_STORE_SIGNING_POLICY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EKU_CODE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EKU_CODE_SIGNING_DEV API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EKU_RESOURCE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EKU_ICHAT_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EKU_ICHAT_ENCRYPTION API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EKU_SYSTEM_IDENTITY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EKU_PASSBOOK_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EKU_PROFILE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EKU_QA_PROFILE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_CODE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_APPLE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_ADC_DEV_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_ADC_APPLE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_PASSBOOK_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_MACAPPSTORE_RECEIPT API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_INTERMEDIATE_MARKER API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_WWDR_INTERMEDIATE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_ITMS_INTERMEDIATE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_AAI_INTERMEDIATE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_APPLEID_INTERMEDIATE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_APPLEID_SHARING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_SYSINT2_INTERMEDIATE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_DEVELOPER_AUTHENTICATION API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_SERVER_AUTHENTICATION API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_ESCROW_SERVICE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_APPLE_EXTENSION_PROVISIONING_PROFILE_SIGNING API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_NetscapeCertType API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_NetscapeCertSequence API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_NetscapeSGC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_MicrosoftSGC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#define CE_NCT_SSL_Client 0x8000
#define CE_NCT_SSL_Server 0x4000
#define CE_NCT_SMIME 0x2000
#define CE_NCT_ObjSign 0x1000
#define CE_NCT_Reserved 0x0800
#define CE_NCT_SSL_CA 0x0400
#define CE_NCT_SMIME_CA 0x0200
#define CE_NCT_ObjSignCA 0x0100

#ifdef __cplusplus
}
#endif
#endif
