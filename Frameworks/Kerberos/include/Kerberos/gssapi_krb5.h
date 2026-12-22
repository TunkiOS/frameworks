#pragma once
#include <os/availability.h>
#include <stdint.h>
#include <Availability.h>
#include <Kerberos/gssapi.h>
#include <Kerberos/krb5.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const gss_OID_desc *const GSS_KRB5_NT_PRINCIPAL_NAME;
extern const gss_OID_desc *const gss_mech_krb5;
extern const gss_OID_desc *const gss_mech_krb5_old;
extern const gss_OID_set_desc *const gss_mech_set_krb5;
extern const gss_OID_set_desc *const gss_mech_set_krb5_old;
extern const gss_OID_set_desc *const gss_mech_set_krb5_both;
extern const gss_OID_desc *const gss_nt_krb5_name;
extern const gss_OID_desc *const gss_nt_krb5_principal;
extern const gss_OID_desc krb5_gss_oid_array[];

#ifdef __cplusplus
}
#endif

#include <inttypes.h>

typedef uint64_t gss_uint64;

#ifdef __cplusplus
extern "C" {
#endif

struct gss_krb5_lucid_key {
    OM_uint32 type;
    OM_uint32 length;
    void *data;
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
    gss_uint64 send_seq;
    gss_uint64 recv_seq;
    OM_uint32 protocol;
    gss_krb5_rfc1964_keydata_t rfc1964_kd;
    gss_krb5_cfx_keydata_t cfx_kd;
};
typedef struct gss_krb5_lucid_context_v1 gss_krb5_lucid_context_v1_t;

struct gss_krb5_lucid_context_version {
    OM_uint32 version;
};
typedef struct gss_krb5_lucid_context_version gss_krb5_lucid_context_version_t;

struct apple_gss_krb5_authdata_if_relevant_key {
    OM_uint32 type;
    OM_uint32 length;
    void *data;
};
typedef struct apple_gss_krb5_authdata_if_relevant_key apple_gss_krb5_authdata_if_relevant;
OM_uint32 krb5_gss_register_acceptor_identity(const char *) __attribute__((deprecated("No longer supported."))) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
OM_uint32 gss_krb5_get_tkt_flags(OM_uint32 *minor_status, gss_ctx_id_t context_handle, krb5_flags *ticket_flags) __attribute__((deprecated("No longer supported."))) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
OM_uint32 gss_krb5_copy_ccache(OM_uint32 *minor_status, gss_cred_id_t cred_handle, krb5_ccache out_ccache) __attribute__((deprecated("No longer supported."))) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
OM_uint32 gss_krb5_ccache_name(OM_uint32 *minor_status, const char *name, const char **out_name) __attribute__((deprecated("No longer supported."))) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
OM_uint32 gss_krb5_set_allowable_enctypes(OM_uint32 *minor_status, gss_cred_id_t cred, OM_uint32 num_ktypes, krb5_enctype *ktypes) __attribute__((deprecated("No longer supported."))) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
OM_uint32 gss_krb5_export_lucid_sec_context(OM_uint32 *minor_status, gss_ctx_id_t *context_handle, OM_uint32 version, void **kctx) __attribute__((deprecated("No longer supported."))) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
OM_uint32 apple_gss_krb5_export_authdata_if_relevant_context(OM_uint32 *minor_status, gss_ctx_id_t *context_handle, OM_uint32 version, void **kctx) __attribute__((deprecated("No longer supported."))) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
OM_uint32 apple_gss_krb5_free_authdata_if_relevant(OM_uint32 *minor_status, void *kctx) __attribute__((deprecated("No longer supported."))) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
OM_uint32 gss_krb5_free_lucid_sec_context(OM_uint32 *minor_status, void *kctx) __attribute__((deprecated("No longer supported."))) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);

#define GSS_KRB5_UI_ALLOW 1
#define GSS_KRB5_UI_DENY 2
#define GSS_KRB5_UI_PROBE 3

OM_uint32 gss_krb5_ui(OM_uint32 *, OM_uint32) __attribute__((deprecated("No longer supported."))) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
