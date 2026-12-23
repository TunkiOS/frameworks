#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/cssmconfig.h>
#include <Security/cssmtype.h>
#include <Security/oidsbase.h>

#define INTEL_X509V2_CRL_R08 INTEL_SEC_FORMATS, 2, 1
#define INTEL_X509V2_CRL_R08_LENGTH INTEL_SEC_FORMATS_LENGTH+2

#ifdef __cplusplus
extern "C" {
#endif

extern const SecAsn1Oid CSSMOID_X509V2CRLSignedCrlStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLSignedCrlCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLTbsCertListStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLTbsCertListCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLVersion API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLIssuerStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLIssuerNameCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLIssuerNameLDAP API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLThisUpdate API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLNextUpdate API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLRevokedCertificatesStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLRevokedCertificatesCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLNumberOfRevokedCertEntries API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLRevokedEntryStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLRevokedEntryCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLRevokedEntrySerialNumber API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V1CRLRevokedEntryRevocationDate API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLRevokedEntryAllExtensionsStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLRevokedEntryAllExtensionsCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLRevokedEntryNumberOfExtensions API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLRevokedEntrySingleExtensionStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLRevokedEntrySingleExtensionCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLRevokedEntryExtensionId API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLRevokedEntryExtensionCritical API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLRevokedEntryExtensionType API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLRevokedEntryExtensionValue API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLAllExtensionsStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLAllExtensionsCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLNumberOfExtensions API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLSingleExtensionStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLSingleExtensionCStruct API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLExtensionId API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLExtensionCritical API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_X509V2CRLExtensionType API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKIX_OCSP API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKIX_OCSP_BASIC API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKIX_OCSP_NONCE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKIX_OCSP_CRL API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKIX_OCSP_RESPONSE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKIX_OCSP_NOCHECK API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKIX_OCSP_ARCHIVE_CUTOFF API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const SecAsn1Oid CSSMOID_PKIX_OCSP_SERVICE_LOCATOR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
