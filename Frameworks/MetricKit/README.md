# MetricKit

The Objective-C interface is declared in `include/MetricKit` and implemented in Swift.
The portable behavior lives in `MetricKitPrivate`.

The metrics provider retains registrations, accepts launch measurement requests, and returns empty histories. It never delivers payloads. The original provider returns no log handle; the declaration permits nil to reflect that behavior. Payload and diagnostic classes are placeholders as in the provider.

Build with `Scripts/build-framework.sh MetricKit` and test the portable module with
`swift test --filter MetricKitPrivateTests`.

The declarations use the installed SDK as a reference and the behavior is ported
from the existing MIT-licensed provider. No Apple implementation source was used.
