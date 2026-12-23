#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/cssmtype.h>

typedef uint8 CSSM_BER_TAG;

#define BER_TAG_UNKNOWN 0
#define BER_TAG_BOOLEAN 1
#define BER_TAG_INTEGER 2
#define BER_TAG_BIT_STRING 3
#define BER_TAG_OCTET_STRING 4
#define BER_TAG_NULL 5
#define BER_TAG_OID 6
#define BER_TAG_OBJECT_DESCRIPTOR 7
#define BER_TAG_EXTERNAL 8
#define BER_TAG_REAL 9
#define BER_TAG_ENUMERATED 10
#define BER_TAG_PKIX_UTF8_STRING 12
#define BER_TAG_SEQUENCE 16
#define BER_TAG_SET 17
#define BER_TAG_NUMERIC_STRING 18
#define BER_TAG_PRINTABLE_STRING 19
#define BER_TAG_T61_STRING 20
#define BER_TAG_TELETEX_STRING BER_TAG_T61_STRING
#define BER_TAG_VIDEOTEX_STRING 21
#define BER_TAG_IA5_STRING 22
#define BER_TAG_UTC_TIME 23
#define BER_TAG_GENERALIZED_TIME 24
#define BER_TAG_GRAPHIC_STRING 25
#define BER_TAG_ISO646_STRING 26
#define BER_TAG_GENERAL_STRING 27
#define BER_TAG_VISIBLE_STRING BER_TAG_ISO646_STRING
#define BER_TAG_PKIX_UNIVERSAL_STRING 28
#define BER_TAG_PKIX_BMP_STRING 30

typedef SecAsn1AlgId *CSSM_X509_ALGORITHM_IDENTIFIER_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
extern "C" {
#endif

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_type_value_pair {
    SecAsn1Oid type;
    CSSM_BER_TAG valueType;
    SecAsn1Item value;
};
typedef struct cssm_x509_type_value_pair CSSM_X509_TYPE_VALUE_PAIR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_type_value_pair *CSSM_X509_TYPE_VALUE_PAIR_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_rdn {
    uint32 numberOfPairs;
    CSSM_X509_TYPE_VALUE_PAIR_PTR AttributeTypeAndValue;
};
typedef struct cssm_x509_rdn CSSM_X509_RDN API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_rdn *CSSM_X509_RDN_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_name {
    uint32 numberOfRDNs;
    CSSM_X509_RDN_PTR RelativeDistinguishedName;
};
typedef struct cssm_x509_name CSSM_X509_NAME API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_name *CSSM_X509_NAME_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef SecAsn1PubKeyInfo *CSSM_X509_SUBJECT_PUBLIC_KEY_INFO_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_time {
    CSSM_BER_TAG timeType;
    SecAsn1Item time;
};
typedef struct cssm_x509_time CSSM_X509_TIME API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_time *CSSM_X509_TIME_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) x509_validity {
    CSSM_X509_TIME notBefore;
    CSSM_X509_TIME notAfter;
};
typedef struct x509_validity CSSM_X509_VALIDITY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct x509_validity *CSSM_X509_VALIDITY_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#define CSSM_X509_OPTION_PRESENT CSSM_TRUE
#define CSSM_X509_OPTION_NOT_PRESENT CSSM_FALSE

typedef CSSM_BOOL CSSM_X509_OPTION;

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509ext_basicConstraints {
    CSSM_BOOL cA;
    CSSM_X509_OPTION pathLenConstraintPresent;
    uint32 pathLenConstraint;
};
typedef struct cssm_x509ext_basicConstraints CSSM_X509EXT_BASICCONSTRAINTS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509ext_basicConstraints *CSSM_X509EXT_BASICCONSTRAINTS_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

enum extension_data_format {
    CSSM_X509_DATAFORMAT_ENCODED = 0,
    CSSM_X509_DATAFORMAT_PARSED,
    CSSM_X509_DATAFORMAT_PAIR
};
typedef enum extension_data_format CSSM_X509EXT_DATA_FORMAT;

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_extensionTagAndValue {
    CSSM_BER_TAG type;
    SecAsn1Item value;
};
typedef struct cssm_x509_extensionTagAndValue CSSM_X509EXT_TAGandVALUE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_extensionTagAndValue *CSSM_X509EXT_TAGandVALUE_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509ext_pair {
    CSSM_X509EXT_TAGandVALUE tagAndValue;
    void *parsedValue;
};
typedef struct cssm_x509ext_pair CSSM_X509EXT_PAIR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509ext_pair *CSSM_X509EXT_PAIR_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_extension {
    SecAsn1Oid extnId;
    CSSM_BOOL critical;
    CSSM_X509EXT_DATA_FORMAT format;
    union API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509ext_value {
        CSSM_X509EXT_TAGandVALUE *tagAndValue;
        void *parsedValue;
        CSSM_X509EXT_PAIR *valuePair;
    } value;
    SecAsn1Item BERvalue;
};
typedef struct cssm_x509_extension CSSM_X509_EXTENSION API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_extension *CSSM_X509_EXTENSION_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_extensions {
    uint32 numberOfExtensions;
    CSSM_X509_EXTENSION_PTR extensions;
};
typedef struct cssm_x509_extensions CSSM_X509_EXTENSIONS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_extensions *CSSM_X509_EXTENSIONS_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_tbs_certificate {
    SecAsn1Item version;
    SecAsn1Item serialNumber;
    SecAsn1AlgId signature;
    CSSM_X509_NAME issuer;
    CSSM_X509_VALIDITY validity;
    CSSM_X509_NAME subject;
    SecAsn1PubKeyInfo subjectPublicKeyInfo;
    SecAsn1Item issuerUniqueIdentifier;
    SecAsn1Item subjectUniqueIdentifier;
    CSSM_X509_EXTENSIONS extensions;
};
typedef struct cssm_x509_tbs_certificate CSSM_X509_TBS_CERTIFICATE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_tbs_certificate *CSSM_X509_TBS_CERTIFICATE_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_signature {
    SecAsn1AlgId algorithmIdentifier;
    SecAsn1Item encrypted;
};
typedef struct cssm_x509_signature CSSM_X509_SIGNATURE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_signature *CSSM_X509_SIGNATURE_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_signed_certificate {
    CSSM_X509_TBS_CERTIFICATE certificate;
    CSSM_X509_SIGNATURE signature;
};
typedef struct cssm_x509_signed_certificate CSSM_X509_SIGNED_CERTIFICATE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_signed_certificate *CSSM_X509_SIGNED_CERTIFICATE_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509ext_policyQualifierInfo {
    SecAsn1Oid policyQualifierId;
    SecAsn1Item value;
};
typedef struct cssm_x509ext_policyQualifierInfo CSSM_X509EXT_POLICYQUALIFIERINFO API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509ext_policyQualifierInfo *CSSM_X509EXT_POLICYQUALIFIERINFO_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509ext_policyQualifiers {
    uint32 numberOfPolicyQualifiers;
    CSSM_X509EXT_POLICYQUALIFIERINFO *policyQualifier;
};
typedef struct cssm_x509ext_policyQualifiers CSSM_X509EXT_POLICYQUALIFIERS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509ext_policyQualifiers *CSSM_X509EXT_POLICYQUALIFIERS_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509ext_policyInfo {
    SecAsn1Oid policyIdentifier;
    CSSM_X509EXT_POLICYQUALIFIERS policyQualifiers;
};
typedef struct cssm_x509ext_policyInfo CSSM_X509EXT_POLICYINFO API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509ext_policyInfo *CSSM_X509EXT_POLICYINFO_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_revoked_cert_entry {
    SecAsn1Item certificateSerialNumber;
    CSSM_X509_TIME revocationDate;
    CSSM_X509_EXTENSIONS extensions;
};
typedef struct cssm_x509_revoked_cert_entry CSSM_X509_REVOKED_CERT_ENTRY API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_revoked_cert_entry *CSSM_X509_REVOKED_CERT_ENTRY_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_revoked_cert_list {
    uint32 numberOfRevokedCertEntries;
    CSSM_X509_REVOKED_CERT_ENTRY_PTR revokedCertEntry;
};
typedef struct cssm_x509_revoked_cert_list CSSM_X509_REVOKED_CERT_LIST API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_revoked_cert_list *CSSM_X509_REVOKED_CERT_LIST_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_tbs_certlist {
    SecAsn1Item version;
    SecAsn1AlgId signature;
    CSSM_X509_NAME issuer;
    CSSM_X509_TIME thisUpdate;
    CSSM_X509_TIME nextUpdate;
    CSSM_X509_REVOKED_CERT_LIST_PTR revokedCertificates;
    CSSM_X509_EXTENSIONS extensions;
};
typedef struct cssm_x509_tbs_certlist CSSM_X509_TBS_CERTLIST API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_tbs_certlist *CSSM_X509_TBS_CERTLIST_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_x509_signed_crl {
    CSSM_X509_TBS_CERTLIST tbsCertList;
    CSSM_X509_SIGNATURE signature;
};
typedef struct cssm_x509_signed_crl CSSM_X509_SIGNED_CRL API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_x509_signed_crl *CSSM_X509_SIGNED_CRL_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
