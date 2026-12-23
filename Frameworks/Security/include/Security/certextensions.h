#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecBase.h>
#include <Security/cssmtype.h>
#include <Security/x509defs.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __CE_GeneralNameType {
    GNT_OtherName = 0,
    GNT_RFC822Name,
    GNT_DNSName,
    GNT_X400Address,
    GNT_DirectoryName,
    GNT_EdiPartyName,
    GNT_URI,
    GNT_IPAddress,
    GNT_RegisteredID
};
typedef enum __CE_GeneralNameType CE_GeneralNameType;

#define SecCEGeneralNameType CE_GeneralNameType

struct __CE_OtherName {
    SecAsn1Oid typeId;
    SecAsn1Item value;
};
typedef struct __CE_OtherName CE_OtherName API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_GeneralName {
    CE_GeneralNameType nameType;
    CSSM_BOOL berEncoded;
    SecAsn1Item name;
};
typedef struct __CE_GeneralName CE_GeneralName API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_GeneralNames {
    uint32 numNames;
    CE_GeneralName *generalName;
};
typedef struct __CE_GeneralNames CE_GeneralNames API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_AuthorityKeyID {
    CSSM_BOOL keyIdentifierPresent;
    SecAsn1Item keyIdentifier;
    CSSM_BOOL generalNamesPresent;
    CE_GeneralNames *generalNames;
    CSSM_BOOL serialNumberPresent;
    SecAsn1Item serialNumber;
};
typedef struct __CE_AuthorityKeyID CE_AuthorityKeyID API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef SecAsn1Item CE_SubjectKeyID API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef uint16 CE_KeyUsage API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#define CE_KU_DigitalSignature 0x8000
#define CE_KU_NonRepudiation 0x4000
#define CE_KU_KeyEncipherment 0x2000
#define CE_KU_DataEncipherment 0x1000
#define CE_KU_KeyAgreement 0x0800
#define CE_KU_KeyCertSign 0x0400
#define CE_KU_CRLSign 0x0200
#define CE_KU_EncipherOnly 0x0100
#define CE_KU_DecipherOnly 0x0080

typedef uint32 CE_CrlReason API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#define CE_CR_Unspecified 0
#define CE_CR_KeyCompromise 1
#define CE_CR_CACompromise 2
#define CE_CR_AffiliationChanged 3
#define CE_CR_Superseded 4
#define CE_CR_CessationOfOperation 5
#define CE_CR_CertificateHold 6
#define CE_CR_RemoveFromCRL 8

struct __CE_ExtendedKeyUsage {
    uint32 numPurposes;
    CSSM_OID_PTR purposes;
};
typedef struct __CE_ExtendedKeyUsage CE_ExtendedKeyUsage;

struct __CE_BasicConstraints {
    CSSM_BOOL cA;
    CSSM_BOOL pathLenConstraintPresent;
    uint32 pathLenConstraint;
};
typedef struct __CE_BasicConstraints CE_BasicConstraints API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_PolicyQualifierInfo {
    SecAsn1Oid policyQualifierId;
    SecAsn1Item qualifier;
};
typedef struct __CE_PolicyQualifierInfo CE_PolicyQualifierInfo API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_PolicyInformation {
    SecAsn1Oid certPolicyId;
    uint32 numPolicyQualifiers;
    CE_PolicyQualifierInfo *policyQualifiers;
};
typedef struct __CE_PolicyInformation CE_PolicyInformation API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_CertPolicies {
    uint32 numPolicies;
    CE_PolicyInformation *policies;
};
typedef struct __CE_CertPolicies CE_CertPolicies API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef uint16 CE_NetscapeCertType API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef uint8 CE_CrlDistReasonFlags API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#define CE_CD_Unspecified 0x80
#define CE_CD_KeyCompromise 0x40
#define CE_CD_CACompromise 0x20
#define CE_CD_AffiliationChanged 0x10
#define CE_CD_Superseded 0x08
#define CE_CD_CessationOfOperation 0x04
#define CE_CD_CertificateHold 0x02

enum __CE_CrlDistributionPointNameType {
    CE_CDNT_FullName,
    CE_CDNT_NameRelativeToCrlIssuer
};
typedef enum __CE_CrlDistributionPointNameType CE_CrlDistributionPointNameType API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_DistributionPointName {
    CE_CrlDistributionPointNameType nameType;
    union {
        CE_GeneralNames *fullName;
        CSSM_X509_RDN_PTR rdn;
    } dpn;
};
typedef struct __CE_DistributionPointName CE_DistributionPointName API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_CRLDistributionPoint {
    CE_DistributionPointName *distPointName;
    CSSM_BOOL reasonsPresent;
    CE_CrlDistReasonFlags reasons;
    CE_GeneralNames *crlIssuer;
};
typedef struct __CE_CRLDistributionPoint CE_CRLDistributionPoint API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_CRLDistPointsSyntax {
    uint32 numDistPoints;
    CE_CRLDistributionPoint *distPoints;
};
typedef struct __CE_CRLDistPointsSyntax CE_CRLDistPointsSyntax API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_AccessDescription {
    SecAsn1Oid accessMethod;
    CE_GeneralName accessLocation;
};
typedef struct __CE_AccessDescription CE_AccessDescription API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_AuthorityInfoAccess {
    uint32 numAccessDescriptions;
    CE_AccessDescription *accessDescriptions;
};
typedef struct __CE_AuthorityInfoAccess CE_AuthorityInfoAccess API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef CE_GeneralNames CE_NameRegistrationAuthorities API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_SemanticsInformation {
    SecAsn1Oid *semanticsIdentifier;
    CE_NameRegistrationAuthorities *nameRegistrationAuthorities;
};
typedef struct __CE_SemanticsInformation CE_SemanticsInformation API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_QC_Statement {
    SecAsn1Oid statementId;
    CE_SemanticsInformation *semanticsInfo;
    SecAsn1Item *otherInfo;
};
typedef struct __CE_QC_Statement CE_QC_Statement API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_QC_Statements {
    uint32 numQCStatements;
    CE_QC_Statement *qcStatements;
};
typedef struct __CE_QC_Statements CE_QC_Statements API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef uint32 CE_CrlNumber;
typedef uint32 CE_DeltaCrl;

struct __CE_IssuingDistributionPoint {
    CE_DistributionPointName *distPointName;
    CSSM_BOOL onlyUserCertsPresent;
    CSSM_BOOL onlyUserCerts;
    CSSM_BOOL onlyCACertsPresent;
    CSSM_BOOL onlyCACerts;
    CSSM_BOOL onlySomeReasonsPresent;
    CE_CrlDistReasonFlags onlySomeReasons;
    CSSM_BOOL indirectCrlPresent;
    CSSM_BOOL indirectCrl;
};
typedef struct __CE_IssuingDistributionPoint CE_IssuingDistributionPoint API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_GeneralSubtree {
    CE_GeneralNames *base;
    uint32 minimum;
    CSSM_BOOL maximumPresent;
    uint32 maximum;
};
typedef struct __CE_GeneralSubtree CE_GeneralSubtree API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_GeneralSubtrees {
    uint32 numSubtrees;
    CE_GeneralSubtree *subtrees;
};
typedef struct __CE_GeneralSubtrees CE_GeneralSubtrees API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_NameConstraints {
    CE_GeneralSubtrees *permitted;
    CE_GeneralSubtrees *excluded;
};
typedef struct __CE_NameConstraints CE_NameConstraints API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_PolicyMapping {
    SecAsn1Oid issuerDomainPolicy;
    SecAsn1Oid subjectDomainPolicy;
};
typedef struct __CE_PolicyMapping CE_PolicyMapping API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_PolicyMappings {
    uint32 numPolicyMappings;
    CE_PolicyMapping *policyMappings;
};
typedef struct __CE_PolicyMappings CE_PolicyMappings API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_PolicyConstraints {
    CSSM_BOOL requireExplicitPolicyPresent;
    uint32 requireExplicitPolicy;
    CSSM_BOOL inhibitPolicyMappingPresent;
    uint32 inhibitPolicyMapping;
};
typedef struct __CE_PolicyConstraints CE_PolicyConstraints API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef uint32 CE_InhibitAnyPolicy API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

enum __CE_DataType {
    DT_AuthorityKeyID,
    DT_SubjectKeyID,
    DT_KeyUsage,
    DT_SubjectAltName,
    DT_IssuerAltName,
    DT_ExtendedKeyUsage,
    DT_BasicConstraints,
    DT_CertPolicies,
    DT_NetscapeCertType,
    DT_CrlNumber,
    DT_DeltaCrl,
    DT_CrlReason,
    DT_CrlDistributionPoints,
    DT_IssuingDistributionPoint,
    DT_AuthorityInfoAccess,
    DT_Other,
    DT_QC_Statements,
    DT_NameConstraints,
    DT_PolicyMappings,
    DT_PolicyConstraints,
    DT_InhibitAnyPolicy
};
typedef enum __CE_DataType CE_DataType;

typedef union {
    CE_AuthorityKeyID authorityKeyID;
    CE_SubjectKeyID subjectKeyID;
    CE_KeyUsage keyUsage;
    CE_GeneralNames subjectAltName;
    CE_GeneralNames issuerAltName;
    CE_ExtendedKeyUsage extendedKeyUsage;
    CE_BasicConstraints basicConstraints;
    CE_CertPolicies certPolicies;
    CE_NetscapeCertType netscapeCertType;
    CE_CrlNumber crlNumber;
    CE_DeltaCrl deltaCrl;
    CE_CrlReason crlReason;
    CE_CRLDistPointsSyntax crlDistPoints;
    CE_IssuingDistributionPoint issuingDistPoint;
    CE_AuthorityInfoAccess authorityInfoAccess;
    CE_QC_Statements qualifiedCertStatements;
    CE_NameConstraints nameConstraints;
    CE_PolicyMappings policyMappings;
    CE_PolicyConstraints policyConstraints;
    CE_InhibitAnyPolicy inhibitAnyPolicy;
    SecAsn1Item rawData;
} CE_Data API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct __CE_DataAndType {
    CE_DataType type;
    CE_Data extension;
    CSSM_BOOL critical;
};
typedef struct __CE_DataAndType CE_DataAndType API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
