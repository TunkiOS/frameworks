#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <sys/types.h>
#include <stdint.h>
#include <TargetConditionals.h>

#ifdef __cplusplus
extern "C" {
#endif

struct cssm_data {
    size_t Length;
    uint8_t * _Nullable Data;
};
typedef struct cssm_data SecAsn1Item API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
typedef struct cssm_data SecAsn1Oid API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);

typedef struct API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos) {
    SecAsn1Oid algorithm;
    SecAsn1Item parameters;
} SecAsn1AlgId API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);

typedef struct API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos) {
    SecAsn1AlgId algorithm;
    SecAsn1Item subjectPublicKey;
} SecAsn1PubKeyInfo API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);

struct SecAsn1Template_struct {
    uint32_t kind;
    uint32_t offset;
    const void * _Nonnull sub;
    uint32_t size;
};
typedef struct SecAsn1Template_struct SecAsn1Template API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);

#define SEC_ASN1_TAG_MASK 0xff
#define SEC_ASN1_TAGNUM_MASK 0x1f
#define SEC_ASN1_BOOLEAN 0x01
#define SEC_ASN1_INTEGER 0x02
#define SEC_ASN1_BIT_STRING 0x03
#define SEC_ASN1_OCTET_STRING 0x04
#define SEC_ASN1_NULL 0x05
#define SEC_ASN1_OBJECT_ID 0x06
#define SEC_ASN1_OBJECT_DESCRIPTOR 0x07
#define SEC_ASN1_REAL 0x09
#define SEC_ASN1_ENUMERATED 0x0a
#define SEC_ASN1_EMBEDDED_PDV 0x0b
#define SEC_ASN1_UTF8_STRING 0x0c
#define SEC_ASN1_SEQUENCE 0x10
#define SEC_ASN1_SET 0x11
#define SEC_ASN1_NUMERIC_STRING 0x12
#define SEC_ASN1_PRINTABLE_STRING 0x13
#define SEC_ASN1_T61_STRING 0x14
#define SEC_ASN1_VIDEOTEX_STRING 0x15
#define SEC_ASN1_IA5_STRING 0x16
#define SEC_ASN1_UTC_TIME 0x17
#define SEC_ASN1_GENERALIZED_TIME 0x18
#define SEC_ASN1_GRAPHIC_STRING 0x19
#define SEC_ASN1_VISIBLE_STRING 0x1a
#define SEC_ASN1_GENERAL_STRING 0x1b
#define SEC_ASN1_UNIVERSAL_STRING 0x1c
#define SEC_ASN1_BMP_STRING 0x1e
#define SEC_ASN1_HIGH_TAG_NUMBER 0x1f
#define SEC_ASN1_TELETEX_STRING SEC_ASN1_T61_STRING
#define SEC_ASN1_METHOD_MASK 0x20
#define SEC_ASN1_PRIMITIVE 0x00
#define SEC_ASN1_CONSTRUCTED 0x20
#define SEC_ASN1_CLASS_MASK 0xc0
#define SEC_ASN1_UNIVERSAL 0x00
#define SEC_ASN1_APPLICATION 0x40
#define SEC_ASN1_CONTEXT_SPECIFIC 0x80
#define SEC_ASN1_PRIVATE 0xc0
#define SEC_ASN1_OPTIONAL 0x00100
#define SEC_ASN1_EXPLICIT 0x00200
#define SEC_ASN1_ANY 0x00400
#define SEC_ASN1_INLINE 0x00800
#define SEC_ASN1_POINTER 0x01000
#define SEC_ASN1_GROUP 0x02000
#define SEC_ASN1_DYNAMIC 0x04000
#define SEC_ASN1_SKIP 0x08000
#define SEC_ASN1_INNER 0x10000
#define SEC_ASN1_SAVE 0x20000
#define SEC_ASN1_SKIP_REST 0x80000
#define SEC_ASN1_CHOICE 0x100000
#define SEC_ASN1_SIGNED_INT 0X800000
#define SEC_ASN1_SEQUENCE_OF (SEC_ASN1_GROUP | SEC_ASN1_SEQUENCE)
#define SEC_ASN1_SET_OF (SEC_ASN1_GROUP | SEC_ASN1_SET)
#define SEC_ASN1_ANY_CONTENTS (SEC_ASN1_ANY | SEC_ASN1_INNER)

typedef const SecAsn1Template *(SecAsn1TemplateChooser)(void * _Nonnull, Boolean, const char * _Nonnull, size_t, void * _Nonnull) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
typedef SecAsn1TemplateChooser *SecAsn1TemplateChooserPtr API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
