/* Function-like macro of <sys/termios.h>: comparing control characters. */
#ifndef _SYSROOT_MACROS_SYS_TERMIOS_H_
#define _SYSROOT_MACROS_SYS_TERMIOS_H_

/* Whether character c is the control character val. A disabled one is
 * never equal to anything. */
#define CCEQ(val, c) ((val) == (c) && (val) != _POSIX_VDISABLE)

#endif
