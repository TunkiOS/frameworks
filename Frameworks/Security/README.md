# Security

The public C and Objective-C interface of Security for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 83 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 689 functions (`Sources/Placeholders.m`).
- 1221 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `AUTH_TYPE_FIX_`, `CSSM_ACL_AUTHORIZATION_IS_PREAUTH`, `CSSM_ACL_AUTHORIZATION_PREAUTH`, `CSSM_ACL_AUTHORIZATION_PREAUTH_SLOT`, `CSSM_ERRBASE`, `CSSM_ERRCODE`, `CSSM_ERR_IS_CONVERTIBLE`, `CSSM_ERR_TAG`, `SECASN1OID_DEF`, `SEC_OBJECT_DECL`, `SEC_SUFFIX_LEGACYMAC`, `sec_release` and 1 more.
- Constants whose value could not be read here: `CSSMOID_ADC_CERT_POLICY`, `CSSMOID_AD_CA_ISSUERS`, `CSSMOID_AD_CA_REPOSITORY`, `CSSMOID_AD_OCSP`, `CSSMOID_AD_TIME_STAMPING`, `CSSMOID_ANSI_DH_EPHEM`, `CSSMOID_ANSI_DH_EPHEM_SHA1`, `CSSMOID_ANSI_DH_HYBRID1`, `CSSMOID_ANSI_DH_HYBRID1_SHA1`, `CSSMOID_ANSI_DH_HYBRID2`, `CSSMOID_ANSI_DH_HYBRID2_SHA1`, `CSSMOID_ANSI_DH_HYBRID_ONEFLOW` and 599 more.
- Declarations the SDK's stub does not export are declared only: `AuthorizationPluginCreate`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Security .build/scaffolds/Security
Scripts/check-scaffold.py Security
```
