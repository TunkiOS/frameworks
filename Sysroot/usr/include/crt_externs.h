/* The program's arguments, environment and header, for code in a library,
 * which cannot name them. See environ(7). */
#ifndef _SYSROOT_CRT_EXTERNS_H
#define _SYSROOT_CRT_EXTERNS_H

#include <sys/cdefs.h>

struct mach_header_64;

__BEGIN_DECLS

int *_NSGetArgc(void);
char ***_NSGetArgv(void);
char ***_NSGetEnviron(void);
char **_NSGetProgname(void);
struct mach_header_64 *_NSGetMachExecuteHeader(void);

__END_DECLS

#endif
