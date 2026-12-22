// Placeholder bodies for what GSS declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <GSS/GSS.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "GSS: %s is not implemented\n", name);
    abort();
}

gss_cred_id_t _Nullable GSSCreateCredentialFromUUID(CFUUIDRef _Nonnull uuid) { Stop(__func__); }
CFErrorRef _Nullable GSSCreateError(gss_const_OID _Nonnull mech, OM_uint32 major_status, OM_uint32 minor_status) { Stop(__func__); }
gss_name_t _Nullable GSSCreateName(CFTypeRef _Nonnull name, gss_const_OID _Nonnull name_type, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
gss_name_t _Nullable GSSCredentialCopyName(gss_cred_id_t _Nonnull cred) { Stop(__func__); }
CFUUIDRef _Nullable GSSCredentialCopyUUID(gss_cred_id_t _Nonnull credential) { Stop(__func__); }
OM_uint32 GSSCredentialGetLifetime(gss_cred_id_t _Nonnull cred) { Stop(__func__); }
CFStringRef _Nullable GSSNameCreateDisplayString(gss_name_t _Nonnull name) { Stop(__func__); }
OM_uint32 gss_aapl_change_password(gss_name_t _Nonnull const name, gss_const_OID _Nonnull mech, CFDictionaryRef _Nonnull attributes, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OM_uint32 gss_aapl_initial_cred(gss_name_t _Nonnull const desired_name, gss_const_OID _Nonnull desired_mech, CFDictionaryRef _Nullable attributes, gss_cred_id_t _Nullable * _Nonnull output_cred_handle, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
OM_uint32 gss_accept_sec_context(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nullable * _Nonnull context_handle, gss_cred_id_t _Nullable const acceptor_cred_handle, gss_buffer_t _Nullable const input_token, gss_channel_bindings_t _Nullable const input_chan_bindings, gss_name_t _Nullable * _Nullable src_name, gss_OID _Nullable * _Nullable mech_type, gss_buffer_t _Nonnull output_token, OM_uint32 * _Nullable ret_flags, OM_uint32 * _Nullable time_rec, gss_cred_id_t _Nullable * _Nullable delegated_cred_handle) { Stop(__func__); }
OM_uint32 gss_acquire_cred(OM_uint32 * _Nonnull minor_status, gss_name_t _Nullable const desired_name, OM_uint32 time_req, gss_OID_set _Nullable const desired_mechs, gss_cred_usage_t cred_usage, gss_cred_id_t _Nullable * _Nonnull output_cred_handle, gss_OID_set _Nullable * _Nullable actual_mechs, OM_uint32 * _Nullable time_rec) { Stop(__func__); }
OM_uint32 gss_acquire_cred_with_password(OM_uint32 * _Nonnull minor_status, gss_name_t _Nonnull const desired_name, gss_buffer_t _Nonnull const password, OM_uint32 time_req, gss_OID_set _Nullable const desired_mechs, gss_cred_usage_t cred_usage, gss_cred_id_t _Nullable * _Nonnull output_cred_handle, gss_OID_set _Nullable * _Nullable actual_mechs, OM_uint32 * _Nullable time_rec) { Stop(__func__); }
OM_uint32 gss_add_buffer_set_member(OM_uint32 * _Nonnull minor_status, gss_buffer_t _Nonnull const member_buffer, gss_buffer_set_t _Nonnull * _Nonnull buffer_set) { Stop(__func__); }
OM_uint32 gss_add_cred(OM_uint32 * _Nonnull minor_status, gss_cred_id_t _Nullable const input_cred_handle, gss_name_t _Nullable const desired_name, gss_OID _Nullable const desired_mech, gss_cred_usage_t cred_usage, OM_uint32 initiator_time_req, OM_uint32 acceptor_time_req, gss_cred_id_t _Nullable * _Nonnull output_cred_handle, gss_OID_set _Nullable * _Nullable actual_mechs, OM_uint32 * _Nullable initiator_time_rec, OM_uint32 * _Nullable acceptor_time_rec) { Stop(__func__); }
OM_uint32 gss_add_oid_set_member(OM_uint32 * _Nonnull minor_status, gss_const_OID _Nonnull member_oid, gss_OID_set _Nonnull * _Nonnull oid_set) { Stop(__func__); }
OM_uint32 gss_canonicalize_name(OM_uint32 * _Nonnull minor_status, gss_name_t _Nonnull const input_name, gss_OID _Nonnull const mech_type, gss_name_t _Nullable * _Nonnull output_name) { Stop(__func__); }
OM_uint32 gss_compare_name(OM_uint32 * _Nonnull minor_status, gss_name_t _Nonnull const name1_arg, gss_name_t _Nonnull const name2_arg, int * _Nonnull name_equal) { Stop(__func__); }
OM_uint32 gss_context_time(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull const context_handle, OM_uint32 * _Nonnull time_rec) { Stop(__func__); }
OM_uint32 gss_create_empty_buffer_set(OM_uint32 * _Nonnull minor_status, gss_buffer_set_t _Nullable * _Nonnull buffer_set) { Stop(__func__); }
OM_uint32 gss_create_empty_oid_set(OM_uint32 * _Nonnull minor_status, gss_OID_set _Nullable * _Nonnull oid_set) { Stop(__func__); }
OM_uint32 gss_decapsulate_token(gss_const_buffer_t _Nonnull input_token, gss_const_OID _Nonnull oid, gss_buffer_t _Nonnull output_token) { Stop(__func__); }
OM_uint32 gss_delete_sec_context(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nullable * _Nonnull context_handle, gss_buffer_t _Nullable output_token) { Stop(__func__); }
OM_uint32 gss_destroy_cred(OM_uint32 * _Nonnull min_stat, gss_cred_id_t _Nullable * _Nonnull cred_handle) { Stop(__func__); }
OM_uint32 gss_display_mech_attr(OM_uint32 * _Nonnull minor_status, gss_const_OID _Nonnull mech_attr, gss_buffer_t _Nullable name, gss_buffer_t _Nullable short_desc, gss_buffer_t _Nullable long_desc) { Stop(__func__); }
OM_uint32 gss_display_name(OM_uint32 * _Nonnull minor_status, gss_name_t _Nonnull const input_name, gss_buffer_t _Nonnull output_name_buffer, gss_OID _Nullable * _Nullable output_name_type) { Stop(__func__); }
OM_uint32 gss_display_status(OM_uint32 * _Nonnull minor_status, OM_uint32 status_value, int status_type, gss_OID _Nullable const mech_type, OM_uint32 * _Nonnull message_content, gss_buffer_t _Nonnull status_string) { Stop(__func__); }
OM_uint32 gss_duplicate_name(OM_uint32 * _Nonnull minor_status, gss_name_t _Nonnull const src_name, gss_name_t _Nullable * _Nonnull dest_name) { Stop(__func__); }
OM_uint32 gss_duplicate_oid(OM_uint32 * _Nonnull minor_status, gss_OID _Nonnull src_oid, gss_OID _Nullable * _Nonnull dest_oid) { Stop(__func__); }
OM_uint32 gss_encapsulate_token(gss_const_buffer_t _Nonnull input_token, gss_const_OID _Nonnull oid, gss_buffer_t _Nonnull output_token) { Stop(__func__); }
OM_uint32 gss_export_cred(OM_uint32 * _Nonnull minor_status, gss_cred_id_t _Nonnull cred_handle, gss_buffer_t _Nonnull token) { Stop(__func__); }
OM_uint32 gss_export_name(OM_uint32 * _Nonnull minor_status, gss_name_t _Nonnull const input_name, gss_buffer_t _Nonnull exported_name) { Stop(__func__); }
OM_uint32 gss_export_sec_context(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nullable * _Nonnull context_handle, gss_buffer_t _Nullable interprocess_token) { Stop(__func__); }
OM_uint32 gss_get_mic(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull const context_handle, gss_qop_t qop_req, gss_buffer_t _Nonnull const message_buffer, gss_buffer_t _Nonnull message_token) { Stop(__func__); }
OM_uint32 gss_import_cred(OM_uint32 * _Nonnull minor_status, gss_buffer_t _Nonnull token, gss_cred_id_t _Nullable * _Nonnull cred_handle) { Stop(__func__); }
OM_uint32 gss_import_name(OM_uint32 * _Nonnull minor_status, gss_buffer_t _Nonnull const input_name_buffer, gss_const_OID _Nullable input_name_type, gss_name_t _Nullable * _Nonnull output_name) { Stop(__func__); }
OM_uint32 gss_import_sec_context(OM_uint32 * _Nonnull minor_status, gss_buffer_t _Nonnull const interprocess_token, gss_ctx_id_t _Nullable * _Nonnull context_handle) { Stop(__func__); }
OM_uint32 gss_indicate_mechs(OM_uint32 * _Nonnull minor_status, gss_OID_set _Nullable * _Nonnull mech_set) { Stop(__func__); }
OM_uint32 gss_indicate_mechs_by_attrs(OM_uint32 * _Nonnull minor_status, gss_const_OID_set _Nullable desired_mech_attrs, gss_const_OID_set _Nullable except_mech_attrs, gss_const_OID_set _Nullable critical_mech_attrs, gss_OID_set _Nullable * _Nonnull mechs) { Stop(__func__); }
OM_uint32 gss_init_sec_context(OM_uint32 * _Nonnull minor_status, gss_cred_id_t _Nullable const initiator_cred_handle, gss_ctx_id_t _Nullable * _Nonnull context_handle, gss_name_t _Nonnull const target_name, gss_OID _Nullable const input_mech_type, OM_uint32 req_flags, OM_uint32 time_req, gss_channel_bindings_t _Nullable const input_chan_bindings, gss_buffer_t _Nullable const input_token, gss_OID _Nullable * _Nullable actual_mech_type, gss_buffer_t _Nonnull output_token, OM_uint32 * _Nullable ret_flags, OM_uint32 * _Nullable time_rec) { Stop(__func__); }
OM_uint32 gss_inquire_attrs_for_mech(OM_uint32 * _Nonnull minor_status, gss_const_OID _Nonnull mech, gss_OID_set _Nullable * _Nullable mech_attr, gss_OID_set _Nullable * _Nullable known_mech_attrs) { Stop(__func__); }
OM_uint32 gss_inquire_context(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull const context_handle, gss_name_t _Nullable * _Nullable src_name, gss_name_t _Nullable * _Nullable targ_name, OM_uint32 * _Nullable lifetime_rec, gss_OID _Nullable * _Nullable mech_type, OM_uint32 * _Nullable ctx_flags, int * _Nullable locally_initiated, int * _Nullable xopen) { Stop(__func__); }
OM_uint32 gss_inquire_cred(OM_uint32 * _Nonnull minor_status, gss_cred_id_t _Nullable const cred_handle, gss_name_t _Nullable * _Nullable name_ret, OM_uint32 * _Nullable lifetime, gss_cred_usage_t * _Nullable cred_usage, gss_OID_set _Nullable * _Nullable mechanisms) { Stop(__func__); }
OM_uint32 gss_inquire_cred_by_mech(OM_uint32 * _Nonnull minor_status, gss_cred_id_t _Nullable const cred_handle, gss_OID _Nonnull const mech_type, gss_name_t _Nullable * _Nullable cred_name, OM_uint32 * _Nullable initiator_lifetime, OM_uint32 * _Nullable acceptor_lifetime, gss_cred_usage_t * _Nullable cred_usage) { Stop(__func__); }
OM_uint32 gss_inquire_cred_by_oid(OM_uint32 * _Nonnull minor_status, gss_cred_id_t _Nonnull const cred_handle, gss_OID _Nonnull const desired_object, gss_buffer_set_t _Nullable * _Nonnull data_set) { Stop(__func__); }
OM_uint32 gss_inquire_mech_for_saslname(OM_uint32 * _Nonnull minor_status, gss_buffer_t _Nullable const sasl_mech_name, gss_OID _Nullable * _Nonnull mech_type) { Stop(__func__); }
OM_uint32 gss_inquire_mechs_for_name(OM_uint32 * _Nonnull minor_status, gss_name_t _Nonnull const input_name, gss_OID_set _Nullable * _Nonnull mech_types) { Stop(__func__); }
OM_uint32 gss_inquire_name(OM_uint32 * _Nonnull minor_status, gss_name_t _Nonnull input_name, int * _Nonnull name_is_MN, gss_OID _Nullable * _Nullable MN_mech, gss_buffer_set_t _Nullable * _Nullable attrs) { Stop(__func__); }
OM_uint32 gss_inquire_names_for_mech(OM_uint32 * _Nonnull minor_status, gss_const_OID _Nonnull mechanism, gss_OID_set _Nullable * _Nonnull name_types) { Stop(__func__); }
OM_uint32 gss_inquire_saslname_for_mech(OM_uint32 * _Nonnull minor_status, gss_OID _Nonnull const desired_mech, gss_buffer_t _Nullable sasl_mech_name, gss_buffer_t _Nullable mech_name, gss_buffer_t _Nullable mech_description) { Stop(__func__); }
OM_uint32 gss_inquire_sec_context_by_oid(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull const context_handle, gss_OID _Nonnull const desired_object, gss_buffer_set_t _Nonnull * _Nullable data_set) { Stop(__func__); }
OM_uint32 gss_iter_creds(OM_uint32 * _Nonnull min_stat, OM_uint32 flags, gss_const_OID _Nullable mech, void (^ _Nonnull useriter)(gss_OID _Nullable, gss_cred_id_t _Nullable)) { Stop(__func__); }
OM_uint32 gss_iter_creds_f(OM_uint32 * _Nonnull min_stat, OM_uint32 flags, gss_const_OID _Nullable mech, void * _Nullable userctx, void (* _Nonnull useriter)(void * _Nullable, gss_OID _Nullable, gss_cred_id_t _Nullable)) { Stop(__func__); }
OM_uint32 gss_krb5_ccache_name(OM_uint32 * _Nonnull minor_status, const char * _Nullable name, const char * _Nullable * _Nullable out_name) { Stop(__func__); }
OM_uint32 gss_krb5_copy_ccache(OM_uint32 * _Nonnull minor_status, gss_cred_id_t _Nonnull cred, struct krb5_ccache_data * _Nonnull out) { Stop(__func__); }
OM_uint32 gss_krb5_export_lucid_sec_context(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nullable * _Nonnull context_handle, OM_uint32 version, void * _Nonnull * _Nullable rctx) { Stop(__func__); }
OM_uint32 gss_krb5_free_lucid_sec_context(OM_uint32 * _Nonnull minor_status, void * _Nonnull c) { Stop(__func__); }
OM_uint32 gss_krb5_set_allowable_enctypes(OM_uint32 * _Nonnull minor_status, gss_cred_id_t _Nonnull cred, OM_uint32 num_enctypes, int32_t * _Nonnull enctypes) { Stop(__func__); }
int gss_oid_equal(gss_const_OID _Nullable a, gss_const_OID _Nullable b) { Stop(__func__); }
OM_uint32 gss_oid_to_str(OM_uint32 * _Nonnull minor_status, gss_OID _Nonnull oid, gss_buffer_t _Nonnull oid_str) { Stop(__func__); }
OM_uint32 gss_process_context_token(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull const context_handle, gss_buffer_t _Nonnull const token_buffer) { Stop(__func__); }
OM_uint32 gss_pseudo_random(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull context, int prf_key, gss_buffer_t _Nonnull const prf_in, ssize_t desired_output_len, gss_buffer_t _Nonnull prf_out) { Stop(__func__); }
OM_uint32 gss_release_buffer(OM_uint32 * _Nonnull minor_status, gss_buffer_t _Nonnull buffer) { Stop(__func__); }
OM_uint32 gss_release_buffer_set(OM_uint32 * _Nonnull minor_status, gss_buffer_set_t _Nullable * _Nonnull buffer_set) { Stop(__func__); }
OM_uint32 gss_release_cred(OM_uint32 * _Nonnull minor_status, gss_cred_id_t _Nullable * _Nonnull cred_handle) { Stop(__func__); }
OM_uint32 gss_release_name(OM_uint32 * _Nonnull minor_status, gss_name_t _Nullable * _Nonnull input_name) { Stop(__func__); }
OM_uint32 gss_release_oid(OM_uint32 * _Nonnull minor_status, gss_OID _Nullable * _Nonnull oid) { Stop(__func__); }
OM_uint32 gss_release_oid_set(OM_uint32 * _Nonnull minor_status, gss_OID_set _Nullable * _Nonnull set) { Stop(__func__); }
OM_uint32 gss_seal(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull context_handle, int conf_req_flag, int qop_req, gss_buffer_t _Nonnull input_message_buffer, int * _Nonnull conf_state, gss_buffer_t _Nonnull output_message_buffer) { Stop(__func__); }
OM_uint32 gss_set_cred_option(OM_uint32 * _Nonnull minor_status, gss_cred_id_t _Nullable * _Nullable cred_handle, gss_OID _Nonnull const object, gss_buffer_t _Nullable const value) { Stop(__func__); }
OM_uint32 gss_set_sec_context_option(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull * _Nullable context_handle, gss_OID _Nonnull const object, gss_buffer_t _Nullable const value) { Stop(__func__); }
OM_uint32 gss_sign(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull context_handle, int qop_req, gss_buffer_t _Nonnull message_buffer, gss_buffer_t _Nonnull message_token) { Stop(__func__); }
OM_uint32 gss_test_oid_set_member(OM_uint32 * _Nonnull minor_status, gss_const_OID _Nonnull member, gss_OID_set _Nonnull const set, int * _Nonnull present) { Stop(__func__); }
OM_uint32 gss_unseal(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull context_handle, gss_buffer_t _Nonnull input_message_buffer, gss_buffer_t _Nonnull output_message_buffer, int * _Nonnull conf_state, int * _Nonnull qop_state) { Stop(__func__); }
OM_uint32 gss_unwrap(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull const context_handle, gss_buffer_t _Nonnull const input_message_buffer, gss_buffer_t _Nonnull output_message_buffer, int * _Nullable conf_state, gss_qop_t * _Nullable qop_state) { Stop(__func__); }
int gss_userok(gss_name_t _Nonnull const name, const char * _Nonnull user) { Stop(__func__); }
OM_uint32 gss_verify(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull context_handle, gss_buffer_t _Nonnull message_buffer, gss_buffer_t _Nonnull token_buffer, int * _Nonnull qop_state) { Stop(__func__); }
OM_uint32 gss_verify_mic(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull const context_handle, gss_buffer_t _Nonnull const message_buffer, gss_buffer_t _Nonnull const token_buffer, gss_qop_t * _Nullable qop_state) { Stop(__func__); }
OM_uint32 gss_wrap(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull const context_handle, int conf_req_flag, gss_qop_t qop_req, gss_buffer_t _Nonnull const input_message_buffer, int * _Nullable conf_state, gss_buffer_t _Nonnull output_message_buffer) { Stop(__func__); }
OM_uint32 gss_wrap_size_limit(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull const context_handle, int conf_req_flag, gss_qop_t qop_req, OM_uint32 req_output_size, OM_uint32 * _Nonnull max_input_size) { Stop(__func__); }
OM_uint32 gsskrb5_extract_authz_data_from_sec_context(OM_uint32 * _Nonnull minor_status, gss_ctx_id_t _Nonnull context_handle, int ad_type, gss_buffer_t _Nonnull ad_data) { Stop(__func__); }
OM_uint32 gsskrb5_register_acceptor_identity(const char * _Nonnull identity) { Stop(__func__); }
OM_uint32 krb5_gss_register_acceptor_identity(const char * _Nonnull identity) { Stop(__func__); }
