# GSS

The public C and Objective-C interface of GSS for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 7 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 82 functions (`Sources/Placeholders.m`).
- 100 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `GSS_CALLING_ERROR`, `GSS_ERROR`, `GSS_IOV_BUFFER_FLAGS`, `GSS_IOV_BUFFER_TYPE`, `GSS_ROUTINE_ERROR`, `GSS_SUPPLEMENTARY_INFO`, `HEIMDAL_PRINTF_ATTRIBUTE`.
- Constants whose value could not be read here: `__gss_appl_lkdc_supported_oid_desc`, `__gss_c_attr_local_login_user`, `__gss_c_cred_certificate_oid_desc`, `__gss_c_cred_diag_oid_desc`, `__gss_c_cred_get_default_oid_desc`, `__gss_c_cred_heimbase_oid_desc`, `__gss_c_cred_password_oid_desc`, `__gss_c_cred_renew_oid_desc`, `__gss_c_cred_secidentity_oid_desc`, `__gss_c_cred_set_default_oid_desc`, `__gss_c_cred_validate_oid_desc`, `__gss_c_ctx_pfs_x_oid_desc` and 88 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh GSS .build/scaffolds/GSS
Scripts/check-scaffold.py GSS
```
