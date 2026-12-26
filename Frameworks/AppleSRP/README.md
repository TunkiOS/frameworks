# AppleSRP

The private framework that programs sign in with a password with, without sending it: the client's side of SRP-6a. It has no public header or
documentation, so only the part is here that a program needs to sign in to a device or a service.

## Layout

- `include/AppleSRP/AppleSRP.h`: a header written for this project. The names are those that the library exports, and what the functions take and
  give, and the layout of `cstr`, were observed on macOS 27.0.
- `Private/Sources/AppleSRPPrivate`: SHA-1, arithmetic modulo a number, and the client. It builds on Linux.
- `Sources`: the C functions.
- `Tests/main.m`: a program with a server of its own, which also runs against the system's library.

## Behavior

- The protocol is that of RFC 5054. `Client.swift` says what the key and the proofs are made of.
- A modulus has at least 512 bits, or as many as `SRP_set_modulus_min_bits` says.
- A server's number that is zero, or not below the modulus, is refused.
- The time that the arithmetic takes depends on the length of the numbers, not on the secrets.

## Differences

- Steps in the wrong order give -1. The system's library stops the program for some of them, and gives 0 for others.
- An even modulus is refused.

## Not implemented

The server's side, SRP-6, the protocol of RFC 2945, `BigInteger…`, and all other functions of the library. `SRP_new` gives a null pointer for a
method that isn't `SRP6a_client_method`.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AppleSRP
```
