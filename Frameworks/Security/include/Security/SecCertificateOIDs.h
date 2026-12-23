#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <Availability.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kSecOIDADC_CERT_POLICY API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_CERT_POLICY API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EKU_CODE_SIGNING API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EKU_CODE_SIGNING_DEV API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EKU_ICHAT_ENCRYPTION API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EKU_ICHAT_SIGNING API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EKU_RESOURCE_SIGNING API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EKU_SYSTEM_IDENTITY API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EXTENSION API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EXTENSION_ADC_APPLE_SIGNING API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EXTENSION_ADC_DEV_SIGNING API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EXTENSION_APPLE_SIGNING API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EXTENSION_CODE_SIGNING API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EXTENSION_INTERMEDIATE_MARKER API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EXTENSION_WWDR_INTERMEDIATE API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EXTENSION_ITMS_INTERMEDIATE API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EXTENSION_AAI_INTERMEDIATE API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAPPLE_EXTENSION_APPLEID_INTERMEDIATE API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAuthorityInfoAccess API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDAuthorityKeyIdentifier API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDBasicConstraints API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDBiometricInfo API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDCSSMKeyStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDCertIssuer API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDCertificatePolicies API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDClientAuth API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDCollectiveStateProvinceName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDCollectiveStreetAddress API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDCommonName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDCountryName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDCrlDistributionPoints API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDCrlNumber API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDCrlReason API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDDOTMAC_CERT_EMAIL_ENCRYPT API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDDOTMAC_CERT_EMAIL_SIGN API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDDOTMAC_CERT_EXTENSION API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDDOTMAC_CERT_IDENTITY API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDDOTMAC_CERT_POLICY API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDDeltaCrlIndicator API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDDescription API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDEKU_IPSec API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDEmailAddress API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDEmailProtection API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDExtendedKeyUsage API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDExtendedKeyUsageAny API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDExtendedUseCodeSigning API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDGivenName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDHoldInstructionCode API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDInvalidityDate API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDIssuerAltName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDIssuingDistributionPoint API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDIssuingDistributionPoints API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDKERBv5_PKINIT_KP_CLIENT_AUTH API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDKERBv5_PKINIT_KP_KDC API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDKeyUsage API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDLocalityName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDMS_NTPrincipalName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDMicrosoftSGC API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDNameConstraints API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDNetscapeCertSequence API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDNetscapeCertType API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDNetscapeSGC API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDOCSPSigning API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDOrganizationName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDOrganizationalUnitName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDPolicyConstraints API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDPolicyMappings API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDPrivateKeyUsagePeriod API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDQC_Statements API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDSerialNumber API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDServerAuth API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDStateProvinceName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDStreetAddress API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDSubjectAltName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDSubjectDirectoryAttributes API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDSubjectEmailAddress API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDSubjectInfoAccess API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDSubjectKeyIdentifier API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDSubjectPicture API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDSubjectSignatureBitmap API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDSurname API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDTimeStamping API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDTitle API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDUseExemptions API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1CertificateIssuerUniqueId API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1CertificateSubjectUniqueId API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1IssuerName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1IssuerNameCStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1IssuerNameLDAP API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1IssuerNameStd API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SerialNumber API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1Signature API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SignatureAlgorithm API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SignatureAlgorithmParameters API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SignatureAlgorithmTBS API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SignatureCStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SignatureStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SubjectName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SubjectNameCStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SubjectNameLDAP API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SubjectNameStd API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SubjectPublicKey API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SubjectPublicKeyAlgorithm API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SubjectPublicKeyAlgorithmParameters API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1SubjectPublicKeyCStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1ValidityNotAfter API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1ValidityNotBefore API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V1Version API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3Certificate API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3CertificateCStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3CertificateExtensionCStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3CertificateExtensionCritical API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3CertificateExtensionId API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3CertificateExtensionStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3CertificateExtensionType API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3CertificateExtensionValue API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3CertificateExtensionsCStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3CertificateExtensionsStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3CertificateNumberOfExtensions API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3SignedCertificate API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDX509V3SignedCertificateCStruct API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecOIDSRVName API_AVAILABLE(macos(10.8));

#ifdef __cplusplus
}
#endif
#endif
