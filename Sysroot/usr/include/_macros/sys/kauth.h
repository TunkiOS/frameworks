/* Function-like macros of <sys/kauth.h>: sizes of the variable-length
 * security records. */
#ifndef _SYSROOT_MACROS_SYS_KAUTH_H_
#define _SYSROOT_MACROS_SYS_KAUTH_H_

/* Bytes in use in the NT security identifier at _s. */
#define KAUTH_NTSID_SIZE(_s) \
    (KAUTH_NTSID_HDRSIZE + (_s)->sid_authcount * sizeof(u_int32_t))

/* Bytes an access control list with c entries takes, and the bytes the
 * list at p takes: one marked as absent has no entries. */
#define KAUTH_ACL_SIZE(c) \
    (__builtin_offsetof(struct kauth_acl, acl_ace) + (c) * sizeof(struct kauth_ace))
#define KAUTH_ACL_COPYSIZE(p) \
    KAUTH_ACL_SIZE((p)->acl_entrycount == KAUTH_FILESEC_NOACL ? 0 : (p)->acl_entrycount)

/* The same two for a file's security record. */
#define KAUTH_FILESEC_SIZE(c) \
    (__builtin_offsetof(struct kauth_filesec, fsec_acl) + KAUTH_ACL_SIZE(c))
#define KAUTH_FILESEC_COPYSIZE(p) \
    KAUTH_FILESEC_SIZE((p)->fsec_entrycount == KAUTH_FILESEC_NOACL ? 0 : (p)->fsec_entrycount)

/* From a record's size s in bytes: how many entries it holds, and whether
 * a record can have that size. */
#define KAUTH_FILESEC_COUNT(s) \
    (((s) - KAUTH_FILESEC_SIZE(0)) / sizeof(struct kauth_ace))
#define KAUTH_FILESEC_VALID(s) \
    ((s) >= KAUTH_FILESEC_SIZE(0) && \
     ((s) - KAUTH_FILESEC_SIZE(0)) % sizeof(struct kauth_ace) == 0)

#endif
