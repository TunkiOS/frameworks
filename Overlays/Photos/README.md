# Photos

The Swift overlay of the `Photos` framework: project change requests taking
Swift collections, `PHChange`'s change details, cloud and local identifier
mappings as `Result`s, `PHPersistentChangeFetchResult` as a `Sequence`,
`PHAssetResource.dataSize`, and the iOS 26 and 27 additions
(`PHReferenceImageInfo`, the background resource upload extensions and
their result). Its declarations are the module's public API and binary
interface, which programs built against the SDK link to; the code behind
them is this project's own, written from the API the SDK declares and from
public documentation. It covers what the Swift 5.0 overlay Xcode ships as
a file has and the newer API beside it.

It is compiled as the module `Photos` over the SDK's headers (and imports
CloudKit and ExtensionFoundation, whose types its API uses):

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh Photos <output directory>

It builds for macOS (x86_64 and arm64), iOS and the iOS simulator;
`PHProjectChangeRequest`'s extension is macOS's alone, as projects are.
It writes `libswiftPhotos.dylib`, installed as
`/usr/lib/swift/libswiftPhotos.dylib`.

`Scripts/check-overlay.sh` against the Swift 5.0 overlay reports nothing
missing; against the SDK's `libswiftPhotos.tbd` (the framework's own Swift
symbols) it reports 35, all Apple-private SPI with no public declaration
and Objective-C behind them that the headers don't declare:

- `PHAssetResourceFetchResult` as a `Collection` and its `Iterator` (no
  such class in the headers);
- `PHAssetChangeRequest.undoDeleteAssets(_:)`,
  `PHAssetCollectionChangeRequest.undoDeleteAssetCollections(_:)` and
  `PHCollectionListChangeRequest.undoDeleteCollectionLists(_:)`;
- `PHPhotoLibrary.reserveCloudIdentifiers(objectType:count:)`,
  `allReservedCloudIdentifiers(objectType:)`, both
  `cancelReservedCloudIdentifiers` and
  `cloudIdentifierMappings(forLocalIdentifiers:excludeUnsyncedItems:)`.

The private `PHAssetProvenanceInfo` and
`PHReferenceImageInfo.isProvenanceProcessed`, pure Swift, are provided as
`@_spi(Private)`.

What is not implemented: Apple Reference Image and provenance data have no
published format, so `imageContainsReferenceImageData` (and the provenance
info) answer false, which tells an app to hide its controls;
`PHAssetResourceManager.exportedAssetID(for:)` needs a library that uses
iCloud Photos and fails with `PHPhotosError.requestNotSupportedForAsset`, as Photos does
for a library that doesn't use iCloud Photos; the upload extensions'
configuration accepts no connection, as no host offers Photos'
private XPC protocol to them.
