#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <libDER/DERItem.h>
#include <stdint.h>
#include <string.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const DERItem oidRsa;
extern const DERItem oidMd2Rsa;
extern const DERItem oidMd4Rsa;
extern const DERItem oidMd5Rsa;
extern const DERItem oidSha1Rsa;
extern const DERItem oidSha256Rsa;
extern const DERItem oidSha384Rsa;
extern const DERItem oidSha512Rsa;
extern const DERItem oidSha224Rsa;
extern const DERItem oidEcPubKey;
extern const DERItem oidSha1Ecdsa;
extern const DERItem oidSha224Ecdsa;
extern const DERItem oidSha256Ecdsa;
extern const DERItem oidSha384Ecdsa;
extern const DERItem oidSha512Ecdsa;
extern const DERItem oidSha1Dsa;
extern const DERItem oidMd2;
extern const DERItem oidMd4;
extern const DERItem oidMd5;
extern const DERItem oidSha1;
extern const DERItem oidSha1DsaOIW;
extern const DERItem oidSha1DsaCommonOIW;
extern const DERItem oidSha1RsaOIW;
extern const DERItem oidSha256;
extern const DERItem oidSha384;
extern const DERItem oidSha512;
extern const DERItem oidSha224;
extern const DERItem oidFee;
extern const DERItem oidMd5Fee;
extern const DERItem oidSha1Fee;
extern const DERItem oidEcPrime192v1;
extern const DERItem oidEcPrime256v1;
extern const DERItem oidAnsip384r1;
extern const DERItem oidAnsip521r1;
extern const DERItem oidSubjectKeyIdentifier;
extern const DERItem oidKeyUsage;
extern const DERItem oidPrivateKeyUsagePeriod;
extern const DERItem oidSubjectAltName;
extern const DERItem oidIssuerAltName;
extern const DERItem oidBasicConstraints;
extern const DERItem oidNameConstraints;
extern const DERItem oidCrlDistributionPoints;
extern const DERItem oidCertificatePolicies;
extern const DERItem oidAnyPolicy;
extern const DERItem oidPolicyMappings;
extern const DERItem oidAuthorityKeyIdentifier;
extern const DERItem oidPolicyConstraints;
extern const DERItem oidExtendedKeyUsage;
extern const DERItem oidAnyExtendedKeyUsage;
extern const DERItem oidInhibitAnyPolicy;
extern const DERItem oidAuthorityInfoAccess;
extern const DERItem oidSubjectInfoAccess;
extern const DERItem oidAdOCSP;
extern const DERItem oidAdCAIssuer;
extern const DERItem oidNetscapeCertType;
extern const DERItem oidEntrustVersInfo;
extern const DERItem oidMSNTPrincipalName;
extern const DERItem oidQtCps;
extern const DERItem oidQtUNotice;
extern const DERItem oidCommonName;
extern const DERItem oidCountryName;
extern const DERItem oidLocalityName;
extern const DERItem oidStateOrProvinceName;
extern const DERItem oidOrganizationName;
extern const DERItem oidOrganizationalUnitName;
extern const DERItem oidDescription;
extern const DERItem oidEmailAddress;
extern const DERItem oidFriendlyName;
extern const DERItem oidLocalKeyId;
extern const DERItem oidExtendedKeyUsageServerAuth;
extern const DERItem oidExtendedKeyUsageClientAuth;
extern const DERItem oidExtendedKeyUsageCodeSigning;
extern const DERItem oidExtendedKeyUsageEmailProtection;
extern const DERItem oidExtendedKeyUsageTimeStamping;
extern const DERItem oidExtendedKeyUsageOCSPSigning;
extern const DERItem oidExtendedKeyUsageIPSec;
extern const DERItem oidExtendedKeyUsageMicrosoftSGC;
extern const DERItem oidExtendedKeyUsageNetscapeSGC;
extern const DERItem oidGoogleEmbeddedSignedCertificateTimestamp;
extern const DERItem oidGoogleOCSPSignedCertificateTimestamp;

#ifdef __cplusplus
}
#endif
#endif
