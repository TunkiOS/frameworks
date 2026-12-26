/* A file's owner, group, mode and access control list, together. See
 * "CFFileSecurity" in Apple's Core Foundation documentation, and acl(3). */
#ifndef _SYSROOT_CF_FILESECURITY_H
#define _SYSROOT_CF_FILESECURITY_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFUUID.h>
#include <sys/types.h>
#include <sys/acl.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(NSFileSecurity) __CFFileSecurity;
typedef struct __CFFileSecurity *CFFileSecurityRef;

CF_EXPORT CFTypeID CFFileSecurityGetTypeID(void);
CF_EXPORT CFFileSecurityRef CFFileSecurityCreate(CFAllocatorRef allocator);
CF_EXPORT CFFileSecurityRef CFFileSecurityCreateCopy(CFAllocatorRef allocator, CFFileSecurityRef security);

/* Each of the parts. The functions that read are false for one not set. */
CF_EXPORT Boolean CFFileSecurityGetOwner(CFFileSecurityRef security, uid_t *owner);
CF_EXPORT Boolean CFFileSecuritySetOwner(CFFileSecurityRef security, uid_t owner);
CF_EXPORT Boolean CFFileSecurityGetGroup(CFFileSecurityRef security, gid_t *group);
CF_EXPORT Boolean CFFileSecuritySetGroup(CFFileSecurityRef security, gid_t group);
CF_EXPORT Boolean CFFileSecurityGetMode(CFFileSecurityRef security, mode_t *mode);
CF_EXPORT Boolean CFFileSecuritySetMode(CFFileSecurityRef security, mode_t mode);
CF_EXPORT Boolean CFFileSecurityCopyOwnerUUID(CFFileSecurityRef security, CFUUIDRef *uuid);
CF_EXPORT Boolean CFFileSecuritySetOwnerUUID(CFFileSecurityRef security, CFUUIDRef uuid);
CF_EXPORT Boolean CFFileSecurityCopyGroupUUID(CFFileSecurityRef security, CFUUIDRef *uuid);
CF_EXPORT Boolean CFFileSecuritySetGroupUUID(CFFileSecurityRef security, CFUUIDRef uuid);

/* The list is freed with acl_free. Setting this one instead of a list takes
 * a file's away. */
#define kCFFileSecurityRemoveACL ((acl_t)1)
CF_EXPORT Boolean CFFileSecurityCopyAccessControlList(CFFileSecurityRef security, acl_t *list);
CF_EXPORT Boolean CFFileSecuritySetAccessControlList(CFFileSecurityRef security, acl_t list);

/* Making parts not set again. */
typedef CF_OPTIONS(CFOptionFlags, CFFileSecurityClearOptions) {
    kCFFileSecurityClearOwner = 0x01,
    kCFFileSecurityClearGroup = 0x02,
    kCFFileSecurityClearMode = 0x04,
    kCFFileSecurityClearOwnerUUID = 0x08,
    kCFFileSecurityClearGroupUUID = 0x10,
    kCFFileSecurityClearAccessControlList = 0x20
};
CF_EXPORT Boolean CFFileSecurityClearProperties(CFFileSecurityRef security, CFFileSecurityClearOptions parts);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
