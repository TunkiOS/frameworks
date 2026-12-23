# Security

An implementation of [Security](https://developer.apple.com/documentation/security): keys, certificates and whether to trust them, the
keychain, and signed messages. It exports the public C interface of the system's library for 64-bit macOS, and is built for Mac Catalyst
and iOS too.

## What works

- **Keys** for RSA and the curves P-256, P-384 and P-521: making them, reading and writing them, signatures, encryption and agreeing on
  secrets.
- **Certificates** and their parts.
- **Trust**: finding the way from a certificate to a root, and checking it for the policies of the system. The errors are the system's.
- **The keychain**: `SecItem…`, and the older `SecKeychain…` functions over the same items.
- **Files of identities** (PKCS #12), with the newer and older ways of encryption.
- **Signed messages** (`CMSDecoder…`).
- **Requirements** for code, as text and compiled.
- The settings of Secure Transport, and of the objects by which Network sets up TLS.

The rules are in the module `SecurityPrivate`, which needs no Apple framework and is a library of its own. The sources here give it the C
interface.

## What is different

**Know these before relying on the framework for security:**

- **The keychain isn't encrypted.** Items are in `~/Library/Keychains/Items.json`, which only the user can read. Any program of the user's
  can read all of them: access groups are only names here. An item that needs the user to be there is refused.
- **Signatures of code aren't checked.** `SecCodeCheckValidity` and the functions like it fail with `errSecCSUnimplemented`. They never say that
  code is valid.
- **Revoked certificates aren't noticed**, as nothing is asked over the network. A policy that needs an answer about revocation fails.
- For the system's roots, neither the limit of 398 days nor proofs of public logs (certificate transparency) are asked for.
- **There is no TLS.** `SSLHandshake` fails.

Other differences:

- No right is granted by `AuthorizationCopyRights`, and an external form is only known to the program that made it.
- Programs have no entitlements.
- There is one keychain, which is always unlocked. Events of it aren't reported.
- Encrypted messages can't be read, and messages can't be written (`CMSEncoder…`).
- Keys in the Secure Enclave or on other tokens, and symmetric keys, aren't implemented.
- Requirements about anchors and certificates can't be read.
- `SecCertificateCopyValues` names a value's label but not its localized one, and has fewer parts than the system's.
- `SecTrustSetExceptions` says no to data that isn't about the certificate. The system's function doesn't always.
- The remaining 392 placeholders stop the program: most of the Common Data Security Architecture (`CSSM_…`), transforms, access control
  lists, `SecAsn1…`, settings for trust that are written, and hosts of code.

## The package under it

The arithmetic of the keys is that of [swift-crypto](https://github.com/apple/swift-crypto) 4.5.2 (Apache License 2.0) with the BoringSSL that
comes with it. `Scripts/fetch-swift-crypto.sh` fetches it at a fixed commit and applies `Private/swift-crypto.patch`. Unpatched, the package
gives its work to CryptoKit on Apple's platforms, and CryptoKit is over Security. Nothing of the package is stored here.

## What the headers leave out

- Function-like macros: `AUTH_TYPE_FIX_`, `CSSM_ACL_AUTHORIZATION_IS_PREAUTH`, `CSSM_ACL_AUTHORIZATION_PREAUTH`, `CSSM_ACL_AUTHORIZATION_PREAUTH_SLOT`, `CSSM_ERRBASE`, `CSSM_ERRCODE`, `CSSM_ERR_IS_CONVERTIBLE`, `CSSM_ERR_TAG`, `SECASN1OID_DEF`, `SEC_OBJECT_DECL`, `SEC_SUFFIX_LEGACYMAC`, `sec_release` and 1 more.
- Constants whose value could not be read here: `CSSMOID_ADC_CERT_POLICY`, `CSSMOID_AD_CA_ISSUERS`, `CSSMOID_AD_CA_REPOSITORY`, `CSSMOID_AD_OCSP`, `CSSMOID_AD_TIME_STAMPING`, `CSSMOID_ANSI_DH_EPHEM`, `CSSMOID_ANSI_DH_EPHEM_SHA1`, `CSSMOID_ANSI_DH_HYBRID1`, `CSSMOID_ANSI_DH_HYBRID1_SHA1`, `CSSMOID_ANSI_DH_HYBRID2`, `CSSMOID_ANSI_DH_HYBRID2_SHA1`, `CSSMOID_ANSI_DH_HYBRID_ONEFLOW` and 599 more.
- Declarations the SDK's stub does not export are declared only: `AuthorizationPluginCreate`.
- Exports that no public header declares, but for `SecPolicyCopy`, and any Swift interface.

The constants are in `Sources/Constants.m`, with the values that the system's library holds.

## Tests

`Private/Tests` tests the rules, and `Tests/main.m` the public interface. The latter holds for the system's framework too, with which it only
uses memory. The tests of the keychain only run with this framework, in a home folder that they make and remove:

```sh
FRAMEWORKS_SWIFT_CRYPTO=$(Scripts/fetch-swift-crypto.sh) swift test --filter SecurityPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh Security
clang -fobjc-arc Frameworks/Security/Tests/main.m -framework Security -framework Foundation -o .build/security-tests
Scripts/check-scaffold.py Security
```
