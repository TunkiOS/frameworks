/* Terminals. POSIX <termios.h>; see termios(4) and tcsetattr(3). */
#ifndef _SYSROOT_TERMIOS_H
#define _SYSROOT_TERMIOS_H

#include <_darwin/types.h>
#include <sys/termios.h>

typedef __darwin_pid_t pid_t;

__BEGIN_DECLS

pid_t tcgetsid(int);

__END_DECLS

#endif
