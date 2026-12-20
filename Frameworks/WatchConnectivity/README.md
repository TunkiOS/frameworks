# WatchConnectivity

The Objective-C interface is declared in `include/WatchConnectivity` and implemented in Swift.
The portable behavior lives in `WatchConnectivityPrivate`.

Sessions are unavailable, with empty contexts and transfers. Communication fails with WCErrorCodeSessionNotSupported (7002, the SDK declaration; the previous provider used 7001).

Build with `Scripts/build-framework.sh WatchConnectivity` and test the portable module with
`swift test --filter WatchConnectivityPrivateTests`.

The declarations use the installed SDK as a reference and the behavior is ported
from the existing MIT-licensed provider. No Apple implementation source was used.
