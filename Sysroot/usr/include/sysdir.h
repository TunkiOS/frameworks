/* Where the system's and the user's directories are. See sysdir(3). */
#ifndef _SYSROOT_SYSDIR_H
#define _SYSROOT_SYSDIR_H

#include <sys/cdefs.h>

/* A kind of directory... */
typedef enum : unsigned int {
    SYSDIR_DIRECTORY_APPLICATION = 1,
    SYSDIR_DIRECTORY_DEMO_APPLICATION = 2,
    SYSDIR_DIRECTORY_DEVELOPER_APPLICATION = 3,
    SYSDIR_DIRECTORY_ADMIN_APPLICATION = 4,
    SYSDIR_DIRECTORY_LIBRARY = 5,
    SYSDIR_DIRECTORY_DEVELOPER = 6,
    SYSDIR_DIRECTORY_USER = 7,
    SYSDIR_DIRECTORY_DOCUMENTATION = 8,
    SYSDIR_DIRECTORY_DOCUMENT = 9,
    SYSDIR_DIRECTORY_CORESERVICE = 10,
    SYSDIR_DIRECTORY_AUTOSAVED_INFORMATION = 11,
    SYSDIR_DIRECTORY_DESKTOP = 12,
    SYSDIR_DIRECTORY_CACHES = 13,
    SYSDIR_DIRECTORY_APPLICATION_SUPPORT = 14,
    SYSDIR_DIRECTORY_DOWNLOADS = 15,
    SYSDIR_DIRECTORY_INPUT_METHODS = 16,
    SYSDIR_DIRECTORY_MOVIES = 17,
    SYSDIR_DIRECTORY_MUSIC = 18,
    SYSDIR_DIRECTORY_PICTURES = 19,
    SYSDIR_DIRECTORY_PRINTER_DESCRIPTION = 20,
    SYSDIR_DIRECTORY_SHARED_PUBLIC = 21,
    SYSDIR_DIRECTORY_PREFERENCE_PANES = 22,
    SYSDIR_DIRECTORY_ALL_APPLICATIONS = 100,
    SYSDIR_DIRECTORY_ALL_LIBRARIES = 101
} sysdir_search_path_directory_t;

/* ...and whose it is. In Swift this is an option set. */
typedef enum __attribute__((__enum_extensibility__(open), __flag_enum__)) : unsigned int {
    SYSDIR_DOMAIN_MASK_USER = 0x1,
    SYSDIR_DOMAIN_MASK_LOCAL = 0x2,
    SYSDIR_DOMAIN_MASK_NETWORK = 0x4,
    SYSDIR_DOMAIN_MASK_SYSTEM = 0x8,
    SYSDIR_DOMAIN_MASK_ALL = 0xffff
} sysdir_search_path_domain_mask_t;

/* Where a search is. It is over when this is zero. */
typedef unsigned int sysdir_search_path_enumeration_state;

__BEGIN_DECLS

sysdir_search_path_enumeration_state sysdir_start_search_path_enumeration(sysdir_search_path_directory_t,
                                                                          sysdir_search_path_domain_mask_t);
sysdir_search_path_enumeration_state sysdir_get_next_search_path_enumeration(sysdir_search_path_enumeration_state,
                                                                             char *);

__END_DECLS

#endif
