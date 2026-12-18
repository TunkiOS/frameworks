# CloudKit

The Swift overlay of the `CloudKit` module: records and record values as
Swift types, the identifiers' Swift initializers, the operations' per-item
and operation `Result` blocks, `CKDatabase`'s and `CKContainer`'s async and
`Result`-based fetches and changes, configured databases and containers,
subscriptions, shares (with `CKShareTransferRepresentation` and
`NSItemProvider` registration) and `CKSyncEngine`. Its declarations are the
module's public API and binary interface, which programs built against the
SDK link to; the code behind them is this project's own, written from the
SDK's declarations and Apple's public documentation. It covers what the
Swift 5.0 overlay Xcode ships as a file has, and the newer API beside it.

It is compiled as the module `CloudKit` over the SDK's headers, for macOS
and iOS (the iOS simulator included), and works over the Objective-C API the
headers and API notes keep for Swift (the `__` names): CloudKit's own
classes and operations do the work.

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CloudKit <output directory>

which writes `libswiftCloudKit.dylib`, installed as
`/usr/lib/swift/libswiftCloudKit.dylib`.

How things are done here:

- `configuredWith(configuration:group:body:)` runs the body with the same
  database or container; the operations this overlay makes in it (its
  fetches and modifications) get the configuration and group, through a
  task-local value (thread-local for the synchronous form). Calls the body
  makes straight to the Objective-C API don't.
- `CKSyncEngine`'s Objective-C delegate methods are synchronous, so each
  waits on a semaphore for the Swift delegate's async method.
- `CKShareTransferRepresentation` and `ExportedShare` hand the share over
  as its URL (`.url` data), made when it is asked for.
- `CKAsset.ExportedAssetID` is decoded and encoded as its identifier;
  `CKAsset(importing:)` can't reach an exported asset's data (no service
  exports one here) and makes an asset of an empty file.
- `NSItemProvider.registerCKShare` calls the Objective-C methods through
  their implementations, as they have the same Swift names.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftCloudKit.tbd` (the framework's own Swift symbols) and reports about
3,000 missing, none of them of a declaration of the public interface:
Apple-private SPI and the framework's internals, such as `CKSyncEngine`'s
asset fetching (`FetchAssetsOptions`, `PendingAssetSync`,
`Event.FetchedAsset`), its private configuration (`delegatePrivate`, push
topics and activity criteria), `SendChangesContext.syncPhase`,
`CKRecordZone.Reference`, `CKAsset.ID` and `Signature`,
`CKRecord.FetchConfiguration`, server timestamps, feature sets and device
capabilities, session acquisition, the private `CKError` members
(`underlyingError`, `movedDestinationID`, and others), and the setters and
memberwise initializers of change values whose public interface is
read-only. The `@_alwaysEmitIntoClient` functions (`record(for:)`,
`save(_:)`, `allRecordZones()`, and others) have no symbols; the
`@usableFromInline` ones they call are all here.

The module exists on every platform that has CloudKit, so all four targets
(x86_64 and arm64 macOS, arm64 iOS, x86_64 iOS simulator) build.
