# CryptoKit

The `CryptoKit` framework, in part: the hash functions
`SHA256`, `SHA384`, `SHA512`, `Insecure.SHA1` and `Insecure.MD5` with their
digests, `SymmetricKey` and `SymmetricKeySize`, `CryptoKitError`, AES-GCM
(`AES.GCM`) and ChaCha20-Poly1305 (`ChaChaPoly`) with their sealed boxes
and nonces, P-256 key agreement with `SharedSecret` and its HKDF and
X9.63 key derivation, and signature checking (`isValidSignature`) for
P-256, P-384 and P-521 with ECDSA signatures in raw and DER form. Its
declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own.

How it works:

- Hashing, and the block cipher under AES-GCM, are CommonCrypto's. A hash
  function keeps its CommonCrypto context in the value itself, so copying
  it copies its state.
- AES-GCM (NIST SP 800-38D) and ChaCha20-Poly1305 (RFC 8439) are written
  here over those primitives.
- Key creation, the ECDH exchange and signature verification are
  Security's (`SecKeyCreateRandomKey`, `SecKeyCopyKeyExchangeResult`,
  `SecKeyVerifySignature`).
- The Secure Enclave reports itself as unavailable.

It is built with:

    FRAMEWORK_TARGET=x86_64-apple-macos15.0 Scripts/build-implemented-framework.sh CryptoKit <output directory>

which writes `CryptoKit.framework`, with the Swift module inside. Its
binary has the install name the SDK's stub has:
`/System/Library/Frameworks/CryptoKit.framework/Versions/A/CryptoKit` on
macOS and Mac Catalyst, `/System/Library/Frameworks/CryptoKit.framework/CryptoKit`
on iOS and its simulator. It builds for `x86_64-apple-macos15.0`,
`arm64-apple-macos15.0`, `arm64-apple-ios18.0` and
`x86_64-apple-ios18.0-simulator`.

`Scripts/check-overlay.sh` compares the symbols of
`<output directory>/CryptoKit.framework/CryptoKit` with the SDK's
`CryptoKit.tbd`. Most of the module is still missing (about 1,470 Swift
symbols). By area:

- the other curves' key agreement and signing keys: P-256 signing keys,
  P-384 and P-521 private keys and key agreement, Curve25519 (Ed25519 and
  X25519), and the Secure Enclave key types;
- `HMAC`, `HKDF`, `AES.KeyWrap` and the SHA-3 hash functions;
- HPKE and the key encapsulation mechanisms (ML-KEM, X-Wing), and the
  ML-DSA signatures;
- the remaining members of the types that are here (for example the
  `AES.GCM` and `ChaChaPoly` conveniences and `SHA256` and `SHA512`
  protocol witnesses of newer protocols).
