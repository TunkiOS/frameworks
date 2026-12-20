# LocalAuthentication

The Objective-C interface is declared in `include/LocalAuthentication` and implemented in Swift.
The portable behavior lives in `LocalAuthenticationPrivate`.

The provider implements a device with no passcode or biometrics. Policy evaluation fails with LAErrorPasscodeNotSet. Newer authentication facilities and real credential authentication are outside the migrated surface.

Build with `Scripts/build-framework.sh LocalAuthentication` and test the portable module with
`swift test --filter LocalAuthenticationPrivateTests`.

The declarations use the installed SDK as a reference and the behavior is ported
from the existing MIT-licensed provider. No Apple implementation source was used.
