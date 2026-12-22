// Placeholder bodies for what Kerberos declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Kerberos/Kerberos.h>
#import <Kerberos/CredentialsCache.h>
#import <Kerberos/CredentialsCache2.h>
#import <Kerberos/KerberosLogin.h>
#import <Kerberos/com_err.h>
#import <Kerberos/gssapi.h>
#import <Kerberos/gssapi_generic.h>
#import <Kerberos/gssapi_krb5.h>
#import <Kerberos/krb5.h>
#import <Kerberos/locate_plugin.h>
#import <Kerberos/preauth_plugin.h>
#import <Kerberos/profile.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Kerberos: %s is not implemented\n", name);
    abort();
}

KLStatus KLAcquireInitialTickets(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, KLPrincipal *outPrincipal, char **outCredCacheName) { Stop(__func__); }
KLStatus KLAcquireInitialTicketsWithPassword(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inPassword, char **outCredCacheName) { Stop(__func__); }
KLStatus KLAcquireNewInitialTicketCredentialsWithPassword(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inPassword, krb5_context inV5Context, KLBoolean *outGotV4Credentials, KLBoolean *outGotV5Credentials, void *outV4Credentials, krb5_creds *outV5Credentials) { Stop(__func__); }
KLStatus KLAcquireNewInitialTickets(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, KLPrincipal *outPrincipal, char **outCredCacheName) { Stop(__func__); }
KLStatus KLAcquireNewInitialTicketsWithKeytab(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inKeytabName, char **outCredCacheName) { Stop(__func__); }
KLStatus KLAcquireNewInitialTicketsWithPassword(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inPassword, char **outCredCacheName) { Stop(__func__); }
KLStatus KLAcquireNewTickets(KLPrincipal inPrincipal, KLPrincipal *outPrincipal, char **outCredCacheName) { Stop(__func__); }
KLStatus KLAcquireNewTicketsWithPassword(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inPassword, char **outCredCacheName) { Stop(__func__); }
KLStatus KLAcquireTickets(KLPrincipal inPrincipal, KLPrincipal *outPrincipal, char **outCredCacheName) { Stop(__func__); }
KLStatus KLAcquireTicketsWithPassword(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inPassword, char **outCredCacheName) { Stop(__func__); }
KLStatus KLCacheHasValidTickets(KLPrincipal inPrincipal, KLKerberosVersion inKerberosVersion, KLBoolean *outFoundValidTickets, KLPrincipal *outPrincipal, char **outCredCacheName) { Stop(__func__); }
KLStatus KLCancelAllDialogs(void) { Stop(__func__); }
KLStatus KLChangePassword(KLPrincipal inPrincipal) { Stop(__func__); }
KLStatus KLChangePasswordWithPasswords(KLPrincipal inPrincipal, const char *inOldPassword, const char *inNewPassword, KLBoolean *outRejected, char **outRejectionError, char **outRejectionDescription) { Stop(__func__); }
KLStatus KLComparePrincipal(KLPrincipal inFirstPrincipal, KLPrincipal inSecondPrincipal, KLBoolean *outAreEquivalent) { Stop(__func__); }
KLSize KLCountKerberosRealms(void) { Stop(__func__); }
KLStatus KLCreateLoginOptions(KLLoginOptions *outOptions) { Stop(__func__); }
KLStatus KLCreatePrincipalFromKerberos5Principal(krb5_principal inKerberos5Principal, KLPrincipal *outPrincipal) { Stop(__func__); }
KLStatus KLCreatePrincipalFromPrincipal(KLPrincipal inPrincipal, KLPrincipal *outPrincipal) { Stop(__func__); }
KLStatus KLCreatePrincipalFromString(const char *inFullPrincipal, KLKerberosVersion inKerberosVersion, KLPrincipal *outPrincipal) { Stop(__func__); }
KLStatus KLCreatePrincipalFromTriplet(const char *inName, const char *inInstance, const char *inRealm, KLPrincipal *outPrincipal) { Stop(__func__); }
KLStatus KLDestroyTickets(KLPrincipal inPrincipal) { Stop(__func__); }
KLStatus KLDisposeLoginOptions(KLLoginOptions ioOptions) { Stop(__func__); }
KLStatus KLDisposePrincipal(KLPrincipal inPrincipal) { Stop(__func__); }
KLStatus KLDisposeString(char *inStringToDispose) { Stop(__func__); }
KLStatus KLFindKerberosRealmByName(const char *inRealmName, KLIndex *outIndex) { Stop(__func__); }
KLStatus KLGetApplicationOptions(void *outAppOptions) { Stop(__func__); }
KLStatus KLGetDefaultLoginOption(const KLDefaultLoginOption inOption, void *ioBuffer, KLSize *ioBufferSize) { Stop(__func__); }
KLStatus KLGetDisplayStringFromPrincipal(KLPrincipal inPrincipal, KLKerberosVersion inKerberosVersion, char **outFullPrincipal) { Stop(__func__); }
KLStatus KLGetErrorString(KLStatus inError, char **outErrorString) { Stop(__func__); }
KLStatus KLGetIdleCallback(KLIdleCallback *inCallback, KLRefCon *inRefCon) { Stop(__func__); }
KLStatus KLGetKerberosDefaultRealm(KLIndex *outIndex) { Stop(__func__); }
KLStatus KLGetKerberosDefaultRealmByName(char **outRealmName) { Stop(__func__); }
KLStatus KLGetKerberosRealm(KLIndex inIndex, char **outRealmName) { Stop(__func__); }
KLStatus KLGetStringFromPrincipal(KLPrincipal inPrincipal, KLKerberosVersion inKerberosVersion, char **outFullPrincipal) { Stop(__func__); }
KLStatus KLGetTripletFromPrincipal(KLPrincipal inPrincipal, char **outName, char **outInstance, char **outRealm) { Stop(__func__); }
KLStatus KLHandleError(KLStatus inError, KLDialogIdentifier inDialogIdentifier, KLBoolean inShowAlert) { Stop(__func__); }
KLStatus KLInsertKerberosRealm(KLIndex inInsertBeforeIndex, const char *inRealmName) { Stop(__func__); }
KLStatus KLLastChangedTime(KLTime *outLastChangedTime) { Stop(__func__); }
KLStatus KLLoginOptionsSetAddressless(KLLoginOptions ioOptions, KLBoolean inAddressless) { Stop(__func__); }
KLStatus KLLoginOptionsSetForwardable(KLLoginOptions ioOptions, KLBoolean inForwardable) { Stop(__func__); }
KLStatus KLLoginOptionsSetProxiable(KLLoginOptions ioOptions, KLBoolean inProxiable) { Stop(__func__); }
KLStatus KLLoginOptionsSetRenewableLifetime(KLLoginOptions ioOptions, KLLifetime inRenewableLifetime) { Stop(__func__); }
KLStatus KLLoginOptionsSetServiceName(KLLoginOptions ioOptions, const char *inServiceName) { Stop(__func__); }
KLStatus KLLoginOptionsSetTicketLifetime(KLLoginOptions ioOptions, KLLifetime inTicketLifetime) { Stop(__func__); }
KLStatus KLLoginOptionsSetTicketStartTime(KLLoginOptions ioOptions, KLTime inStartTime) { Stop(__func__); }
KLStatus KLRemoveAllKerberosRealms(void) { Stop(__func__); }
KLStatus KLRemoveKerberosRealm(KLIndex inIndex) { Stop(__func__); }
KLStatus KLRenewInitialTickets(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, KLPrincipal *outPrincipal, char **outCredCacheName) { Stop(__func__); }
KLStatus KLSetApplicationOptions(const void *inAppOptions) { Stop(__func__); }
KLStatus KLSetDefaultLoginOption(const KLDefaultLoginOption inOption, const void *inBuffer, const KLSize inBufferSize) { Stop(__func__); }
KLStatus KLSetIdleCallback(const KLIdleCallback inCallback, const KLRefCon inRefCon) { Stop(__func__); }
KLStatus KLSetKerberosDefaultRealm(KLIndex inIndex) { Stop(__func__); }
KLStatus KLSetKerberosDefaultRealmByName(const char *inRealm) { Stop(__func__); }
KLStatus KLSetKerberosRealm(KLIndex inIndex, const char *inRealmName) { Stop(__func__); }
KLStatus KLSetSystemDefaultCache(KLPrincipal inPrincipal) { Stop(__func__); }
KLStatus KLStoreNewInitialTicketCredentials(KLPrincipal inPrincipal, krb5_context inV5Context, void *inV4Credentials, krb5_creds *inV5Credentials, char **outCredCacheName) { Stop(__func__); }
KLStatus KLTicketExpirationTime(KLPrincipal inPrincipal, KLKerberosVersion inKerberosVersion, KLTime *outExpirationTime) { Stop(__func__); }
KLStatus KLTicketStartTime(KLPrincipal inPrincipal, KLKerberosVersion inKerberosVersion, KLTime *outStartTime) { Stop(__func__); }
KLStatus KLValidateInitialTickets(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, char **outCredCacheName) { Stop(__func__); }
KLStatus KLVerifyInitialTicketCredentials(void *inV4Credentials, krb5_creds *inV5Credentials, KLBoolean inFailIfNoHostKey) { Stop(__func__); }
KLStatus KLVerifyInitialTickets(KLPrincipal inPrincipal, KLBoolean inFailIfNoHostKey, char **outCredCacheName) { Stop(__func__); }
errcode_t add_error_table(const struct error_table *et) { Stop(__func__); }
OM_uint32 apple_gss_krb5_export_authdata_if_relevant_context(OM_uint32 *minor_status, gss_ctx_id_t *context_handle, OM_uint32 version, void **kctx) { Stop(__func__); }
OM_uint32 apple_gss_krb5_free_authdata_if_relevant(OM_uint32 *minor_status, void *kctx) { Stop(__func__); }
cc_int32 cc_close(apiCB *in_context, ccache_p **ioCCache) { Stop(__func__); }
cc_int32 cc_create(apiCB *in_context, const char *in_name, const char *in_principal, cc_int32 in_version, cc_uint32 in_flags, ccache_p **out_ccache) { Stop(__func__); }
cc_int32 cc_destroy(apiCB *in_context, ccache_p **io_ccache) { Stop(__func__); }
cc_int32 cc_free_NC_info(apiCB *in_context, infoNC ***io_info) { Stop(__func__); }
cc_int32 cc_free_creds(apiCB *in_context, cred_union **io_cred_union) { Stop(__func__); }
cc_int32 cc_free_name(apiCB *in_context, char **io_name) { Stop(__func__); }
cc_int32 cc_free_principal(apiCB *in_context, char **io_principal) { Stop(__func__); }
cc_int32 cc_get_NC_info(apiCB *in_context, infoNC ***out_info) { Stop(__func__); }
cc_int32 cc_get_change_time(apiCB *in_context, cc_time_t *out_change_time) { Stop(__func__); }
cc_int32 cc_get_cred_version(apiCB *in_context, ccache_p *in_ccache, cc_int32 *out_version) { Stop(__func__); }
cc_int32 cc_get_name(apiCB *in_context, ccache_p *in_ccache, char **out_name) { Stop(__func__); }
cc_int32 cc_get_principal(apiCB *in_context, ccache_p *in_ccache, char **out_principal) { Stop(__func__); }
cc_int32 cc_initialize(cc_context_t *out_context, cc_int32 in_version, cc_int32 *out_supported_version, const char **out_vendor) { Stop(__func__); }
cc_int32 cc_open(apiCB *in_context, const char *in_name, cc_int32 in_version, cc_uint32 in_flags, ccache_p **out_ccache) { Stop(__func__); }
cc_int32 cc_remove_cred(apiCB *in_context, ccache_p *in_ccache, cred_union in_credentials) { Stop(__func__); }
cc_int32 cc_seq_fetch_NCs_begin(apiCB *in_context, ccache_cit **out_nc_iterator) { Stop(__func__); }
cc_int32 cc_seq_fetch_NCs_end(apiCB *in_context, ccache_cit **io_nc_iterator) { Stop(__func__); }
cc_int32 cc_seq_fetch_NCs_next(apiCB *in_context, ccache_p **out_ccache, ccache_cit *in_nc_iterator) { Stop(__func__); }
cc_int32 cc_seq_fetch_creds_begin(apiCB *in_context, const ccache_p *in_ccache, ccache_cit **out_ccache_iterator) { Stop(__func__); }
cc_int32 cc_seq_fetch_creds_end(apiCB *in_context, ccache_cit **io_ccache_iterator) { Stop(__func__); }
cc_int32 cc_seq_fetch_creds_next(apiCB *in_context, cred_union **out_cred_union, ccache_cit *in_ccache_iterator) { Stop(__func__); }
cc_int32 cc_set_principal(apiCB *in_context, ccache_p *in_ccache, cc_int32 in_version, char *in_principal) { Stop(__func__); }
cc_int32 cc_shutdown(apiCB **io_context) { Stop(__func__); }
cc_int32 cc_store(apiCB *in_context, ccache_p *in_ccache, cred_union in_credentials) { Stop(__func__); }
void com_err(const char *progname, errcode_t code, const char *format, ...) { Stop(__func__); }
void com_err_va(const char *progname, errcode_t code, const char *format, va_list args) { Stop(__func__); }
const char *error_message(errcode_t code) { Stop(__func__); }
OM_uint32 gss_accept_sec_context(OM_uint32 * argument0, gss_ctx_id_t * argument1, gss_cred_id_t argument2, gss_buffer_t argument3, gss_channel_bindings_t argument4, gss_name_t * argument5, gss_OID * argument6, gss_buffer_t argument7, OM_uint32 * argument8, OM_uint32 * argument9, gss_cred_id_t * argument10) { Stop(__func__); }
OM_uint32 gss_acquire_cred(OM_uint32 * argument0, gss_name_t argument1, OM_uint32 argument2, gss_OID_set argument3, gss_cred_usage_t argument4, gss_cred_id_t * argument5, gss_OID_set * argument6, OM_uint32 * argument7) { Stop(__func__); }
OM_uint32 gss_add_cred(OM_uint32 * argument0, gss_cred_id_t argument1, gss_name_t argument2, gss_OID argument3, gss_cred_usage_t argument4, OM_uint32 argument5, OM_uint32 argument6, gss_cred_id_t * argument7, gss_OID_set * argument8, OM_uint32 * argument9, OM_uint32 * argument10) { Stop(__func__); }
OM_uint32 gss_add_oid_set_member(OM_uint32 * argument0, gss_OID argument1, gss_OID_set * argument2) { Stop(__func__); }
OM_uint32 gss_canonicalize_name(OM_uint32 * argument0, const gss_name_t argument1, const gss_OID argument2, gss_name_t * argument3) { Stop(__func__); }
OM_uint32 gss_compare_name(OM_uint32 * argument0, gss_name_t argument1, gss_name_t argument2, int * argument3) { Stop(__func__); }
OM_uint32 gss_context_time(OM_uint32 * argument0, gss_ctx_id_t argument1, OM_uint32 * argument2) { Stop(__func__); }
OM_uint32 gss_create_empty_oid_set(OM_uint32 * argument0, gss_OID_set * argument1) { Stop(__func__); }
OM_uint32 gss_delete_sec_context(OM_uint32 * argument0, gss_ctx_id_t * argument1, gss_buffer_t argument2) { Stop(__func__); }
OM_uint32 gss_display_name(OM_uint32 * argument0, gss_name_t argument1, gss_buffer_t argument2, gss_OID * argument3) { Stop(__func__); }
OM_uint32 gss_display_status(OM_uint32 * argument0, OM_uint32 argument1, int argument2, gss_OID argument3, OM_uint32 * argument4, gss_buffer_t argument5) { Stop(__func__); }
OM_uint32 gss_duplicate_name(OM_uint32 * argument0, const gss_name_t argument1, gss_name_t * argument2) { Stop(__func__); }
OM_uint32 gss_export_name(OM_uint32 * argument0, const gss_name_t argument1, gss_buffer_t argument2) { Stop(__func__); }
OM_uint32 gss_export_sec_context(OM_uint32 * argument0, gss_ctx_id_t * argument1, gss_buffer_t argument2) { Stop(__func__); }
OM_uint32 gss_get_mic(OM_uint32 * argument0, gss_ctx_id_t argument1, gss_qop_t argument2, gss_buffer_t argument3, gss_buffer_t argument4) { Stop(__func__); }
OM_uint32 gss_import_name(OM_uint32 * argument0, gss_buffer_t argument1, gss_OID argument2, gss_name_t * argument3) { Stop(__func__); }
OM_uint32 gss_import_sec_context(OM_uint32 * argument0, gss_buffer_t argument1, gss_ctx_id_t * argument2) { Stop(__func__); }
OM_uint32 gss_indicate_mechs(OM_uint32 * argument0, gss_OID_set * argument1) { Stop(__func__); }
OM_uint32 gss_init_sec_context(OM_uint32 * argument0, gss_cred_id_t argument1, gss_ctx_id_t * argument2, gss_name_t argument3, gss_OID argument4, OM_uint32 argument5, OM_uint32 argument6, gss_channel_bindings_t argument7, gss_buffer_t argument8, gss_OID * argument9, gss_buffer_t argument10, OM_uint32 * argument11, OM_uint32 * argument12) { Stop(__func__); }
OM_uint32 gss_inquire_context(OM_uint32 * argument0, gss_ctx_id_t argument1, gss_name_t * argument2, gss_name_t * argument3, OM_uint32 * argument4, gss_OID * argument5, OM_uint32 * argument6, int * argument7, int * argument8) { Stop(__func__); }
OM_uint32 gss_inquire_cred(OM_uint32 * argument0, gss_cred_id_t argument1, gss_name_t * argument2, OM_uint32 * argument3, gss_cred_usage_t * argument4, gss_OID_set * argument5) { Stop(__func__); }
OM_uint32 gss_inquire_cred_by_mech(OM_uint32 * argument0, gss_cred_id_t argument1, gss_OID argument2, gss_name_t * argument3, OM_uint32 * argument4, OM_uint32 * argument5, gss_cred_usage_t * argument6) { Stop(__func__); }
OM_uint32 gss_inquire_mechs_for_name(OM_uint32 * argument0, const gss_name_t argument1, gss_OID_set * argument2) { Stop(__func__); }
OM_uint32 gss_inquire_names_for_mech(OM_uint32 * argument0, gss_OID argument1, gss_OID_set * argument2) { Stop(__func__); }
OM_uint32 gss_krb5_ccache_name(OM_uint32 *minor_status, const char *name, const char **out_name) { Stop(__func__); }
OM_uint32 gss_krb5_copy_ccache(OM_uint32 *minor_status, gss_cred_id_t cred_handle, krb5_ccache out_ccache) { Stop(__func__); }
OM_uint32 gss_krb5_export_lucid_sec_context(OM_uint32 *minor_status, gss_ctx_id_t *context_handle, OM_uint32 version, void **kctx) { Stop(__func__); }
OM_uint32 gss_krb5_free_lucid_sec_context(OM_uint32 *minor_status, void *kctx) { Stop(__func__); }
OM_uint32 gss_krb5_get_tkt_flags(OM_uint32 *minor_status, gss_ctx_id_t context_handle, krb5_flags *ticket_flags) { Stop(__func__); }
OM_uint32 gss_krb5_set_allowable_enctypes(OM_uint32 *minor_status, gss_cred_id_t cred, OM_uint32 num_ktypes, krb5_enctype *ktypes) { Stop(__func__); }
OM_uint32 gss_krb5_ui(OM_uint32 * argument0, OM_uint32 argument1) { Stop(__func__); }
OM_uint32 gss_oid_to_str(OM_uint32 * argument0, gss_OID argument1, gss_buffer_t argument2) { Stop(__func__); }
OM_uint32 gss_process_context_token(OM_uint32 * argument0, gss_ctx_id_t argument1, gss_buffer_t argument2) { Stop(__func__); }
OM_uint32 gss_release_buffer(OM_uint32 * argument0, gss_buffer_t argument1) { Stop(__func__); }
OM_uint32 gss_release_cred(OM_uint32 * argument0, gss_cred_id_t * argument1) { Stop(__func__); }
OM_uint32 gss_release_name(OM_uint32 * argument0, gss_name_t * argument1) { Stop(__func__); }
OM_uint32 gss_release_oid(OM_uint32 * argument0, gss_OID * argument1) { Stop(__func__); }
OM_uint32 gss_release_oid_set(OM_uint32 * argument0, gss_OID_set * argument1) { Stop(__func__); }
OM_uint32 gss_seal(OM_uint32 * argument0, gss_ctx_id_t argument1, int argument2, int argument3, gss_buffer_t argument4, int * argument5, gss_buffer_t argument6) { Stop(__func__); }
OM_uint32 gss_sign(OM_uint32 * argument0, gss_ctx_id_t argument1, int argument2, gss_buffer_t argument3, gss_buffer_t argument4) { Stop(__func__); }
OM_uint32 gss_str_to_oid(OM_uint32 * argument0, gss_buffer_t argument1, gss_OID * argument2) { Stop(__func__); }
OM_uint32 gss_test_oid_set_member(OM_uint32 * argument0, gss_OID argument1, gss_OID_set argument2, int * argument3) { Stop(__func__); }
OM_uint32 gss_unseal(OM_uint32 * argument0, gss_ctx_id_t argument1, gss_buffer_t argument2, gss_buffer_t argument3, int * argument4, int * argument5) { Stop(__func__); }
OM_uint32 gss_unwrap(OM_uint32 * argument0, gss_ctx_id_t argument1, gss_buffer_t argument2, gss_buffer_t argument3, int * argument4, gss_qop_t * argument5) { Stop(__func__); }
OM_uint32 gss_verify(OM_uint32 * argument0, gss_ctx_id_t argument1, gss_buffer_t argument2, gss_buffer_t argument3, int * argument4) { Stop(__func__); }
OM_uint32 gss_verify_mic(OM_uint32 * argument0, gss_ctx_id_t argument1, gss_buffer_t argument2, gss_buffer_t argument3, gss_qop_t * argument4) { Stop(__func__); }
OM_uint32 gss_wrap(OM_uint32 * argument0, gss_ctx_id_t argument1, int argument2, gss_qop_t argument3, gss_buffer_t argument4, int * argument5, gss_buffer_t argument6) { Stop(__func__); }
OM_uint32 gss_wrap_size_limit(OM_uint32 * argument0, gss_ctx_id_t argument1, int argument2, gss_qop_t argument3, OM_uint32 argument4, OM_uint32 * argument5) { Stop(__func__); }
void initialize_asn1_error_table(void) { Stop(__func__); }
void initialize_k524_error_table(void) { Stop(__func__); }
void initialize_krb5_error_table(void) { Stop(__func__); }
void initialize_prof_error_table(void) { Stop(__func__); }
krb5_error_code krb5_425_conv_principal(krb5_context argument0, const char * name, const char * instance, const char * realm, krb5_principal * princ) { Stop(__func__); }
krb5_error_code krb5_524_conv_principal(krb5_context context, krb5_const_principal princ, char *name, char *inst, char *realm) { Stop(__func__); }
int krb5_524_convert_creds(krb5_context context, krb5_creds *v5creds, struct credentials *v4creds) { Stop(__func__); }
krb5_boolean krb5_address_compare(krb5_context argument0, const krb5_address * argument1, const krb5_address * argument2) { Stop(__func__); }
int krb5_address_order(krb5_context argument0, const krb5_address * argument1, const krb5_address * argument2) { Stop(__func__); }
krb5_boolean krb5_address_search(krb5_context argument0, const krb5_address * argument1, krb5_address *const * argument2) { Stop(__func__); }
krb5_error_code krb5_aname_to_localname(krb5_context argument0, krb5_const_principal argument1, int argument2, char * argument3) { Stop(__func__); }
void krb5_appdefault_boolean(krb5_context context, const char *appname, const krb5_data *realm, const char *option, int default_value, int *ret_value) { Stop(__func__); }
void krb5_appdefault_string(krb5_context context, const char *appname, const krb5_data *realm, const char *option, const char *default_value, char **ret_value) { Stop(__func__); }
krb5_error_code krb5_auth_con_free(krb5_context argument0, krb5_auth_context argument1) { Stop(__func__); }
krb5_error_code krb5_auth_con_genaddrs(krb5_context argument0, krb5_auth_context argument1, int argument2, int argument3) { Stop(__func__); }
krb5_error_code krb5_auth_con_get_checksum_func(krb5_context argument0, krb5_auth_context argument1, krb5_mk_req_checksum_func * argument2, void ** argument3) { Stop(__func__); }
krb5_error_code krb5_auth_con_getaddrs(krb5_context argument0, krb5_auth_context argument1, krb5_address ** argument2, krb5_address ** argument3) { Stop(__func__); }
krb5_error_code krb5_auth_con_getauthenticator(krb5_context argument0, krb5_auth_context argument1, krb5_authenticator ** argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_getflags(krb5_context argument0, krb5_auth_context argument1, krb5_int32 * argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_getkey(krb5_context argument0, krb5_auth_context argument1, krb5_keyblock ** argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_getlocalseqnumber(krb5_context argument0, krb5_auth_context argument1, krb5_int32 * argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_getrcache(krb5_context argument0, krb5_auth_context argument1, krb5_rcache * argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_getrecvsubkey(krb5_context argument0, krb5_auth_context argument1, krb5_keyblock ** argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_getremoteseqnumber(krb5_context argument0, krb5_auth_context argument1, krb5_int32 * argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_getsendsubkey(krb5_context argument0, krb5_auth_context argument1, krb5_keyblock ** argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_init(krb5_context argument0, krb5_auth_context * argument1) { Stop(__func__); }
krb5_error_code krb5_auth_con_set_checksum_func(krb5_context argument0, krb5_auth_context argument1, krb5_mk_req_checksum_func argument2, void * argument3) { Stop(__func__); }
krb5_error_code krb5_auth_con_setaddrs(krb5_context argument0, krb5_auth_context argument1, krb5_address * argument2, krb5_address * argument3) { Stop(__func__); }
krb5_error_code krb5_auth_con_setflags(krb5_context argument0, krb5_auth_context argument1, krb5_int32 argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_setports(krb5_context argument0, krb5_auth_context argument1, krb5_address * argument2, krb5_address * argument3) { Stop(__func__); }
krb5_error_code krb5_auth_con_setrcache(krb5_context argument0, krb5_auth_context argument1, krb5_rcache argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_setrecvsubkey(krb5_context argument0, krb5_auth_context argument1, krb5_keyblock * argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_setsendsubkey(krb5_context argument0, krb5_auth_context argument1, krb5_keyblock * argument2) { Stop(__func__); }
krb5_error_code krb5_auth_con_setuseruserkey(krb5_context argument0, krb5_auth_context argument1, krb5_keyblock * argument2) { Stop(__func__); }
krb5_error_code krb5_build_principal(krb5_context argument0, krb5_principal * argument1, unsigned int argument2, const char * argument3, ...) { Stop(__func__); }
krb5_error_code krb5_build_principal_alloc_va(krb5_context argument0, krb5_principal * argument1, unsigned int argument2, const char * argument3, va_list argument4) { Stop(__func__); }
krb5_error_code krb5_build_principal_ext(krb5_context argument0, krb5_principal * argument1, unsigned int argument2, const char * argument3, ...) { Stop(__func__); }
krb5_error_code krb5_c_block_size(krb5_context context, krb5_enctype enctype, size_t *blocksize) { Stop(__func__); }
krb5_error_code krb5_c_checksum_length(krb5_context context, krb5_cksumtype cksumtype, size_t *length) { Stop(__func__); }
krb5_error_code krb5_c_decrypt(krb5_context context, const krb5_keyblock *key, krb5_keyusage usage, const krb5_data *cipher_state, const krb5_enc_data *input, krb5_data *output) { Stop(__func__); }
krb5_error_code krb5_c_encrypt(krb5_context context, const krb5_keyblock *key, krb5_keyusage usage, const krb5_data *cipher_state, const krb5_data *input, krb5_enc_data *output) { Stop(__func__); }
krb5_error_code krb5_c_encrypt_length(krb5_context context, krb5_enctype enctype, size_t inputlen, size_t *length) { Stop(__func__); }
krb5_error_code krb5_c_enctype_compare(krb5_context context, krb5_enctype e1, krb5_enctype e2, krb5_boolean *similar) { Stop(__func__); }
krb5_error_code krb5_c_free_state(krb5_context context, const krb5_keyblock *key, krb5_data *state) { Stop(__func__); }
krb5_error_code krb5_c_init_state(krb5_context context, const krb5_keyblock *key, krb5_keyusage usage, krb5_data *new_state) { Stop(__func__); }
krb5_boolean krb5_c_is_coll_proof_cksum(krb5_cksumtype ctype) { Stop(__func__); }
krb5_boolean krb5_c_is_keyed_cksum(krb5_cksumtype ctype) { Stop(__func__); }
krb5_error_code krb5_c_keyed_checksum_types(krb5_context context, krb5_enctype enctype, unsigned int *count, krb5_cksumtype **cksumtypes) { Stop(__func__); }
krb5_error_code krb5_c_make_checksum(krb5_context context, krb5_cksumtype cksumtype, const krb5_keyblock *key, krb5_keyusage usage, const krb5_data *input, krb5_checksum *cksum) { Stop(__func__); }
krb5_error_code krb5_c_make_random_key(krb5_context context, krb5_enctype enctype, krb5_keyblock *k5_random_key) { Stop(__func__); }
krb5_error_code krb5_c_random_add_entropy(krb5_context context, unsigned int randsource_id, const krb5_data *data) { Stop(__func__); }
krb5_error_code krb5_c_random_make_octets(krb5_context context, krb5_data *data) { Stop(__func__); }
krb5_error_code krb5_c_random_os_entropy(krb5_context context, int strong, int *success) { Stop(__func__); }
krb5_error_code krb5_c_random_seed(krb5_context context, krb5_data *data) { Stop(__func__); }
krb5_error_code krb5_c_string_to_key(krb5_context context, krb5_enctype enctype, const krb5_data *string, const krb5_data *salt, krb5_keyblock *key) { Stop(__func__); }
krb5_error_code krb5_c_string_to_key_with_params(krb5_context context, krb5_enctype enctype, const krb5_data *string, const krb5_data *salt, const krb5_data *params, krb5_keyblock *key) { Stop(__func__); }
krb5_boolean krb5_c_valid_cksumtype(krb5_cksumtype ctype) { Stop(__func__); }
krb5_boolean krb5_c_valid_enctype(krb5_enctype ktype) { Stop(__func__); }
krb5_error_code krb5_c_verify_checksum(krb5_context context, const krb5_keyblock *key, krb5_keyusage usage, const krb5_data *data, const krb5_checksum *cksum, krb5_boolean *valid) { Stop(__func__); }
krb5_error_code krb5_calculate_checksum(krb5_context context, krb5_cksumtype ctype, krb5_const_pointer in, size_t in_length, krb5_const_pointer seed, size_t seed_length, krb5_checksum *outcksum) { Stop(__func__); }
krb5_error_code krb5_cc_cache_match(krb5_context context, krb5_principal client, krb5_ccache *id) { Stop(__func__); }
krb5_error_code krb5_cc_close(krb5_context context, krb5_ccache cache) { Stop(__func__); }
krb5_error_code krb5_cc_copy_creds(krb5_context context, krb5_ccache incc, krb5_ccache outcc) { Stop(__func__); }
krb5_error_code krb5_cc_default(krb5_context argument0, krb5_ccache * argument1) { Stop(__func__); }
const char * krb5_cc_default_name(krb5_context argument0) { Stop(__func__); }
krb5_error_code krb5_cc_destroy(krb5_context context, krb5_ccache cache) { Stop(__func__); }
krb5_error_code krb5_cc_end_seq_get(krb5_context context, krb5_ccache cache, krb5_cc_cursor *cursor) { Stop(__func__); }
krb5_error_code krb5_cc_gen_new(krb5_context context, krb5_ccache *cache) { Stop(__func__); }
krb5_error_code krb5_cc_get_config(krb5_context argument0, krb5_ccache argument1, krb5_const_principal argument2, const char * argument3, krb5_data * argument4) { Stop(__func__); }
const char *krb5_cc_get_name(krb5_context context, krb5_ccache cache) { Stop(__func__); }
krb5_error_code krb5_cc_get_principal(krb5_context context, krb5_ccache cache, krb5_principal *principal) { Stop(__func__); }
const char *krb5_cc_get_type(krb5_context context, krb5_ccache cache) { Stop(__func__); }
krb5_error_code krb5_cc_initialize(krb5_context context, krb5_ccache cache, krb5_principal principal) { Stop(__func__); }
krb5_error_code krb5_cc_last_change_time(krb5_context context, krb5_ccache ccache, krb5_timestamp *change_time) { Stop(__func__); }
krb5_error_code krb5_cc_lock(krb5_context context, krb5_ccache ccache) { Stop(__func__); }
krb5_error_code krb5_cc_move(krb5_context context, krb5_ccache src, krb5_ccache dst) { Stop(__func__); }
krb5_error_code krb5_cc_new_unique(krb5_context context, const char *type, const char *hint, krb5_ccache *id) { Stop(__func__); }
krb5_error_code krb5_cc_next_cred(krb5_context context, krb5_ccache cache, krb5_cc_cursor *cursor, krb5_creds *creds) { Stop(__func__); }
krb5_error_code krb5_cc_remove_cred(krb5_context context, krb5_ccache cache, krb5_flags flags, krb5_creds *creds) { Stop(__func__); }
krb5_error_code krb5_cc_resolve(krb5_context argument0, const char * argument1, krb5_ccache * argument2) { Stop(__func__); }
krb5_error_code krb5_cc_retrieve_cred(krb5_context context, krb5_ccache cache, krb5_flags flags, krb5_creds *mcreds, krb5_creds *creds) { Stop(__func__); }
krb5_error_code krb5_cc_set_config(krb5_context argument0, krb5_ccache argument1, krb5_const_principal argument2, const char * argument3, krb5_data * argument4) { Stop(__func__); }
krb5_error_code krb5_cc_set_default_name(krb5_context argument0, const char * argument1) { Stop(__func__); }
krb5_error_code krb5_cc_set_flags(krb5_context context, krb5_ccache cache, krb5_flags flags) { Stop(__func__); }
krb5_error_code krb5_cc_start_seq_get(krb5_context context, krb5_ccache cache, krb5_cc_cursor *cursor) { Stop(__func__); }
krb5_error_code krb5_cc_store_cred(krb5_context context, krb5_ccache cache, krb5_creds *creds) { Stop(__func__); }
krb5_error_code krb5_cc_unlock(krb5_context context, krb5_ccache ccache) { Stop(__func__); }
krb5_error_code krb5_cccol_cursor_free(krb5_context context, krb5_cccol_cursor *cursor) { Stop(__func__); }
krb5_error_code krb5_cccol_cursor_new(krb5_context context, krb5_cccol_cursor *cursor) { Stop(__func__); }
krb5_error_code krb5_cccol_cursor_next(krb5_context context, krb5_cccol_cursor cursor, krb5_ccache *ccache) { Stop(__func__); }
krb5_error_code krb5_cccol_last_change_time(krb5_context context, krb5_timestamp *change_time) { Stop(__func__); }
krb5_error_code krb5_cccol_lock(krb5_context context) { Stop(__func__); }
krb5_error_code krb5_cccol_unlock(krb5_context context) { Stop(__func__); }
krb5_error_code krb5_change_password(krb5_context context, krb5_creds *creds, char *newpw, int *result_code, krb5_data *result_code_string, krb5_data *result_string) { Stop(__func__); }
size_t krb5_checksum_size(krb5_context context, krb5_cksumtype ctype) { Stop(__func__); }
krb5_error_code krb5_cksumtype_to_string(krb5_cksumtype argument0, char * argument1, size_t argument2) { Stop(__func__); }
void krb5_clear_error_message(krb5_context argument0) { Stop(__func__); }
krb5_error_code krb5_copy_addresses(krb5_context argument0, krb5_address *const * argument1, krb5_address *** argument2) { Stop(__func__); }
krb5_error_code krb5_copy_authdata(krb5_context argument0, krb5_authdata *const * argument1, krb5_authdata *** argument2) { Stop(__func__); }
krb5_error_code krb5_copy_authenticator(krb5_context argument0, const krb5_authenticator * argument1, krb5_authenticator ** argument2) { Stop(__func__); }
krb5_error_code krb5_copy_checksum(krb5_context argument0, const krb5_checksum * argument1, krb5_checksum ** argument2) { Stop(__func__); }
krb5_error_code krb5_copy_context(krb5_context argument0, krb5_context * argument1) { Stop(__func__); }
krb5_error_code krb5_copy_creds(krb5_context argument0, const krb5_creds * argument1, krb5_creds ** argument2) { Stop(__func__); }
krb5_error_code krb5_copy_data(krb5_context argument0, const krb5_data * argument1, krb5_data ** argument2) { Stop(__func__); }
krb5_error_code krb5_copy_keyblock(krb5_context argument0, const krb5_keyblock * argument1, krb5_keyblock ** argument2) { Stop(__func__); }
krb5_error_code krb5_copy_keyblock_contents(krb5_context argument0, const krb5_keyblock * argument1, krb5_keyblock * argument2) { Stop(__func__); }
krb5_error_code krb5_copy_principal(krb5_context argument0, krb5_const_principal argument1, krb5_principal * argument2) { Stop(__func__); }
krb5_error_code krb5_copy_ticket(krb5_context argument0, const krb5_ticket * argument1, krb5_ticket ** argument2) { Stop(__func__); }
krb5_error_code krb5_decode_ticket(const krb5_data *code, krb5_ticket **rep) { Stop(__func__); }
krb5_error_code krb5_decrypt(krb5_context context, krb5_const_pointer inptr, krb5_pointer outptr, size_t size, krb5_encrypt_block *eblock, krb5_pointer ivec) { Stop(__func__); }
krb5_error_code krb5_deltat_to_string(krb5_deltat argument0, char * argument1, size_t argument2) { Stop(__func__); }
krb5_enctype krb5_eblock_enctype(krb5_context context, const krb5_encrypt_block *eblock) { Stop(__func__); }
krb5_error_code krb5_encrypt(krb5_context context, krb5_const_pointer inptr, krb5_pointer outptr, size_t size, krb5_encrypt_block *eblock, krb5_pointer ivec) { Stop(__func__); }
size_t krb5_encrypt_size(size_t length, krb5_enctype crypto) { Stop(__func__); }
krb5_error_code krb5_enctype_to_string(krb5_enctype argument0, char * argument1, size_t argument2) { Stop(__func__); }
krb5_error_code krb5_finish_key(krb5_context context, krb5_encrypt_block *eblock) { Stop(__func__); }
krb5_error_code krb5_finish_random_key(krb5_context context, const krb5_encrypt_block *eblock, krb5_pointer *ptr) { Stop(__func__); }
void krb5_free_addresses(krb5_context argument0, krb5_address ** argument1) { Stop(__func__); }
void krb5_free_ap_rep_enc_part(krb5_context argument0, krb5_ap_rep_enc_part * argument1) { Stop(__func__); }
void krb5_free_authdata(krb5_context argument0, krb5_authdata ** argument1) { Stop(__func__); }
void krb5_free_authenticator(krb5_context argument0, krb5_authenticator * argument1) { Stop(__func__); }
void krb5_free_checksum(krb5_context argument0, krb5_checksum * argument1) { Stop(__func__); }
void krb5_free_checksum_contents(krb5_context argument0, krb5_checksum * argument1) { Stop(__func__); }
void krb5_free_cksumtypes(krb5_context argument0, krb5_cksumtype * argument1) { Stop(__func__); }
void krb5_free_context(krb5_context argument0) { Stop(__func__); }
void krb5_free_cred_contents(krb5_context argument0, krb5_creds * argument1) { Stop(__func__); }
void krb5_free_creds(krb5_context argument0, krb5_creds * argument1) { Stop(__func__); }
void krb5_free_data(krb5_context argument0, krb5_data * argument1) { Stop(__func__); }
void krb5_free_data_contents(krb5_context argument0, krb5_data * argument1) { Stop(__func__); }
void krb5_free_default_realm(krb5_context argument0, char * argument1) { Stop(__func__); }
void krb5_free_error(krb5_context argument0, krb5_error * argument1) { Stop(__func__); }
void krb5_free_error_message(krb5_context argument0, const char * argument1) { Stop(__func__); }
krb5_error_code krb5_free_host_realm(krb5_context argument0, char *const * argument1) { Stop(__func__); }
void krb5_free_keyblock(krb5_context argument0, krb5_keyblock * argument1) { Stop(__func__); }
void krb5_free_keyblock_contents(krb5_context argument0, krb5_keyblock * argument1) { Stop(__func__); }
krb5_error_code krb5_free_keytab_entry_contents(krb5_context argument0, krb5_keytab_entry * argument1) { Stop(__func__); }
void krb5_free_principal(krb5_context argument0, krb5_principal argument1) { Stop(__func__); }
void krb5_free_tgt_creds(krb5_context argument0, krb5_creds ** argument1) { Stop(__func__); }
void krb5_free_ticket(krb5_context argument0, krb5_ticket * argument1) { Stop(__func__); }
void krb5_free_unparsed_name(krb5_context argument0, char * argument1) { Stop(__func__); }
krb5_error_code krb5_fwd_tgt_creds(krb5_context argument0, krb5_auth_context argument1, char * argument2, krb5_principal argument3, krb5_principal argument4, krb5_ccache argument5, int forwardable, krb5_data * argument7) { Stop(__func__); }
krb5_error_code krb5_get_credentials(krb5_context argument0, krb5_flags argument1, krb5_ccache argument2, krb5_creds * argument3, krb5_creds ** argument4) { Stop(__func__); }
krb5_error_code krb5_get_credentials_renew(krb5_context argument0, krb5_flags argument1, krb5_ccache argument2, krb5_creds * argument3, krb5_creds ** argument4) { Stop(__func__); }
krb5_error_code krb5_get_credentials_validate(krb5_context argument0, krb5_flags argument1, krb5_ccache argument2, krb5_creds * argument3, krb5_creds ** argument4) { Stop(__func__); }
krb5_error_code krb5_get_default_realm(krb5_context argument0, char ** argument1) { Stop(__func__); }
const char * krb5_get_error_message(krb5_context argument0, krb5_error_code argument1) { Stop(__func__); }
krb5_error_code krb5_get_host_realm(krb5_context argument0, const char * argument1, char *** argument2) { Stop(__func__); }
krb5_error_code krb5_get_init_creds_keytab(krb5_context context, krb5_creds *creds, krb5_principal client, krb5_keytab arg_keytab, krb5_deltat start_time, char *in_tkt_service, krb5_get_init_creds_opt *k5_gic_options) { Stop(__func__); }
krb5_error_code krb5_get_init_creds_opt_alloc(krb5_context context, krb5_get_init_creds_opt **opt) { Stop(__func__); }
void krb5_get_init_creds_opt_free(krb5_context context, krb5_get_init_creds_opt *opt) { Stop(__func__); }
void krb5_get_init_creds_opt_init(krb5_get_init_creds_opt *opt) { Stop(__func__); }
void krb5_get_init_creds_opt_set_address_list(krb5_get_init_creds_opt *opt, krb5_address **addresses) { Stop(__func__); }
void krb5_get_init_creds_opt_set_canonicalize(krb5_get_init_creds_opt *opt, int canonicalize) { Stop(__func__); }
void krb5_get_init_creds_opt_set_change_password_prompt(krb5_get_init_creds_opt *opt, int prompt) { Stop(__func__); }
void krb5_get_init_creds_opt_set_etype_list(krb5_get_init_creds_opt *opt, krb5_enctype *etype_list, int etype_list_length) { Stop(__func__); }
void krb5_get_init_creds_opt_set_forwardable(krb5_get_init_creds_opt *opt, int forwardable) { Stop(__func__); }
krb5_error_code krb5_get_init_creds_opt_set_pa(krb5_context context, krb5_get_init_creds_opt *opt, const char *attr, const char *value) { Stop(__func__); }
void krb5_get_init_creds_opt_set_preauth_list(krb5_get_init_creds_opt *opt, krb5_preauthtype *preauth_list, int preauth_list_length) { Stop(__func__); }
krb5_error_code krb5_get_init_creds_opt_set_process_last_req(krb5_context argument0, krb5_get_init_creds_opt * argument1, krb5_gic_process_last_req argument2, void * argument3) { Stop(__func__); }
void krb5_get_init_creds_opt_set_proxiable(krb5_get_init_creds_opt *opt, int proxiable) { Stop(__func__); }
void krb5_get_init_creds_opt_set_renew_life(krb5_get_init_creds_opt *opt, krb5_deltat renew_life) { Stop(__func__); }
void krb5_get_init_creds_opt_set_salt(krb5_get_init_creds_opt *opt, krb5_data *salt) { Stop(__func__); }
void krb5_get_init_creds_opt_set_tkt_life(krb5_get_init_creds_opt *opt, krb5_deltat tkt_life) { Stop(__func__); }
krb5_error_code krb5_get_init_creds_password(krb5_context context, krb5_creds *creds, krb5_principal client, char *password, krb5_prompter_fct prompter, void *data, krb5_deltat start_time, char *in_tkt_service, krb5_get_init_creds_opt *k5_gic_options) { Stop(__func__); }
krb5_error_code krb5_get_permitted_enctypes(krb5_context argument0, krb5_enctype ** argument1) { Stop(__func__); }
krb5_error_code krb5_get_profile(krb5_context argument0, struct _profile_t ** argument1) { Stop(__func__); }
krb5_prompt_type *krb5_get_prompt_types(krb5_context context) { Stop(__func__); }
krb5_error_code krb5_get_renewed_creds(krb5_context context, krb5_creds *creds, krb5_principal client, krb5_ccache ccache, char *in_tkt_service) { Stop(__func__); }
krb5_error_code krb5_get_server_rcache(krb5_context argument0, const krb5_data * argument1, krb5_rcache * argument2) { Stop(__func__); }
krb5_error_code krb5_get_time_offsets(krb5_context argument0, krb5_timestamp * argument1, krb5_int32 * argument2) { Stop(__func__); }
krb5_error_code krb5_get_validated_creds(krb5_context context, krb5_creds *creds, krb5_principal client, krb5_ccache ccache, char *in_tkt_service) { Stop(__func__); }
OM_uint32 krb5_gss_register_acceptor_identity(const char * argument0) { Stop(__func__); }
krb5_error_code krb5_init_context(krb5_context * argument0) { Stop(__func__); }
krb5_error_code krb5_init_keyblock(krb5_context argument0, krb5_enctype enctype, size_t length, krb5_keyblock ** out) { Stop(__func__); }
krb5_error_code krb5_init_random_key(krb5_context context, const krb5_encrypt_block *eblock, const krb5_keyblock *keyblock, krb5_pointer *ptr) { Stop(__func__); }
krb5_error_code krb5_init_secure_context(krb5_context * argument0) { Stop(__func__); }
krb5_boolean krb5_is_config_principal(krb5_context argument0, krb5_const_principal argument1) { Stop(__func__); }
krb5_boolean krb5_is_referral_realm(const krb5_data * argument0) { Stop(__func__); }
krb5_boolean krb5_is_thread_safe(void) { Stop(__func__); }
krb5_error_code krb5_kt_add_entry(krb5_context argument0, krb5_keytab argument1, krb5_keytab_entry * argument2) { Stop(__func__); }
krb5_error_code krb5_kt_close(krb5_context context, krb5_keytab keytab) { Stop(__func__); }
krb5_error_code krb5_kt_default(krb5_context argument0, krb5_keytab * argument1) { Stop(__func__); }
krb5_error_code krb5_kt_default_name(krb5_context argument0, char * argument1, int argument2) { Stop(__func__); }
krb5_error_code krb5_kt_end_seq_get(krb5_context context, krb5_keytab keytab, krb5_kt_cursor *cursor) { Stop(__func__); }
krb5_error_code krb5_kt_get_entry(krb5_context context, krb5_keytab keytab, krb5_const_principal principal, krb5_kvno vno, krb5_enctype enctype, krb5_keytab_entry *entry) { Stop(__func__); }
krb5_error_code krb5_kt_get_name(krb5_context context, krb5_keytab keytab, char *name, unsigned int namelen) { Stop(__func__); }
const char * krb5_kt_get_type(krb5_context argument0, krb5_keytab keytab) { Stop(__func__); }
krb5_error_code krb5_kt_next_entry(krb5_context context, krb5_keytab keytab, krb5_keytab_entry *entry, krb5_kt_cursor *cursor) { Stop(__func__); }
krb5_error_code krb5_kt_read_service_key(krb5_context argument0, krb5_pointer argument1, krb5_principal argument2, krb5_kvno argument3, krb5_enctype argument4, krb5_keyblock ** argument5) { Stop(__func__); }
krb5_error_code krb5_kt_remove_entry(krb5_context argument0, krb5_keytab argument1, krb5_keytab_entry * argument2) { Stop(__func__); }
krb5_error_code krb5_kt_resolve(krb5_context argument0, const char * argument1, krb5_keytab * argument2) { Stop(__func__); }
krb5_error_code krb5_kt_start_seq_get(krb5_context context, krb5_keytab keytab, krb5_kt_cursor *cursor) { Stop(__func__); }
krb5_boolean krb5_kuserok(krb5_context argument0, krb5_principal argument1, const char * argument2) { Stop(__func__); }
krb5_error_code krb5_mk_1cred(krb5_context argument0, krb5_auth_context argument1, krb5_creds * argument2, krb5_data ** argument3, krb5_replay_data * argument4) { Stop(__func__); }
krb5_error_code krb5_mk_error(krb5_context argument0, const krb5_error * argument1, krb5_data * argument2) { Stop(__func__); }
krb5_error_code krb5_mk_ncred(krb5_context argument0, krb5_auth_context argument1, krb5_creds ** argument2, krb5_data ** argument3, krb5_replay_data * argument4) { Stop(__func__); }
krb5_error_code krb5_mk_priv(krb5_context argument0, krb5_auth_context argument1, const krb5_data * argument2, krb5_data * argument3, krb5_replay_data * argument4) { Stop(__func__); }
krb5_error_code krb5_mk_rep(krb5_context argument0, krb5_auth_context argument1, krb5_data * argument2) { Stop(__func__); }
krb5_error_code krb5_mk_req(krb5_context argument0, krb5_auth_context * argument1, krb5_flags argument2, char * argument3, char * argument4, krb5_data * argument5, krb5_ccache argument6, krb5_data * argument7) { Stop(__func__); }
krb5_error_code krb5_mk_req_extended(krb5_context argument0, krb5_auth_context * argument1, krb5_flags argument2, krb5_data * argument3, krb5_creds * argument4, krb5_data * argument5) { Stop(__func__); }
krb5_error_code krb5_mk_safe(krb5_context argument0, krb5_auth_context argument1, const krb5_data * argument2, krb5_data * argument3, krb5_replay_data * argument4) { Stop(__func__); }
krb5_error_code krb5_os_localaddr(krb5_context argument0, krb5_address *** argument1) { Stop(__func__); }
krb5_error_code krb5_parse_name(krb5_context argument0, const char * argument1, krb5_principal * argument2) { Stop(__func__); }
krb5_error_code krb5_parse_name_flags(krb5_context argument0, const char * argument1, int argument2, krb5_principal * argument3) { Stop(__func__); }
krb5_error_code krb5_principal2salt(krb5_context argument0, krb5_const_principal argument1, krb5_data * argument2) { Stop(__func__); }
krb5_boolean krb5_principal_compare(krb5_context argument0, krb5_const_principal argument1, krb5_const_principal argument2) { Stop(__func__); }
krb5_error_code krb5_process_key(krb5_context context, krb5_encrypt_block *eblock, const krb5_keyblock *key) { Stop(__func__); }
krb5_error_code krb5_prompter_posix(krb5_context context, void *data, const char *name, const char *banner, int num_prompts, krb5_prompt prompts[]) { Stop(__func__); }
krb5_error_code krb5_random_key(krb5_context context, const krb5_encrypt_block *eblock, krb5_pointer ptr, krb5_keyblock **keyblock) { Stop(__func__); }
krb5_error_code krb5_rd_cred(krb5_context argument0, krb5_auth_context argument1, krb5_data * argument2, krb5_creds *** argument3, krb5_replay_data * argument4) { Stop(__func__); }
krb5_error_code krb5_rd_error(krb5_context argument0, const krb5_data * argument1, krb5_error ** argument2) { Stop(__func__); }
krb5_error_code krb5_rd_priv(krb5_context argument0, krb5_auth_context argument1, const krb5_data * argument2, krb5_data * argument3, krb5_replay_data * argument4) { Stop(__func__); }
krb5_error_code krb5_rd_rep(krb5_context argument0, krb5_auth_context argument1, const krb5_data * argument2, krb5_ap_rep_enc_part ** argument3) { Stop(__func__); }
krb5_error_code krb5_rd_req(krb5_context argument0, krb5_auth_context * argument1, const krb5_data * argument2, krb5_const_principal argument3, krb5_keytab argument4, krb5_flags * argument5, krb5_ticket ** argument6) { Stop(__func__); }
krb5_error_code krb5_rd_safe(krb5_context argument0, krb5_auth_context argument1, const krb5_data * argument2, krb5_data * argument3, krb5_replay_data * argument4) { Stop(__func__); }
krb5_error_code krb5_read_password(krb5_context argument0, const char * argument1, const char * argument2, char * argument3, unsigned int * argument4) { Stop(__func__); }
krb5_boolean krb5_realm_compare(krb5_context argument0, krb5_const_principal argument1, krb5_const_principal argument2) { Stop(__func__); }
krb5_error_code krb5_recvauth(krb5_context argument0, krb5_auth_context * argument1, krb5_pointer argument2, char * argument3, krb5_principal argument4, krb5_int32 argument5, krb5_keytab argument6, krb5_ticket ** argument7) { Stop(__func__); }
krb5_error_code krb5_recvauth_version(krb5_context argument0, krb5_auth_context * argument1, krb5_pointer argument2, krb5_principal argument3, krb5_int32 argument4, krb5_keytab argument5, krb5_ticket ** argument6, krb5_data * argument7) { Stop(__func__); }
krb5_error_code krb5_salttype_to_string(krb5_int32 argument0, char * argument1, size_t argument2) { Stop(__func__); }
krb5_error_code krb5_sendauth(krb5_context argument0, krb5_auth_context * argument1, krb5_pointer argument2, char * argument3, krb5_principal argument4, krb5_principal argument5, krb5_flags argument6, krb5_data * argument7, krb5_creds * argument8, krb5_ccache argument9, krb5_error ** argument10, krb5_ap_rep_enc_part ** argument11, krb5_creds ** argument12) { Stop(__func__); }
krb5_error_code krb5_server_decrypt_ticket_keytab(krb5_context context, const krb5_keytab kt, krb5_ticket *ticket) { Stop(__func__); }
krb5_error_code krb5_set_default_realm(krb5_context argument0, const char * argument1) { Stop(__func__); }
krb5_error_code krb5_set_default_tgs_enctypes(krb5_context argument0, const krb5_enctype * argument1) { Stop(__func__); }
void krb5_set_error_message(krb5_context argument0, krb5_error_code argument1, const char * argument2, ...) { Stop(__func__); }
krb5_error_code krb5_set_password(krb5_context context, krb5_creds *creds, char *newpw, krb5_principal change_password_for, int *result_code, krb5_data *result_code_string, krb5_data *result_string) { Stop(__func__); }
krb5_error_code krb5_set_password_using_ccache(krb5_context context, krb5_ccache ccache, char *newpw, krb5_principal change_password_for, int *result_code, krb5_data *result_code_string, krb5_data *result_string) { Stop(__func__); }
krb5_error_code krb5_set_principal_realm(krb5_context argument0, krb5_principal argument1, const char * argument2) { Stop(__func__); }
krb5_error_code krb5_set_real_time(krb5_context argument0, krb5_timestamp argument1, krb5_int32 argument2) { Stop(__func__); }
krb5_error_code krb5_sname_to_principal(krb5_context argument0, const char * argument1, const char * argument2, krb5_int32 argument3, krb5_principal * argument4) { Stop(__func__); }
krb5_error_code krb5_string_to_cksumtype(char * argument0, krb5_cksumtype * argument1) { Stop(__func__); }
krb5_error_code krb5_string_to_deltat(char * argument0, krb5_deltat * argument1) { Stop(__func__); }
krb5_error_code krb5_string_to_enctype(char * argument0, krb5_enctype * argument1) { Stop(__func__); }
krb5_error_code krb5_string_to_key(krb5_context context, const krb5_encrypt_block *eblock, krb5_keyblock *keyblock, const krb5_data *data, const krb5_data *salt) { Stop(__func__); }
krb5_error_code krb5_string_to_salttype(char * argument0, krb5_int32 * argument1) { Stop(__func__); }
krb5_error_code krb5_string_to_timestamp(char * argument0, krb5_timestamp * argument1) { Stop(__func__); }
krb5_error_code krb5_timeofday(krb5_context argument0, krb5_timestamp * argument1) { Stop(__func__); }
krb5_error_code krb5_timestamp_to_sfstring(krb5_timestamp argument0, char * argument1, size_t argument2, char * argument3) { Stop(__func__); }
krb5_error_code krb5_timestamp_to_string(krb5_timestamp argument0, char * argument1, size_t argument2) { Stop(__func__); }
krb5_error_code krb5_unparse_name(krb5_context argument0, krb5_const_principal argument1, char ** argument2) { Stop(__func__); }
krb5_error_code krb5_unparse_name_ext(krb5_context argument0, krb5_const_principal argument1, char ** argument2, unsigned int * argument3) { Stop(__func__); }
krb5_error_code krb5_unparse_name_flags(krb5_context argument0, krb5_const_principal argument1, int argument2, char ** argument3) { Stop(__func__); }
krb5_error_code krb5_unparse_name_flags_ext(krb5_context argument0, krb5_const_principal argument1, int argument2, char ** argument3, unsigned int * argument4) { Stop(__func__); }
krb5_error_code krb5_us_timeofday(krb5_context argument0, krb5_timestamp * argument1, krb5_int32 * argument2) { Stop(__func__); }
krb5_error_code krb5_use_enctype(krb5_context context, krb5_encrypt_block *eblock, krb5_enctype enctype) { Stop(__func__); }
krb5_error_code krb5_verify_checksum(krb5_context context, krb5_cksumtype ctype, const krb5_checksum *cksum, krb5_const_pointer in, size_t in_length, krb5_const_pointer seed, size_t seed_length) { Stop(__func__); }
krb5_error_code krb5_verify_init_creds(krb5_context context, krb5_creds *creds, krb5_principal ap_req_server, krb5_keytab ap_req_keytab, krb5_ccache *ccache, krb5_verify_init_creds_opt *k5_vic_options) { Stop(__func__); }
void krb5_verify_init_creds_opt_init(krb5_verify_init_creds_opt *k5_vic_options) { Stop(__func__); }
void krb5_verify_init_creds_opt_set_ap_req_nofail(krb5_verify_init_creds_opt *k5_vic_options, int ap_req_nofail) { Stop(__func__); }
void krb5_vset_error_message(krb5_context argument0, krb5_error_code argument1, const char * argument2, va_list argument3) { Stop(__func__); }
void profile_abandon(profile_t profile) { Stop(__func__); }
long profile_add_relation(profile_t profile, const char **names, const char *new_value) { Stop(__func__); }
long profile_clear_relation(profile_t profile, const char **names) { Stop(__func__); }
void profile_configuration_updated(void) { Stop(__func__); }
long profile_flush(profile_t profile) { Stop(__func__); }
long profile_flush_to_buffer(profile_t profile, char **bufp) { Stop(__func__); }
long profile_flush_to_file(profile_t profile, const_profile_filespec_t outfile) { Stop(__func__); }
void profile_free_buffer(profile_t profile, char *buf) { Stop(__func__); }
void profile_free_list(char **list) { Stop(__func__); }
long profile_get_boolean(profile_t profile, const char *name, const char *subname, const char *subsubname, int def_val, int *ret_default) { Stop(__func__); }
long profile_get_integer(profile_t profile, const char *name, const char *subname, const char *subsubname, int def_val, int *ret_default) { Stop(__func__); }
long profile_get_relation_names(profile_t profile, const char **names, char ***ret_names) { Stop(__func__); }
long profile_get_string(profile_t profile, const char *name, const char *subname, const char *subsubname, const char *def_val, char **ret_string) { Stop(__func__); }
long profile_get_subsection_names(profile_t profile, const char **names, char ***ret_names) { Stop(__func__); }
long profile_get_values(profile_t profile, const char *const *names, char ***ret_values) { Stop(__func__); }
long profile_init(const_profile_filespec_t *files, profile_t *ret_profile) { Stop(__func__); }
long profile_init_path(const_profile_filespec_list_t filelist, profile_t *ret_profile) { Stop(__func__); }
long profile_is_modified(profile_t profile, int *modified) { Stop(__func__); }
long profile_is_writable(profile_t profile, int *writable) { Stop(__func__); }
long profile_iterator(void **iter_p, char **ret_name, char **ret_value) { Stop(__func__); }
long profile_iterator_create(profile_t profile, const char *const *names, int flags, void **ret_iter) { Stop(__func__); }
void profile_iterator_free(void **iter_p) { Stop(__func__); }
void profile_release(profile_t profile) { Stop(__func__); }
void profile_release_string(char *str) { Stop(__func__); }
long profile_rename_section(profile_t profile, const char **names, const char *new_name) { Stop(__func__); }
long profile_update_relation(profile_t profile, const char **names, const char *old_value, const char *new_value) { Stop(__func__); }
errcode_t remove_error_table(const struct error_table *et) { Stop(__func__); }
com_err_handler_t reset_com_err_hook(void) { Stop(__func__); }
com_err_handler_t set_com_err_hook(com_err_handler_t handler) { Stop(__func__); }
