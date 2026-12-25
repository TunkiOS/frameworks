/* Function-like macro of <_assert.h>. */
#ifndef _SYSROOT_MACROS__ASSERT_H_
#define _SYSROOT_MACROS__ASSERT_H_

/* Report a failed assertion whose text, file and line the caller supplies
 * and whose function is not known, and end the program. */
#define __assert(e, file, line) __assert_rtn((const char *)0, file, line, e)

#endif
