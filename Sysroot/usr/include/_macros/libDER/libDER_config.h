/* Function-like macros of <libDER/libDER_config.h>. */
#ifndef _SYSROOT_MACROS_LIBDER_LIBDER_CONFIG_H_
#define _SYSROOT_MACROS_LIBDER_LIBDER_CONFIG_H_

/* A pointer and the parameter or field that holds its length; the sysroot
   has no bounds checking, so they say nothing to the compiler. */
#define DER_counted_by(x)
#define DER_sized_by(x)
#define DER_ended_by(x)

/* The C library functions the parser uses. */
#define DERMemset(ptr, c, len) memset((ptr), (c), (len))
#define DERMemmove(dst, src, len) memmove((dst), (src), (len))
#define DERMemcmp(b1, b2, len) memcmp((b1), (b2), (len))

#endif
