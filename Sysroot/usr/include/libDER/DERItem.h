/* Bytes with their length: a piece of data in the Distinguished Encoding
 * Rules (ITU-T X.690), such as the object identifiers of Security's
 * <Security/oids.h>. */
#ifndef _SYSROOT_LIBDER_DERITEM_H
#define _SYSROOT_LIBDER_DERITEM_H

#include <stddef.h>
#include <stdint.h>

typedef uint8_t DERByte;
typedef size_t DERSize;

typedef struct {
    DERByte *data;
    DERSize length;
} DERItem;

#endif
