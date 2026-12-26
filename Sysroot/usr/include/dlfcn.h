/* Loading libraries and finding symbols in them. POSIX <dlfcn.h>; see
 * dlopen(3), dlsym(3) and dladdr(3). */
#ifndef _SYSROOT_DLFCN_H
#define _SYSROOT_DLFCN_H

#include <sys/cdefs.h>

/* How dlopen() binds a library, who sees its symbols, and how it is found. */
#define RTLD_LAZY 0x1
#define RTLD_NOW 0x2
#define RTLD_LOCAL 0x4
#define RTLD_GLOBAL 0x8
#define RTLD_NOLOAD 0x10
#define RTLD_NODELETE 0x80
#define RTLD_FIRST 0x100

/* Where dlsym() looks, in place of a handle: in the libraries after the
 * caller, everywhere, from the caller on, or only in the program. */
#define RTLD_NEXT ((void *)-1)
#define RTLD_DEFAULT ((void *)-2)
#define RTLD_SELF ((void *)-3)
#define RTLD_MAIN_ONLY ((void *)-5)

/* The image and the symbol an address is in. */
typedef struct dl_info {
    const char *dli_fname;
    void *dli_fbase;
    const char *dli_sname;
    void *dli_saddr;
} Dl_info;

__BEGIN_DECLS

void *dlopen(const char *, int);
int dlclose(void *);
void *dlsym(void *, const char *);
char *dlerror(void);
int dladdr(const void *, Dl_info *);

__END_DECLS

#endif
