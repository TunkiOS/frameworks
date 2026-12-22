#pragma once
#include <os/availability.h>
#include <GSS/gssapi.h>

#ifdef __cplusplus
extern "C" {
#endif

extern gss_OID_desc __gss_krb5_nt_principal_oid_desc;
extern gss_OID_desc __gss_krb5_nt_principal_name_oid_desc;
extern gss_OID_desc __gss_krb5_nt_principal_name_referral_oid_desc;

struct gss_krb5_lucid_key {
    OM_uint32 type;
    OM_uint32 length;
    void * _Nullable data;
};
typedef struct gss_krb5_lucid_key gss_krb5_lucid_key_t;

struct gss_krb5_rfc1964_keydata {
    OM_uint32 sign_alg;
    OM_uint32 seal_alg;
    gss_krb5_lucid_key_t ctx_key;
};
typedef struct gss_krb5_rfc1964_keydata gss_krb5_rfc1964_keydata_t;

struct gss_krb5_cfx_keydata {
    OM_uint32 have_acceptor_subkey;
    gss_krb5_lucid_key_t ctx_key;
    gss_krb5_lucid_key_t acceptor_subkey;
};
typedef struct gss_krb5_cfx_keydata gss_krb5_cfx_keydata_t;

struct gss_krb5_lucid_context_v1 {
    OM_uint32 version;
    OM_uint32 initiate;
    OM_uint32 endtime;
    OM_uint64 send_seq;
    OM_uint64 recv_seq;
    OM_uint32 protocol;
    gss_krb5_rfc1964_keydata_t rfc1964_kd;
    gss_krb5_cfx_keydata_t cfx_kd;
};
typedef struct gss_krb5_lucid_context_v1 gss_krb5_lucid_context_v1_t;

struct gss_krb5_lucid_context_version {
    OM_uint32 version;
};
typedef struct gss_krb5_lucid_context_version gss_krb5_lucid_context_version_t;

#ifdef __cplusplus
}
#endif
