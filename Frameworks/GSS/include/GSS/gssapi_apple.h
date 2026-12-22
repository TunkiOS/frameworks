#pragma once
#include <os/availability.h>
#include <stdarg.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

gss_cred_id_t _Nullable GSSCreateCredentialFromUUID(CFUUIDRef _Nonnull uuid) API_AVAILABLE(macos(10.9));
CFErrorRef _Nullable GSSCreateError(gss_const_OID _Nonnull mech, OM_uint32 major_status, OM_uint32 minor_status) API_AVAILABLE(macos(10.10));
gss_name_t _Nullable GSSCreateName(CFTypeRef _Nonnull name, gss_const_OID _Nonnull name_type, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.9));
gss_name_t _Nullable GSSCredentialCopyName(gss_cred_id_t _Nonnull cred) API_AVAILABLE(macos(10.9));
CFUUIDRef _Nullable GSSCredentialCopyUUID(gss_cred_id_t _Nonnull credential) API_AVAILABLE(macos(10.9));
OM_uint32 GSSCredentialGetLifetime(gss_cred_id_t _Nonnull cred) API_AVAILABLE(macos(10.9));
CFStringRef _Nullable GSSNameCreateDisplayString(gss_name_t _Nonnull name) API_AVAILABLE(macos(10.9));
OM_uint32 gss_aapl_change_password(gss_name_t _Nonnull const name, gss_const_OID _Nonnull mech, CFDictionaryRef _Nonnull attributes, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.9));
OM_uint32 gss_aapl_initial_cred(gss_name_t _Nonnull const desired_name, gss_const_OID _Nonnull desired_mech, CFDictionaryRef _Nullable attributes, gss_cred_id_t _Nullable * _Nonnull output_cred_handle, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.7));

#ifdef __cplusplus
}
#endif
