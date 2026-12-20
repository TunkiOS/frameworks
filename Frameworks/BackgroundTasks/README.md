# BackgroundTasks

Public Objective-C declarations and native Swift implementations cover the
scheduler, request and execution classes, including health research, continued
processing, scheduling errors and the newer submission completion callback.
`BackgroundTasksPrivate` is a direct portable SwiftPM product. It contains
request state, independent request copying and inactive scheduling behavior.

The scheduler accepts registration and requests, but no execution service is
available. No task is launched and no work is pending. Newer submission API
callbacks receive an acceptance outcome. Task objects retain their completion
state and expiration callback until completion.

The `BGHealthResearchTaskRequest` assign-qualified NSString property requires a
small Objective-C implementation because the Swift implementation compiler does
not accept the imported assign-qualified NSString type. Its accessor bodies
forward to Swift's shared request state; the rest of the API uses native Swift
`@objc @implementation`. Its initial nil protection setting and independent
request copying were observed through the public Catalyst API on macOS 27.0.1.

## Verification

- `Scripts/check-backgroundtasks-abi.sh` builds and verifies SDK declarations,
  exported symbols and install names on all seven target triples.
- `Scripts/test-backgroundtasks.sh` exercises the native Swift and SDK-compiled
  Objective-C interfaces on Mac Catalyst.
- `swift test --filter BackgroundTasksPrivateTests` tests the portable behavior.

The iOS and simulator targets have 50 documented declarations and 23 required
exports. Catalyst has 33 applicable declarations and 19 exports. The SDK marks
all background scheduling APIs unavailable on macOS; its one applicable
header declaration is the export macro, with no documented framework exports.
The audit has zero missing or differing documented declarations and exports on
all seven targets, with no skipped headers or additional SDK Swift overlay
symbols.

The undocumented `_BGTaskSchedulerRunningTasksDidChangeNotification` export
is deferred. iOS and its simulator also have three undocumented class and
metaclass pairs, `BGContinuedProcessingTaskContext`, `_BGContinuedProcessingTask`
and `_BGContinuedProcessingTaskRequest`, which are deferred.
