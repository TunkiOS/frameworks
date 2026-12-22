#pragma once
#include <os/availability.h>
#include <Kerberos/CredentialsCache.h>
#include <TargetConditionals.h>
#include <AvailabilityMacros.h>

typedef cc_context_d apiCB;
typedef cc_ccache_d ccache_p;
typedef cc_credentials_iterator_d ccache_cit_creds;
typedef cc_ccache_iterator_d ccache_cit_ccache;
typedef cc_data cc_data_compat;
typedef cc_int32 cc_cred_vers;
typedef cc_int32 cc_result;
typedef cc_uint32 cc_flags;

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

struct cc_credentials_v5_compat {
    char *client;
    char *server;
    cc_data_compat keyblock;
    cc_time_t authtime;
    cc_time_t starttime;
    cc_time_t endtime;
    cc_time_t renew_till;
    cc_uint32 is_skey;
    cc_uint32 ticket_flags;
    cc_data_compat **addresses;
    cc_data_compat ticket;
    cc_data_compat second_ticket;
    cc_data_compat **authdata;
};
#else

#pragma pack(push, 2)
struct cc_credentials_v5_compat {
    char *client;
    char *server;
    cc_data_compat keyblock;
    cc_time_t authtime;
    cc_time_t starttime;
    cc_time_t endtime;
    cc_time_t renew_till;
    cc_uint32 is_skey;
    cc_uint32 ticket_flags;
    cc_data_compat **addresses;
    cc_data_compat ticket;
    cc_data_compat second_ticket;
    cc_data_compat **authdata;
};
#pragma pack(pop)
#endif
typedef struct cc_credentials_v5_compat cc_credentials_v5_compat;

enum {
    MAX_V4_CRED_LEN = 1250
};

enum {
    KRB_NAME_SZ = 40,
    KRB_INSTANCE_SZ = 40,
    KRB_REALM_SZ = 40
};
#ifndef __x86_64__

struct cc_credentials_v4_compat {
    unsigned char kversion;
    char principal[41];
    char principal_instance[41];
    char service[41];
    char service_instance[41];
    char realm[41];
    unsigned char session_key[8];
    cc_int32 kvno;
    cc_int32 str_to_key;
    long issue_date;
    cc_int32 lifetime;
    cc_uint32 address;
    cc_int32 ticket_sz;
    unsigned char ticket[1250];
    unsigned long oops;
};
#else

#pragma pack(push, 2)
struct cc_credentials_v4_compat {
    unsigned char kversion;
    char principal[41];
    char principal_instance[41];
    char service[41];
    char service_instance[41];
    char realm[41];
    unsigned char session_key[8];
    cc_int32 kvno;
    cc_int32 str_to_key;
    long issue_date;
    cc_int32 lifetime;
    cc_uint32 address;
    cc_int32 ticket_sz;
    unsigned char ticket[1250];
    unsigned long oops;
};
#pragma pack(pop)
#endif
typedef struct cc_credentials_v4_compat cc_credentials_v4_compat;
#ifndef __x86_64__

union cred_ptr_union_compat {
    cc_credentials_v4_compat *pV4Cred;
    cc_credentials_v5_compat *pV5Cred;
};
#else

#pragma pack(push, 2)
union cred_ptr_union_compat {
    cc_credentials_v4_compat *pV4Cred;
    cc_credentials_v5_compat *pV5Cred;
};
#pragma pack(pop)
#endif
typedef union cred_ptr_union_compat cred_ptr_union_compat;
#ifndef __x86_64__

struct cred_union {
    cc_int32 cred_type;
    cred_ptr_union_compat cred;
};
#else

#pragma pack(push, 2)
struct cred_union {
    cc_int32 cred_type;
    cred_ptr_union_compat cred;
};
#pragma pack(pop)
#endif
typedef struct cred_union cred_union;
#ifndef __x86_64__

struct infoNC {
    char *name;
    char *principal;
    cc_int32 vers;
};
#else

#pragma pack(push, 2)
struct infoNC {
    char *name;
    char *principal;
    cc_int32 vers;
};
#pragma pack(pop)
#endif
typedef struct infoNC infoNC;
typedef cc_credentials_v4_compat V4Cred_type;
typedef cc_credentials_v5_compat cc_creds;
struct ccache_cit;
typedef struct ccache_cit ccache_cit;

enum {
    CC_API_VER_2 = ccapi_version_2
};

enum {
    CC_NOERROR,
    CC_BADNAME,
    CC_NOTFOUND,
    CC_END,
    CC_IO,
    CC_WRITE,
    CC_NOMEM,
    CC_FORMAT,
    CC_LOCKED,
    CC_BAD_API_VERSION,
    CC_NO_EXIST,
    CC_NOT_SUPP,
    CC_BAD_PARM,
    CC_ERR_CACHE_ATTACH,
    CC_ERR_CACHE_RELEASE,
    CC_ERR_CACHE_FULL,
    CC_ERR_CRED_VERSION
};

enum {
    CC_CRED_UNKNOWN,
    CC_CRED_V4,
    CC_CRED_V5,
    CC_CRED_MAX
};

enum {
    CC_LOCK_UNLOCK = 1,
    CC_LOCK_READER = 2,
    CC_LOCK_WRITER = 3,
    CC_LOCK_NOBLOCK = 16
};
cc_int32 cc_shutdown(apiCB **io_context) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_get_NC_info(apiCB *in_context, infoNC ***out_info) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_get_change_time(apiCB *in_context, cc_time_t *out_change_time) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_open(apiCB *in_context, const char *in_name, cc_int32 in_version, cc_uint32 in_flags, ccache_p **out_ccache) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_create(apiCB *in_context, const char *in_name, const char *in_principal, cc_int32 in_version, cc_uint32 in_flags, ccache_p **out_ccache) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_close(apiCB *in_context, ccache_p **ioCCache) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_destroy(apiCB *in_context, ccache_p **io_ccache) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_seq_fetch_NCs_begin(apiCB *in_context, ccache_cit **out_nc_iterator) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_seq_fetch_NCs_next(apiCB *in_context, ccache_p **out_ccache, ccache_cit *in_nc_iterator) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_seq_fetch_NCs_end(apiCB *in_context, ccache_cit **io_nc_iterator) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_get_name(apiCB *in_context, ccache_p *in_ccache, char **out_name) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_get_cred_version(apiCB *in_context, ccache_p *in_ccache, cc_int32 *out_version) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_set_principal(apiCB *in_context, ccache_p *in_ccache, cc_int32 in_version, char *in_principal) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_get_principal(apiCB *in_context, ccache_p *in_ccache, char **out_principal) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_store(apiCB *in_context, ccache_p *in_ccache, cred_union in_credentials) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_remove_cred(apiCB *in_context, ccache_p *in_ccache, cred_union in_credentials) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_seq_fetch_creds_begin(apiCB *in_context, const ccache_p *in_ccache, ccache_cit **out_ccache_iterator) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_seq_fetch_creds_next(apiCB *in_context, cred_union **out_cred_union, ccache_cit *in_ccache_iterator) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_seq_fetch_creds_end(apiCB *in_context, ccache_cit **io_ccache_iterator) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_free_principal(apiCB *in_context, char **io_principal) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_free_name(apiCB *in_context, char **io_name) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_free_creds(apiCB *in_context, cred_union **io_cred_union) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
cc_int32 cc_free_NC_info(apiCB *in_context, infoNC ***io_info) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));

#ifdef __cplusplus
}
#endif
