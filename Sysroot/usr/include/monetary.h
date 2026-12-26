/* Amounts of money as text: strfmon(3). */
#ifndef _SYSROOT_MONETARY_H
#define _SYSROOT_MONETARY_H

#include <_darwin/types.h>

typedef __darwin_size_t size_t;
typedef __darwin_ssize_t ssize_t;

__BEGIN_DECLS
ssize_t strfmon(char *text, size_t size, const char *format, ...);
__END_DECLS

#endif
