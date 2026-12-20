# DeviceCheck

The Objective-C interface is declared in `include/DeviceCheck` and implemented in Swift.
The portable behavior lives in `DeviceCheckPrivate`.

Device and app attestation are unavailable. Every completion receives DCErrorFeatureUnsupported, matching the provider; there is no token or key generation backend.

Build with `Scripts/build-framework.sh DeviceCheck` and test the portable module with
`swift test --filter DeviceCheckPrivateTests`.

The declarations use the installed SDK as a reference and the behavior is ported
from the existing MIT-licensed provider. No Apple implementation source was used.

## ABI verification

The documented Xcode 27.3 SDK surface has 17 Objective-C/C declarations
and five Mach-O exports: the two class and metaclass pairs and DCErrorDomain.
All are present for macOS arm64 and x86_64, iOS arm64, iOS simulator arm64
and x86_64, and Catalyst arm64 and x86_64.

The SDK also exports three undocumented class/metaclass pairs
(DCAppAttestDeviceService, DCAppAttestServicePriv, and
DCAppAttestWebAuthService). Their implementation is deferred.

Run `Scripts/test-devicecheck.sh` to check the Objective-C runtime
method encodings, documented enum values and behavior using a client
compiled against the SDK. Run `Scripts/check-framework-abi.sh`
with a built framework to regenerate the target-specific coverage report.
The private tests also build and run on arm64 Linux.

The error domain and the documented error values were checked using
the installed SDK and a public API observation on macOS.
