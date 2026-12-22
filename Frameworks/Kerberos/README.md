# Kerberos

The public C and Objective-C interface of Kerberos for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 12 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 419 functions (`Sources/Placeholders.m`).
- 22 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `ADDRTYPE_IS_LOCAL`, `CallKLIdleCallback`, `GSSKRB_APPLE_DEPRECATED`, `GSS_CALLING_ERROR`, `GSS_CALLING_ERROR_FIELD`, `GSS_ERROR`, `GSS_ROUTINE_ERROR`, `GSS_ROUTINE_ERROR_FIELD`, `GSS_SUPPLEMENTARY_INFO`, `GSS_SUPPLEMENTARY_INFO_FIELD`, `KERBEROS_APPLE_DEPRECATED`, `THREEPARAMOPEN` and 54 more.
- Constants whose value could not be read here: `GSS_C_NT_ANONYMOUS`, `GSS_C_NT_EXPORT_NAME`, `GSS_C_NT_HOSTBASED_SERVICE`, `GSS_C_NT_HOSTBASED_SERVICE_X`, `GSS_C_NT_MACHINE_UID_NAME`, `GSS_C_NT_STRING_UID_NAME`, `GSS_C_NT_USER_NAME`, `GSS_KRB5_NT_PRINCIPAL_NAME`, `gss_mech_krb5`, `gss_mech_krb5_old`, `gss_mech_set_krb5`, `gss_mech_set_krb5_both` and 10 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Kerberos .build/scaffolds/Kerberos
Scripts/check-scaffold.py Kerberos
```
