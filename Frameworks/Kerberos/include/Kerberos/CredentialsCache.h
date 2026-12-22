#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>

#define kCCAPICacheCollectionChangedNotification CFSTR ("CCAPICacheCollectionChangedNotification")
#define kCCAPICCacheChangedNotification CFSTR ("CCAPICCacheChangedNotification")

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    ccapi_version_2 = 2,
    ccapi_version_3 = 3,
    ccapi_version_4 = 4,
    ccapi_version_5 = 5,
    ccapi_version_6 = 6,
    ccapi_version_7 = 7,
    ccapi_version_max = ccapi_version_7
};

enum {
    ccNoError = 0,
    ccIteratorEnd = 201,
    ccErrBadParam,
    ccErrNoMem,
    ccErrInvalidContext,
    ccErrInvalidCCache,
    ccErrInvalidString,
    ccErrInvalidCredentials,
    ccErrInvalidCCacheIterator,
    ccErrInvalidCredentialsIterator,
    ccErrInvalidLock,
    ccErrBadName,
    ccErrBadCredentialsVersion,
    ccErrBadAPIVersion,
    ccErrContextLocked,
    ccErrContextUnlocked,
    ccErrCCacheLocked,
    ccErrCCacheUnlocked,
    ccErrBadLockType,
    ccErrNeverDefault,
    ccErrCredentialsNotFound,
    ccErrCCacheNotFound,
    ccErrContextNotFound,
    ccErrServerUnavailable,
    ccErrServerInsecure,
    ccErrServerCantBecomeUID,
    ccErrTimeOffsetNotSet,
    ccErrBadInternalMessage,
    ccErrNotImplemented,
    ccErrClientNotFound
};

enum cc_credential_versions {
    cc_credentials_v4 = 1,
    cc_credentials_v5 = 2,
    cc_credentials_v4_v5 = 3
};

enum cc_lock_types {
    cc_lock_read = 0,
    cc_lock_write = 1,
    cc_lock_upgrade = 2,
    cc_lock_downgrade = 3
};

enum cc_lock_modes {
    cc_lock_noblock = 0,
    cc_lock_block = 1
};

enum {
    cc_v4_name_size = 40,
    cc_v4_instance_size = 40,
    cc_v4_realm_size = 40,
    cc_v4_ticket_size = 1254,
    cc_v4_key_size = 8
};

enum cc_string_to_key_type {
    cc_v4_stk_afs = 0,
    cc_v4_stk_des = 1,
    cc_v4_stk_columbia_special = 2,
    cc_v4_stk_krb5 = 3,
    cc_v4_stk_unknown = 4
};
typedef uint32_t cc_uint32;
typedef int32_t cc_int32;
typedef int64_t cc_int64;
typedef uint64_t cc_uint64;
typedef cc_uint32 cc_time_t;
#ifndef __x86_64__
struct cc_context_f;
#else

#pragma pack(push, 2)
struct cc_context_f;
#pragma pack(pop)
#endif
typedef struct cc_context_f cc_context_f;
#ifndef __x86_64__

struct cc_context_d {
    const cc_context_f *functions;
    const cc_context_f *vector_functions;
};
#else

#pragma pack(push, 2)
struct cc_context_d {
    const cc_context_f *functions;
    const cc_context_f *vector_functions;
};
#pragma pack(pop)
#endif
typedef struct cc_context_d cc_context_d;
typedef cc_context_d *cc_context_t;
#ifndef __x86_64__
struct cc_ccache_f;
#else

#pragma pack(push, 2)
struct cc_ccache_f;
#pragma pack(pop)
#endif
typedef struct cc_ccache_f cc_ccache_f;
#ifndef __x86_64__

struct cc_ccache_d {
    const cc_ccache_f *functions;
    const cc_ccache_f *vector_functions;
};
#else

#pragma pack(push, 2)
struct cc_ccache_d {
    const cc_ccache_f *functions;
    const cc_ccache_f *vector_functions;
};
#pragma pack(pop)
#endif
typedef struct cc_ccache_d cc_ccache_d;
typedef cc_ccache_d *cc_ccache_t;
#ifndef __x86_64__
struct cc_ccache_iterator_f;
#else

#pragma pack(push, 2)
struct cc_ccache_iterator_f;
#pragma pack(pop)
#endif
typedef struct cc_ccache_iterator_f cc_ccache_iterator_f;
#ifndef __x86_64__

struct cc_ccache_iterator_d {
    const cc_ccache_iterator_f *functions;
    const cc_ccache_iterator_f *vector_functions;
};
#else

#pragma pack(push, 2)
struct cc_ccache_iterator_d {
    const cc_ccache_iterator_f *functions;
    const cc_ccache_iterator_f *vector_functions;
};
#pragma pack(pop)
#endif
typedef struct cc_ccache_iterator_d cc_ccache_iterator_d;
typedef cc_ccache_iterator_d *cc_ccache_iterator_t;
#ifndef __x86_64__

struct cc_credentials_v4_t {
    cc_uint32 version;
    char principal[40];
    char principal_instance[40];
    char service[40];
    char service_instance[40];
    char realm[40];
    unsigned char session_key[8];
    cc_int32 kvno;
    cc_int32 string_to_key_type;
    cc_time_t issue_date;
    cc_int32 lifetime;
    cc_uint32 address;
    cc_int32 ticket_size;
    unsigned char ticket[1254];
};
#else

#pragma pack(push, 2)
struct cc_credentials_v4_t {
    cc_uint32 version;
    char principal[40];
    char principal_instance[40];
    char service[40];
    char service_instance[40];
    char realm[40];
    unsigned char session_key[8];
    cc_int32 kvno;
    cc_int32 string_to_key_type;
    cc_time_t issue_date;
    cc_int32 lifetime;
    cc_uint32 address;
    cc_int32 ticket_size;
    unsigned char ticket[1254];
};
#pragma pack(pop)
#endif
typedef struct cc_credentials_v4_t cc_credentials_v4_t;
#ifndef __x86_64__

struct cc_data {
    cc_uint32 type;
    cc_uint32 length;
    void *data;
};
#else

#pragma pack(push, 2)
struct cc_data {
    cc_uint32 type;
    cc_uint32 length;
    void *data;
};
#pragma pack(pop)
#endif
typedef struct cc_data cc_data;
#ifndef __x86_64__

struct cc_credentials_v5_t {
    char *client;
    char *server;
    cc_data keyblock;
    cc_time_t authtime;
    cc_time_t starttime;
    cc_time_t endtime;
    cc_time_t renew_till;
    cc_uint32 is_skey;
    cc_uint32 ticket_flags;
    cc_data **addresses;
    cc_data ticket;
    cc_data second_ticket;
    cc_data **authdata;
};
#else

#pragma pack(push, 2)
struct cc_credentials_v5_t {
    char *client;
    char *server;
    cc_data keyblock;
    cc_time_t authtime;
    cc_time_t starttime;
    cc_time_t endtime;
    cc_time_t renew_till;
    cc_uint32 is_skey;
    cc_uint32 ticket_flags;
    cc_data **addresses;
    cc_data ticket;
    cc_data second_ticket;
    cc_data **authdata;
};
#pragma pack(pop)
#endif
typedef struct cc_credentials_v5_t cc_credentials_v5_t;
#ifndef __x86_64__

struct cc_credentials_union {
    cc_uint32 version;
    union {
        cc_credentials_v4_t *credentials_v4;
        cc_credentials_v5_t *credentials_v5;
    } credentials;
};
#else

#pragma pack(push, 2)
struct cc_credentials_union {
    cc_uint32 version;
    union {
        cc_credentials_v4_t *credentials_v4;
        cc_credentials_v5_t *credentials_v5;
    } credentials;
};
#pragma pack(pop)
#endif
typedef struct cc_credentials_union cc_credentials_union;
#ifndef __x86_64__
struct cc_credentials_f;
#else

#pragma pack(push, 2)
struct cc_credentials_f;
#pragma pack(pop)
#endif
typedef struct cc_credentials_f cc_credentials_f;
#ifndef __x86_64__

struct cc_credentials_d {
    const cc_credentials_union *data;
    const cc_credentials_f *functions;
    const cc_credentials_f *otherFunctions;
};
#else

#pragma pack(push, 2)
struct cc_credentials_d {
    const cc_credentials_union *data;
    const cc_credentials_f *functions;
    const cc_credentials_f *otherFunctions;
};
#pragma pack(pop)
#endif
typedef struct cc_credentials_d cc_credentials_d;
typedef cc_credentials_d *cc_credentials_t;
#ifndef __x86_64__
struct cc_credentials_iterator_f;
#else

#pragma pack(push, 2)
struct cc_credentials_iterator_f;
#pragma pack(pop)
#endif
typedef struct cc_credentials_iterator_f cc_credentials_iterator_f;
#ifndef __x86_64__

struct cc_credentials_iterator_d {
    const cc_credentials_iterator_f *functions;
    const cc_credentials_iterator_f *vector_functions;
};
#else

#pragma pack(push, 2)
struct cc_credentials_iterator_d {
    const cc_credentials_iterator_f *functions;
    const cc_credentials_iterator_f *vector_functions;
};
#pragma pack(pop)
#endif
typedef struct cc_credentials_iterator_d cc_credentials_iterator_d;
typedef cc_credentials_iterator_d *cc_credentials_iterator_t;
#ifndef __x86_64__
struct cc_string_f;
#else

#pragma pack(push, 2)
struct cc_string_f;
#pragma pack(pop)
#endif
typedef struct cc_string_f cc_string_f;
#ifndef __x86_64__

struct cc_string_d {
    const char *data;
    const cc_string_f *functions;
    const cc_string_f *vector_functions;
};
#else

#pragma pack(push, 2)
struct cc_string_d {
    const char *data;
    const cc_string_f *functions;
    const cc_string_f *vector_functions;
};
#pragma pack(pop)
#endif
typedef struct cc_string_d cc_string_d;
typedef cc_string_d *cc_string_t;
#ifndef __x86_64__

struct cc_context_f {
    cc_int32 (*release)(cc_context_t);
    cc_int32 (*get_change_time)(cc_context_t, cc_time_t *);
    cc_int32 (*get_default_ccache_name)(cc_context_t, cc_string_t *);
    cc_int32 (*open_ccache)(cc_context_t, const char *, cc_ccache_t *);
    cc_int32 (*open_default_ccache)(cc_context_t, cc_ccache_t *);
    cc_int32 (*create_ccache)(cc_context_t, const char *, cc_uint32, const char *, cc_ccache_t *);
    cc_int32 (*create_default_ccache)(cc_context_t, cc_uint32, const char *, cc_ccache_t *);
    cc_int32 (*create_new_ccache)(cc_context_t, cc_uint32, const char *, cc_ccache_t *);
    cc_int32 (*new_ccache_iterator)(cc_context_t, cc_ccache_iterator_t *);
    cc_int32 (*lock)(cc_context_t, cc_uint32, cc_uint32);
    cc_int32 (*unlock)(cc_context_t);
    cc_int32 (*compare)(cc_context_t, cc_context_t, cc_uint32 *);
    cc_int32 (*wait_for_change)(cc_context_t);
};
#else

#pragma pack(push, 2)
struct cc_context_f {
    cc_int32 (*release)(cc_context_t);
    cc_int32 (*get_change_time)(cc_context_t, cc_time_t *);
    cc_int32 (*get_default_ccache_name)(cc_context_t, cc_string_t *);
    cc_int32 (*open_ccache)(cc_context_t, const char *, cc_ccache_t *);
    cc_int32 (*open_default_ccache)(cc_context_t, cc_ccache_t *);
    cc_int32 (*create_ccache)(cc_context_t, const char *, cc_uint32, const char *, cc_ccache_t *);
    cc_int32 (*create_default_ccache)(cc_context_t, cc_uint32, const char *, cc_ccache_t *);
    cc_int32 (*create_new_ccache)(cc_context_t, cc_uint32, const char *, cc_ccache_t *);
    cc_int32 (*new_ccache_iterator)(cc_context_t, cc_ccache_iterator_t *);
    cc_int32 (*lock)(cc_context_t, cc_uint32, cc_uint32);
    cc_int32 (*unlock)(cc_context_t);
    cc_int32 (*compare)(cc_context_t, cc_context_t, cc_uint32 *);
    cc_int32 (*wait_for_change)(cc_context_t);
};
#pragma pack(pop)
#endif
#ifndef __x86_64__

struct cc_ccache_f {
    cc_int32 (*release)(cc_ccache_t);
    cc_int32 (*destroy)(cc_ccache_t);
    cc_int32 (*set_default)(cc_ccache_t);
    cc_int32 (*get_credentials_version)(cc_ccache_t, cc_uint32 *);
    cc_int32 (*get_name)(cc_ccache_t, cc_string_t *);
    cc_int32 (*get_principal)(cc_ccache_t, cc_uint32, cc_string_t *);
    cc_int32 (*set_principal)(cc_ccache_t, cc_uint32, const char *);
    cc_int32 (*store_credentials)(cc_ccache_t, const cc_credentials_union *);
    cc_int32 (*remove_credentials)(cc_ccache_t, cc_credentials_t);
    cc_int32 (*new_credentials_iterator)(cc_ccache_t, cc_credentials_iterator_t *);
    cc_int32 (*move)(cc_ccache_t, cc_ccache_t);
    cc_int32 (*lock)(cc_ccache_t, cc_uint32, cc_uint32);
    cc_int32 (*unlock)(cc_ccache_t);
    cc_int32 (*get_last_default_time)(cc_ccache_t, cc_time_t *);
    cc_int32 (*get_change_time)(cc_ccache_t, cc_time_t *);
    cc_int32 (*compare)(cc_ccache_t, cc_ccache_t, cc_uint32 *);
    cc_int32 (*get_kdc_time_offset)(cc_ccache_t, cc_uint32, cc_time_t *);
    cc_int32 (*set_kdc_time_offset)(cc_ccache_t, cc_uint32, cc_time_t);
    cc_int32 (*clear_kdc_time_offset)(cc_ccache_t, cc_uint32);
    cc_int32 (*wait_for_change)(cc_ccache_t);
};
#else

#pragma pack(push, 2)
struct cc_ccache_f {
    cc_int32 (*release)(cc_ccache_t);
    cc_int32 (*destroy)(cc_ccache_t);
    cc_int32 (*set_default)(cc_ccache_t);
    cc_int32 (*get_credentials_version)(cc_ccache_t, cc_uint32 *);
    cc_int32 (*get_name)(cc_ccache_t, cc_string_t *);
    cc_int32 (*get_principal)(cc_ccache_t, cc_uint32, cc_string_t *);
    cc_int32 (*set_principal)(cc_ccache_t, cc_uint32, const char *);
    cc_int32 (*store_credentials)(cc_ccache_t, const cc_credentials_union *);
    cc_int32 (*remove_credentials)(cc_ccache_t, cc_credentials_t);
    cc_int32 (*new_credentials_iterator)(cc_ccache_t, cc_credentials_iterator_t *);
    cc_int32 (*move)(cc_ccache_t, cc_ccache_t);
    cc_int32 (*lock)(cc_ccache_t, cc_uint32, cc_uint32);
    cc_int32 (*unlock)(cc_ccache_t);
    cc_int32 (*get_last_default_time)(cc_ccache_t, cc_time_t *);
    cc_int32 (*get_change_time)(cc_ccache_t, cc_time_t *);
    cc_int32 (*compare)(cc_ccache_t, cc_ccache_t, cc_uint32 *);
    cc_int32 (*get_kdc_time_offset)(cc_ccache_t, cc_uint32, cc_time_t *);
    cc_int32 (*set_kdc_time_offset)(cc_ccache_t, cc_uint32, cc_time_t);
    cc_int32 (*clear_kdc_time_offset)(cc_ccache_t, cc_uint32);
    cc_int32 (*wait_for_change)(cc_ccache_t);
};
#pragma pack(pop)
#endif
#ifndef __x86_64__

struct cc_string_f {
    cc_int32 (*release)(cc_string_t);
};
#else

#pragma pack(push, 2)
struct cc_string_f {
    cc_int32 (*release)(cc_string_t);
};
#pragma pack(pop)
#endif
#ifndef __x86_64__

struct cc_credentials_f {
    cc_int32 (*release)(cc_credentials_t);
    cc_int32 (*compare)(cc_credentials_t, cc_credentials_t, cc_uint32 *);
};
#else

#pragma pack(push, 2)
struct cc_credentials_f {
    cc_int32 (*release)(cc_credentials_t);
    cc_int32 (*compare)(cc_credentials_t, cc_credentials_t, cc_uint32 *);
};
#pragma pack(pop)
#endif
#ifndef __x86_64__

struct cc_ccache_iterator_f {
    cc_int32 (*release)(cc_ccache_iterator_t);
    cc_int32 (*next)(cc_ccache_iterator_t, cc_ccache_t *);
    cc_int32 (*clone)(cc_ccache_iterator_t, cc_ccache_iterator_t *);
};
#else

#pragma pack(push, 2)
struct cc_ccache_iterator_f {
    cc_int32 (*release)(cc_ccache_iterator_t);
    cc_int32 (*next)(cc_ccache_iterator_t, cc_ccache_t *);
    cc_int32 (*clone)(cc_ccache_iterator_t, cc_ccache_iterator_t *);
};
#pragma pack(pop)
#endif
#ifndef __x86_64__

struct cc_credentials_iterator_f {
    cc_int32 (*release)(cc_credentials_iterator_t);
    cc_int32 (*next)(cc_credentials_iterator_t, cc_credentials_t *);
    cc_int32 (*clone)(cc_credentials_iterator_t, cc_credentials_iterator_t *);
};
#else

#pragma pack(push, 2)
struct cc_credentials_iterator_f {
    cc_int32 (*release)(cc_credentials_iterator_t);
    cc_int32 (*next)(cc_credentials_iterator_t, cc_credentials_t *);
    cc_int32 (*clone)(cc_credentials_iterator_t, cc_credentials_iterator_t *);
};
#pragma pack(pop)
#endif
cc_int32 cc_initialize(cc_context_t *out_context, cc_int32 in_version, cc_int32 *out_supported_version, const char **out_vendor) __attribute__((deprecated("No longer supported.")));

#ifdef __cplusplus
}
#endif
