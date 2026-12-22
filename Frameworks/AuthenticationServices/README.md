# AuthenticationServices

The public C and Objective-C interface of AuthenticationServices for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 103 headers, with the declarations the SDK fixes.
- Placeholders for 69 classes and 1 function (`Sources/Placeholders.m`).
- 33 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Constants whose value could not be read here: `ASAuthorizationProviderExtensionEncryptionAlgorithmECDHE_A256GCM`, `ASAuthorizationProviderExtensionEncryptionAlgorithmHPKE_Curve25519_SHA256_ChachaPoly`, `ASAuthorizationProviderExtensionEncryptionAlgorithmHPKE_P256_SHA256_AES_GCM_256`, `ASAuthorizationProviderExtensionEncryptionAlgorithmHPKE_P384_SHA384_AES_GCM_256`, `ASAuthorizationProviderExtensionSigningAlgorithmES256`, `ASAuthorizationProviderExtensionSigningAlgorithmES384`, `ASAuthorizationProviderExtensionSigningAlgorithmEd25519`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AuthenticationServices .build/scaffolds/AuthenticationServices
Scripts/check-scaffold.py AuthenticationServices
```
