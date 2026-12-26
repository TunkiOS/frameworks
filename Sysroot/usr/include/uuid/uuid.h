/* Universally unique identifiers of sixteen bytes, as RFC 4122 lays them
 * out. See uuid(3). */
#ifndef _SYSROOT_UUID_UUID_H
#define _SYSROOT_UUID_UUID_H

#include <_darwin/types.h>
#include <stdint.h>

typedef __darwin_uuid_t uuid_t;
typedef __darwin_uuid_string_t uuid_string_t;

/* A constant uuid_t of these sixteen bytes. */
#define UUID_DEFINE(name, b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12, b13, b14, b15) \
    __unused static const uuid_t name = { b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12, b13, b14, b15 }

UUID_DEFINE(UUID_NULL, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

__BEGIN_DECLS

void uuid_generate(uuid_t);
void uuid_generate_random(uuid_t);
void uuid_generate_time(uuid_t);
void uuid_clear(uuid_t);
void uuid_copy(uuid_t, const uuid_t);
int uuid_compare(const uuid_t, const uuid_t);
int uuid_is_null(const uuid_t);
int uuid_parse(const uuid_string_t, uuid_t);
void uuid_unparse(const uuid_t, uuid_string_t);
void uuid_unparse_lower(const uuid_t, uuid_string_t);
void uuid_unparse_upper(const uuid_t, uuid_string_t);

__END_DECLS

#endif
