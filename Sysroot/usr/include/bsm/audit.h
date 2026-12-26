/* Who a process is to the audit system: the user who logged in and the
 * session that began then. See getaudit_addr(2). */
#ifndef _SYSROOT_BSM_AUDIT_H
#define _SYSROOT_BSM_AUDIT_H

#include <sys/cdefs.h>
#include <sys/types.h>

/* The user, the session, and flags of the session. */
typedef uid_t au_id_t;
typedef pid_t au_asid_t;
typedef u_int64_t au_asflgs_t __attribute__((__aligned__(8)));

/* The classes of events to record, by whether they succeeded. */
struct au_mask {
    unsigned int am_success;
    unsigned int am_failure;
};
typedef struct au_mask au_mask_t;

/* Where the user is: a device, and an address that at_type says how to
 * read. */
struct au_tid_addr {
    dev_t at_port;
    u_int32_t at_type;
    u_int32_t at_addr[4];
};
typedef struct au_tid_addr au_tid_addr_t;

/* All of it, for the calling process. */
struct auditinfo_addr {
    au_id_t ai_auid;
    au_mask_t ai_mask;
    au_tid_addr_t ai_termid;
    au_asid_t ai_asid;
    au_asflgs_t ai_flags;
};
typedef struct auditinfo_addr auditinfo_addr_t;

__BEGIN_DECLS
int getaudit_addr(struct auditinfo_addr *info, int size);
int setaudit_addr(const struct auditinfo_addr *info, int size);
int getauid(au_id_t *user);
int setauid(const au_id_t *user);
__END_DECLS

#endif
