/* The Basic Encoding Rules of ASN.1 (ITU-T X.690), in which LDAP's messages
 * are written. See lber-types(3), lber-encode(3), lber-decode(3) and
 * lber-memory(3). What LDAP programs use is here; the layers of a connection
 * and the library's memory functions are not. */
#ifndef _SYSROOT_LBER_H
#define _SYSROOT_LBER_H

#include <sys/cdefs.h>
#include <sys/types.h>

typedef int ber_int_t;
typedef int ber_sint_t;
typedef unsigned int ber_uint_t;
typedef unsigned long ber_tag_t;
typedef unsigned long ber_len_t;
typedef long ber_slen_t;
typedef int ber_socket_t;

/* A message being written or read, and the connection it goes by. */
typedef struct berelement BerElement;
typedef struct sockbuf Sockbuf;

/* Bytes and how many; and an array of those, whose last has no bytes. */
typedef struct berval {
    ber_len_t bv_len;
    char *bv_val;
} BerValue;
typedef BerValue *BerVarray;

/* A tag: its class, whether the value is made of others, and the type. */
#define LBER_CLASS_UNIVERSAL ((ber_tag_t)0x00)
#define LBER_CLASS_APPLICATION ((ber_tag_t)0x40)
#define LBER_CLASS_CONTEXT ((ber_tag_t)0x80)
#define LBER_CLASS_PRIVATE ((ber_tag_t)0xc0)
#define LBER_CLASS_MASK ((ber_tag_t)0xc0)
#define LBER_PRIMITIVE ((ber_tag_t)0x00)
#define LBER_CONSTRUCTED ((ber_tag_t)0x20)
#define LBER_ENCODING_MASK ((ber_tag_t)0x20)
#define LBER_BOOLEAN ((ber_tag_t)0x01)
#define LBER_INTEGER ((ber_tag_t)0x02)
#define LBER_BITSTRING ((ber_tag_t)0x03)
#define LBER_OCTETSTRING ((ber_tag_t)0x04)
#define LBER_NULL ((ber_tag_t)0x05)
#define LBER_ENUMERATED ((ber_tag_t)0x0a)
#define LBER_SEQUENCE ((ber_tag_t)0x30)
#define LBER_SET ((ber_tag_t)0x31)

/* No tag: the usual one when writing, and an error when reading. */
#define LBER_DEFAULT ((ber_tag_t)-1)
#define LBER_ERROR ((ber_tag_t)-1)

/* What ber_flatten2() and its like may do with the bytes. */
#define LBER_BV_ALLOC 0x1
#define LBER_BV_NOTERM 0x2
#define LBER_BV_STRING 0x4

__BEGIN_DECLS

/* A message: a new one, one with given bytes, and its bytes. */
BerElement *ber_alloc_t(int options);
BerElement *ber_init(struct berval *);
BerElement *ber_dup(BerElement *);
void ber_free(BerElement *, int free_bytes);
int ber_flatten(BerElement *, struct berval **);
int ber_flatten2(BerElement *, struct berval *, int allocate);

/* Writing and reading by a format, and by type. */
int ber_printf(BerElement *, const char *format, ...);
ber_tag_t ber_scanf(BerElement *, const char *format, ...);
int ber_put_boolean(BerElement *, ber_int_t, ber_tag_t);
int ber_put_int(BerElement *, ber_int_t, ber_tag_t);
int ber_put_enum(BerElement *, ber_int_t, ber_tag_t);
int ber_put_null(BerElement *, ber_tag_t);
int ber_put_string(BerElement *, const char *, ber_tag_t);
int ber_put_ostring(BerElement *, const char *, ber_len_t, ber_tag_t);
int ber_put_berval(BerElement *, struct berval *, ber_tag_t);
int ber_start_seq(BerElement *, ber_tag_t);
int ber_put_seq(BerElement *);
int ber_start_set(BerElement *, ber_tag_t);
int ber_put_set(BerElement *);
ber_tag_t ber_peek_tag(BerElement *, ber_len_t *);
ber_tag_t ber_skip_tag(BerElement *, ber_len_t *);
ber_tag_t ber_get_boolean(BerElement *, ber_int_t *);
ber_tag_t ber_get_int(BerElement *, ber_int_t *);
ber_tag_t ber_get_enum(BerElement *, ber_int_t *);
ber_tag_t ber_get_null(BerElement *);
ber_tag_t ber_get_stringa(BerElement *, char **);
ber_tag_t ber_get_stringal(BerElement *, struct berval **);
ber_tag_t ber_get_stringb(BerElement *, char *, ber_len_t *);
ber_tag_t ber_first_element(BerElement *, ber_len_t *, char **end);
ber_tag_t ber_next_element(BerElement *, ber_len_t *, const char *end);

/* Bytes with their length, and arrays of them. */
struct berval *ber_str2bv(const char *, ber_len_t, int copy, struct berval *);
struct berval *ber_mem2bv(const char *, ber_len_t, int copy, struct berval *);
struct berval *ber_dupbv(struct berval *, struct berval *);
struct berval *ber_bvdup(struct berval *);
void ber_bvfree(struct berval *);
void ber_bvecfree(struct berval **);
int ber_bvecadd(struct berval ***, struct berval *);
void ber_bvarray_free(BerVarray);
int ber_bvarray_add(BerVarray *, BerValue *);
char *ber_strdup(const char *);
void ber_memfree(void *);
void ber_memvfree(void **);

__END_DECLS

#endif
