/* The parts of a path. POSIX <libgen.h>; see basename(3) and dirname(3). */
#ifndef _SYSROOT_LIBGEN_H
#define _SYSROOT_LIBGEN_H

#include <sys/cdefs.h>

__BEGIN_DECLS

char *basename(char *);
char *basename_r(const char *, char *);
char *dirname(char *);
char *dirname_r(const char *, char *);

__END_DECLS

#endif
