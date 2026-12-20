# CoreTelephony

The Objective-C interface is declared in `include/CoreTelephony` and implemented in Swift.
The portable behavior lives in `CoreTelephonyPrivate`.

The framework describes a device without a SIM or cellular radio. Network and call information are absent, and notification handlers are never called.

Build with `Scripts/build-framework.sh CoreTelephony` and test the portable module with
`swift test --filter CoreTelephonyPrivateTests`.

The declarations use the installed SDK as a reference and the behavior is ported
from the existing MIT-licensed provider. No Apple implementation source was used.
