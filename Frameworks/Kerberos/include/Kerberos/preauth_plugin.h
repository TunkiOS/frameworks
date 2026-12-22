#pragma once
#include <os/availability.h>
#include <Kerberos/krb5.h>

#ifdef __cplusplus
extern "C" {
#endif

struct _krb5_db_entry_new;
struct _krb5_key_data;
struct _krb5_preauth_client_rock;

#define PA_REAL 0x00000001
#define PA_INFO 0x00000002
#define PA_HARDWARE 0x00000004
#define PA_REQUIRED 0x00000008
#define PA_SUFFICIENT 0x00000010
#define PA_REPLACES_KEY 0x00000020
#define PA_PSEUDO 0x00000080

typedef krb5_error_code (*preauth_get_as_key_proc)(krb5_context, krb5_principal, krb5_enctype, krb5_prompter_fct, void *, krb5_data *, krb5_data *, krb5_keyblock *, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst) krb5plugin_preauth_client_request_type {
    krb5plugin_preauth_client_get_etype = 1,
    krb5plugin_preauth_client_free_etype = 2
};
typedef krb5_error_code (*preauth_get_client_data_proc)(krb5_context, struct _krb5_preauth_client_rock *, krb5_int32, krb5_data **) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef krb5_error_code (*preauth_client_plugin_init_proc)(krb5_context, void **) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef void (*preauth_client_plugin_fini_proc)(krb5_context, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef int (*preauth_client_get_flags_proc)(krb5_context, krb5_preauthtype) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef void (*preauth_client_request_init_proc)(krb5_context, void *, void **) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef void (*preauth_client_request_fini_proc)(krb5_context, void *, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef krb5_error_code (*preauth_client_process_proc)(krb5_context, void *, void *, krb5_get_init_creds_opt *, preauth_get_client_data_proc, struct _krb5_preauth_client_rock *, krb5_kdc_req *, krb5_data *, krb5_data *, krb5_pa_data *, krb5_prompter_fct, void *, preauth_get_as_key_proc, void *, krb5_data *, krb5_data *, krb5_keyblock *, krb5_pa_data ***) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef krb5_error_code (*preauth_client_tryagain_proc)(krb5_context, void *, void *, krb5_get_init_creds_opt *, preauth_get_client_data_proc, struct _krb5_preauth_client_rock *, krb5_kdc_req *, krb5_data *, krb5_data *, krb5_pa_data *, krb5_error *, krb5_prompter_fct, void *, preauth_get_as_key_proc, void *, krb5_data *, krb5_data *, krb5_keyblock *, krb5_pa_data ***) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef krb5_error_code (*preauth_client_supply_gic_opts_proc)(krb5_context, void *, krb5_get_init_creds_opt *, const char *, const char *) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst) krb5plugin_preauth_client_ftable_v1 {
    char *name;
    krb5_preauthtype *pa_type_list;
    krb5_enctype *enctype_list;
    preauth_client_plugin_init_proc init;
    preauth_client_plugin_fini_proc fini;
    preauth_client_get_flags_proc flags;
    preauth_client_request_init_proc request_init;
    preauth_client_request_fini_proc request_fini;
    preauth_client_process_proc process;
    preauth_client_tryagain_proc tryagain;
    preauth_client_supply_gic_opts_proc gic_opts;
};
typedef struct krb5plugin_preauth_client_ftable_v1 krb5plugin_preauth_client_ftable_v1 API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);

enum krb5plugin_preauth_entry_request_type {
    krb5plugin_preauth_entry_request_certificate = 1,
    krb5plugin_preauth_entry_max_time_skew = 2,
    krb5plugin_preauth_keys = 3,
    krb5plugin_preauth_request_body = 4
};
typedef krb5_error_code (*preauth_get_entry_data_proc)(krb5_context, krb5_kdc_req *, struct _krb5_db_entry_new *, krb5_int32, krb5_data **) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef krb5_error_code (*preauth_server_init_proc)(krb5_context, void **, const char **) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef void (*preauth_server_fini_proc)(krb5_context, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef int (*preauth_server_flags_proc)(krb5_context, krb5_preauthtype) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef krb5_error_code (*preauth_server_edata_proc)(krb5_context, krb5_kdc_req *, struct _krb5_db_entry_new *, struct _krb5_db_entry_new *, preauth_get_entry_data_proc, void *, krb5_pa_data *) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef krb5_error_code (*preauth_server_verify_proc)(krb5_context, struct _krb5_db_entry_new *, krb5_data *, krb5_kdc_req *, krb5_enc_tkt_part *, krb5_pa_data *, preauth_get_entry_data_proc, void *, void **, krb5_data **, krb5_authdata ***) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef krb5_error_code (*preauth_server_return_proc)(krb5_context, krb5_pa_data *, struct _krb5_db_entry_new *, krb5_data *, krb5_kdc_req *, krb5_kdc_rep *, struct _krb5_key_data *, krb5_keyblock *, krb5_pa_data **, preauth_get_entry_data_proc, void *, void **) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
typedef krb5_error_code (*preauth_server_free_reqcontext_proc)(krb5_context, void *, void **) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst) krb5plugin_preauth_server_ftable_v1 {
    char *name;
    krb5_preauthtype *pa_type_list;
    preauth_server_init_proc init_proc;
    preauth_server_fini_proc fini_proc;
    preauth_server_flags_proc flags_proc;
    preauth_server_edata_proc edata_proc;
    preauth_server_verify_proc verify_proc;
    preauth_server_return_proc return_proc;
    preauth_server_free_reqcontext_proc freepa_reqcontext_proc;
};
typedef struct krb5plugin_preauth_server_ftable_v1 krb5plugin_preauth_server_ftable_v1 API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
