/* Function-like macros of <_types.h>: format checking for strfmon and
 * strftime style functions. */
#ifndef _SYSROOT_MACROS__TYPES_H_
#define _SYSROOT_MACROS__TYPES_H_

/* fmtarg is the 1-based position of the format string; strftime formats
 * take no variadic arguments to check. */
#define __strfmonlike(fmtarg, firstvararg) \
    __attribute__((__format__(__strfmon__, fmtarg, firstvararg)))
#define __strftimelike(fmtarg) __attribute__((__format__(__strftime__, fmtarg, 0)))

#endif
