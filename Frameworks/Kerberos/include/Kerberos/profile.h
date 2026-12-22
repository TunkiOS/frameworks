#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>

#ifdef __cplusplus
extern "C" {
#endif

struct _profile_t;
typedef struct _profile_t *profile_t;

#define PROFILE_ITER_LIST_SECTION 0x0001
#define PROFILE_ITER_SECTIONS_ONLY 0x0002
#define PROFILE_ITER_RELATIONS_ONLY 0x0004

typedef char *profile_filespec_t;
typedef char *profile_filespec_list_t;
typedef const char *const_profile_filespec_t;
typedef const char *const_profile_filespec_list_t;
long profile_init(const_profile_filespec_t *files, profile_t *ret_profile);
long profile_init_path(const_profile_filespec_list_t filelist, profile_t *ret_profile);
void profile_configuration_updated(void);
long profile_flush(profile_t profile);
long profile_flush_to_file(profile_t profile, const_profile_filespec_t outfile);
long profile_flush_to_buffer(profile_t profile, char **bufp);
void profile_free_buffer(profile_t profile, char *buf);
long profile_is_writable(profile_t profile, int *writable);
long profile_is_modified(profile_t profile, int *modified);
void profile_abandon(profile_t profile);
void profile_release(profile_t profile);
long profile_get_values(profile_t profile, const char *const *names, char ***ret_values);
void profile_free_list(char **list);
long profile_get_string(profile_t profile, const char *name, const char *subname, const char *subsubname, const char *def_val, char **ret_string);
long profile_get_integer(profile_t profile, const char *name, const char *subname, const char *subsubname, int def_val, int *ret_default);
long profile_get_boolean(profile_t profile, const char *name, const char *subname, const char *subsubname, int def_val, int *ret_default);
long profile_get_relation_names(profile_t profile, const char **names, char ***ret_names);
long profile_get_subsection_names(profile_t profile, const char **names, char ***ret_names);
long profile_iterator_create(profile_t profile, const char *const *names, int flags, void **ret_iter);
void profile_iterator_free(void **iter_p);
long profile_iterator(void **iter_p, char **ret_name, char **ret_value);
void profile_release_string(char *str);
long profile_update_relation(profile_t profile, const char **names, const char *old_value, const char *new_value);
long profile_clear_relation(profile_t profile, const char **names);
long profile_rename_section(profile_t profile, const char **names, const char *new_name);
long profile_add_relation(profile_t profile, const char **names, const char *new_value);

#ifdef __cplusplus
}
#endif

#include <Kerberos/com_err.h>

#define PROF_VERSION (-1429577728L)
#define PROF_MAGIC_NODE (-1429577727L)
#define PROF_NO_SECTION (-1429577726L)
#define PROF_NO_RELATION (-1429577725L)
#define PROF_ADD_NOT_SECTION (-1429577724L)
#define PROF_SECTION_WITH_VALUE (-1429577723L)
#define PROF_BAD_LINK_LIST (-1429577722L)
#define PROF_BAD_GROUP_LVL (-1429577721L)
#define PROF_BAD_PARENT_PTR (-1429577720L)
#define PROF_MAGIC_ITERATOR (-1429577719L)
#define PROF_SET_SECTION_VALUE (-1429577718L)
#define PROF_EINVAL (-1429577717L)
#define PROF_READ_ONLY (-1429577716L)
#define PROF_SECTION_NOTOP (-1429577715L)
#define PROF_SECTION_SYNTAX (-1429577714L)
#define PROF_RELATION_SYNTAX (-1429577713L)
#define PROF_EXTRA_CBRACE (-1429577712L)
#define PROF_MISSING_OBRACE (-1429577711L)
#define PROF_MAGIC_PROFILE (-1429577710L)
#define PROF_MAGIC_SECTION (-1429577709L)
#define PROF_TOPSECTION_ITER_NOSUPP (-1429577708L)
#define PROF_INVALID_SECTION (-1429577707L)
#define PROF_END_OF_SECTIONS (-1429577706L)
#define PROF_BAD_NAMESET (-1429577705L)
#define PROF_NO_PROFILE (-1429577704L)
#define PROF_MAGIC_FILE (-1429577703L)
#define PROF_FAIL_OPEN (-1429577702L)
#define PROF_EXISTS (-1429577701L)
#define PROF_BAD_BOOLEAN (-1429577700L)
#define PROF_BAD_INTEGER (-1429577699L)
#define PROF_MAGIC_FILE_DATA (-1429577698L)
#define ERROR_TABLE_BASE_prof (-1429577728L)

#ifdef __cplusplus
extern "C" {
#endif

extern void initialize_prof_error_table(void);

#define prof_err_base ERROR_TABLE_BASE_prof

#ifdef __cplusplus
}
#endif
