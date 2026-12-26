/* Access control lists: who may do what with a file, beyond its mode. See
 * acl(3) and the pages it lists. */
#ifndef _SYSROOT_SYS_ACL_H
#define _SYSROOT_SYS_ACL_H

#include <stdint.h>
#include <sys/types.h>

#define ACL_MAX_ENTRIES 128
#define ACL_UNDEFINED_ID 0

/* What an entry allows or denies. Some bits have one name for files and
 * another for directories. */
typedef enum {
    ACL_READ_DATA = 1 << 1,
    ACL_LIST_DIRECTORY = ACL_READ_DATA,
    ACL_WRITE_DATA = 1 << 2,
    ACL_ADD_FILE = ACL_WRITE_DATA,
    ACL_EXECUTE = 1 << 3,
    ACL_SEARCH = ACL_EXECUTE,
    ACL_DELETE = 1 << 4,
    ACL_APPEND_DATA = 1 << 5,
    ACL_ADD_SUBDIRECTORY = ACL_APPEND_DATA,
    ACL_DELETE_CHILD = 1 << 6,
    ACL_READ_ATTRIBUTES = 1 << 7,
    ACL_WRITE_ATTRIBUTES = 1 << 8,
    ACL_READ_EXTATTRIBUTES = 1 << 9,
    ACL_WRITE_EXTATTRIBUTES = 1 << 10,
    ACL_READ_SECURITY = 1 << 11,
    ACL_WRITE_SECURITY = 1 << 12,
    ACL_CHANGE_OWNER = 1 << 13,
    ACL_SYNCHRONIZE = 1 << 20
} acl_perm_t;

typedef enum {
    ACL_UNDEFINED_TAG = 0,
    ACL_EXTENDED_ALLOW = 1,
    ACL_EXTENDED_DENY = 2
} acl_tag_t;

/* Only the extended kind is in use. The others are POSIX.1e's. */
typedef enum {
    ACL_TYPE_EXTENDED = 0x100,
    ACL_TYPE_ACCESS = 0,
    ACL_TYPE_DEFAULT = 1,
    ACL_TYPE_AFS = 2,
    ACL_TYPE_CODA = 3,
    ACL_TYPE_NTFS = 4,
    ACL_TYPE_NWFS = 5
} acl_type_t;

typedef enum {
    ACL_FIRST_ENTRY = 0,
    ACL_NEXT_ENTRY = -1,
    ACL_LAST_ENTRY = -2
} acl_entry_id_t;

/* How entries and lists pass to what a directory holds. */
typedef enum {
    ACL_FLAG_DEFER_INHERIT = 1 << 0,
    ACL_FLAG_NO_INHERIT = 1 << 17,
    ACL_ENTRY_INHERITED = 1 << 4,
    ACL_ENTRY_FILE_INHERIT = 1 << 5,
    ACL_ENTRY_DIRECTORY_INHERIT = 1 << 6,
    ACL_ENTRY_LIMIT_INHERIT = 1 << 7,
    ACL_ENTRY_ONLY_INHERIT = 1 << 8
} acl_flag_t;

struct _acl;
struct _acl_entry;
struct _acl_permset;
struct _acl_flagset;
typedef struct _acl *acl_t;
typedef struct _acl_entry *acl_entry_t;
typedef struct _acl_permset *acl_permset_t;
typedef struct _acl_flagset *acl_flagset_t;
typedef u_int64_t acl_permset_mask_t;

__BEGIN_DECLS

/* Lists. */
acl_t acl_init(int);
acl_t acl_dup(acl_t);
int acl_free(void *);
int acl_valid(acl_t);
ssize_t acl_size(acl_t);
char *acl_to_text(acl_t, ssize_t *);
acl_t acl_from_text(const char *);
ssize_t acl_copy_ext(void *, acl_t, ssize_t);
ssize_t acl_copy_ext_native(void *, acl_t, ssize_t);
acl_t acl_copy_int(const void *);
acl_t acl_copy_int_native(const void *);

/* The list of a file. */
acl_t acl_get_file(const char *, acl_type_t);
acl_t acl_get_fd(int);
acl_t acl_get_fd_np(int, acl_type_t);
acl_t acl_get_link_np(const char *, acl_type_t);
int acl_set_file(const char *, acl_type_t, acl_t);
int acl_set_fd(int, acl_t);
int acl_set_fd_np(int, acl_t, acl_type_t);
int acl_set_link_np(const char *, acl_type_t, acl_t);
int acl_valid_fd_np(int, acl_type_t, acl_t);
int acl_valid_file_np(const char *, acl_type_t, acl_t);
int acl_valid_link_np(const char *, acl_type_t, acl_t);

/* Entries. */
int acl_create_entry(acl_t *, acl_entry_t *);
int acl_create_entry_np(acl_t *, acl_entry_t *, int);
int acl_copy_entry(acl_entry_t, acl_entry_t);
int acl_delete_entry(acl_t, acl_entry_t);
int acl_get_entry(acl_t, int, acl_entry_t *);
int acl_get_tag_type(acl_entry_t, acl_tag_t *);
int acl_set_tag_type(acl_entry_t, acl_tag_t);
void *acl_get_qualifier(acl_entry_t);
int acl_set_qualifier(acl_entry_t, const void *);

/* Permissions. */
int acl_get_permset(acl_entry_t, acl_permset_t *);
int acl_set_permset(acl_entry_t, acl_permset_t);
int acl_get_permset_mask_np(acl_entry_t, acl_permset_mask_t *);
int acl_set_permset_mask_np(acl_entry_t, acl_permset_mask_t);
int acl_add_perm(acl_permset_t, acl_perm_t);
int acl_delete_perm(acl_permset_t, acl_perm_t);
int acl_clear_perms(acl_permset_t);
int acl_get_perm_np(acl_permset_t, acl_perm_t);
int acl_maximal_permset_mask_np(acl_permset_mask_t *);

/* Flags, of a list or of an entry. */
int acl_get_flagset_np(void *, acl_flagset_t *);
int acl_set_flagset_np(void *, acl_flagset_t);
int acl_add_flag_np(acl_flagset_t, acl_flag_t);
int acl_delete_flag_np(acl_flagset_t, acl_flag_t);
int acl_clear_flags_np(acl_flagset_t);
int acl_get_flag_np(acl_flagset_t, acl_flag_t);

__END_DECLS

#endif
