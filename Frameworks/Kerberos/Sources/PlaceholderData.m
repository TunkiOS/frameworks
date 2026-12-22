// The constants Kerberos exports, with the values the installed library holds.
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

gss_OID GSS_C_NT_ANONYMOUS;
gss_OID GSS_C_NT_EXPORT_NAME;
gss_OID GSS_C_NT_HOSTBASED_SERVICE;
gss_OID GSS_C_NT_HOSTBASED_SERVICE_X;
gss_OID GSS_C_NT_MACHINE_UID_NAME;
gss_OID GSS_C_NT_STRING_UID_NAME;
gss_OID GSS_C_NT_USER_NAME;
const gss_OID_desc *const GSS_KRB5_NT_PRINCIPAL_NAME;
const gss_OID_desc *const gss_mech_krb5;
const gss_OID_desc *const gss_mech_krb5_old;
const gss_OID_set_desc *const gss_mech_set_krb5;
const gss_OID_set_desc *const gss_mech_set_krb5_both;
const gss_OID_set_desc *const gss_mech_set_krb5_old;
gss_OID gss_nt_exported_name;
const gss_OID_desc *const gss_nt_krb5_name;
const gss_OID_desc *const gss_nt_krb5_principal;
gss_OID gss_nt_machine_uid_name;
gss_OID gss_nt_service_name;
gss_OID gss_nt_service_name_v2;
gss_OID gss_nt_string_uid_name;
gss_OID gss_nt_user_name;
const gss_OID_desc krb5_gss_oid_array[];
