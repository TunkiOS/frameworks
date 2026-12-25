/* Function-like macro of <sys/ucred.h>: checking a credential. */
#ifndef _SYSROOT_MACROS_SYS_UCRED_H_
#define _SYSROOT_MACROS_SYS_UCRED_H_

/* Whether _cr is a real credential, not one of the two reserved values. */
#define IS_VALID_CRED(_cr) ((_cr) != NOCRED && (_cr) != FSCRED)

#endif
