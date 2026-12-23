# CloudKit

An app's records in iCloud. There is no iCloud here: records, queries and shares work as values, and every request ends with
`CKErrorNotAuthenticated`, as on a device whose user isn't signed in, which apps already handle.

## What is here

- `CloudKitPrivate`: the rules for names, a record's fields and what changed in them, the reading of remote notifications, the scopes
  and pending changes of a sync, and how requests end. It builds and is tested on Linux.
- Records with plain and encrypted fields, their references, assets and archives, zones, queries, shares and subscriptions.
- `CKContainer` says that there is no account. Its databases and the operations answer on another queue, with an error.
- `CKNotification` reads the notifications that CloudKit's servers send.
- `CKSyncEngine` keeps the changes that are yet to be sent, and gives its delegate a state to save after each change.

## What is not

- A server, an account, and anything that comes from them: change tokens, cursors, share URLs, and the events of a sync.
- Views to share with. What is registered with an `NSItemProvider` or a `CKSystemSharingUIObserver` is never asked for.
- `CKContainer.default()` is named after the app's bundle, as entitlements aren't read.
- Function-like macros: `CK_NEWLY_UNAVAILABLE`, `CK_SWIFT_AVAILABILITY`, `CK_SWIFT_DEPRECATED`, `CK_UNAVAILABLE`.
- Exports that no public header declares, and the Swift interface.

## Checking

```sh
swift test --filter CloudKitPrivateTests
Scripts/test-implemented-framework.sh CloudKit
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CloudKit
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CloudKit .build/scaffolds/CloudKit
Scripts/check-scaffold.py CloudKit
```
