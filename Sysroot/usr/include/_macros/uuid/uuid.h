/* Function-like macro of <uuid/uuid.h>. */
#ifndef _SYSROOT_MACROS_UUID_UUID_H_
#define _SYSROOT_MACROS_UUID_UUID_H_

/* Define name as the constant UUID made of these sixteen bytes. */
#define UUID_DEFINE(name, u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13, u14, u15) \
    static const uuid_t name __attribute__((__unused__)) = \
        { u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13, u14, u15 }

#endif
