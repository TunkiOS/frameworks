#pragma once
#include <os/availability.h>
#include <Kerberos/gssapi.h>

#ifdef __cplusplus
extern "C" {
#endif

extern gss_OID gss_nt_user_name;
extern gss_OID gss_nt_machine_uid_name;
extern gss_OID gss_nt_string_uid_name;
extern gss_OID gss_nt_service_name_v2;
extern gss_OID gss_nt_service_name;
extern gss_OID gss_nt_exported_name;

#ifdef __cplusplus
}
#endif
