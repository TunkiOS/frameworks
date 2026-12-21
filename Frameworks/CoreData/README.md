# CoreData

The Objective-C interface is declared in `include/CoreData` and implemented in Swift
(`@objc @implementation`, in `Sources`). The generic classes (`NSFetchRequest`,
`NSAsynchronousFetchRequest`, `NSAsynchronousFetchResult`, `NSFetchedResultsController`), the
class factory methods, the constants and the merge-policy globals are in `Sources/Constants.m`,
because `@implementation` cannot implement a generic class or a class method that Swift imports
as an initializer. The framework's Swift API (store, attribute and concurrency types, the Swift
names of the notifications and their message types, the `CocoaError.Code` values) is in
`Sources/CoreDataOverlay.swift`. The portable store engine will live in `CoreDataPrivate`
(`Private`), built with SwiftPM over CoreModel and CoreModel-SQLite; it is a placeholder for now.

The headers declare every class, protocol, enumeration, constant and error code of the macOS,
iOS, Simulator and Mac Catalyst SDKs of Xcode 27.3. Two members sit in their own categories so
that Objective-C can implement them: `-[NSManagedObjectContext countForFetchRequest:error:]`
(Swift cannot throw from a method returning an integer) and `+[NSPersistentContainer
defaultDirectoryURL]` (the Swift API declares a class property of the same name).

## Behavior

Descriptions and requests hold their values:

- Entity, property, attribute, relationship, model, index and expression descriptions keep what
  is set on them; an entity links its properties and subentities back to itself, and a model
  indexes its entities by name and configuration. Copies copy the stored values.
- Fetch, batch insert, update and delete, save, history and CloudKit event requests keep their
  parameters and report their request types.
- A persistent store description keeps its URL, type, options and pragmas, with the migration
  flags stored as options. A container made with a model keeps its name, model and store
  descriptions, the default one in `+defaultDirectoryURL`.
- Migration stages and the staged migration manager keep their stages, checksums and handlers.

Nothing executes yet: fetching, saving, loading stores, contexts, coordinators, faulting,
migration, model loading and merging, version hashes, archiving (`NSCoding`), CloudKit mirroring
and sharing, Spotlight indexing and the fetched results controller's fetching stop with
`not implemented`.

Four Swift convenience initializers (`NSManagedObjectContext.init(_:)`,
`NSLightweightMigrationStage.init(_:)`, `NSStagedMigrationManager.init(_:)`,
`NSCustomMigrationStage.init(migratingFrom:to:)`) are exported by the SDK with both their
allocating and initializing entry points; the compiler emits only the first for an initializer
in an extension, so `Constants.m` defines the initializing ones as small arm64 and x86_64
trampolines that call the designated initializer.

`libswiftCoreData` (`Overlays/CoreData`) also exports the `CocoaError.Code` values and the
context's fetching and `perform` functions, for programs built against the Swift 5.0 overlay. The
SDK's framework exports the same symbols, so this framework exports them too; a program binds
them to the library it was linked against.

## Deferred exports

The SDK's library also exports names no public header declares: the CloudKit mirroring classes
and options (`NSCloudKitMirroring*`), the XPC store (`NSXPCStore*`), SQLite statistics requests
(`NSSQLite*Statistics*`), private option and notification keys (for example
`NSPersistentStoreMirroringOptionsKey`, `NSManagedObjectContextTransactionAuthorKey`,
`NSPersistentHistoryTrackingEntitiesToInclude`), helper classes (`NSKnownKeysDictionary`,
`NSCachingFetchRequest`, `NSCodableAttributeDescription`, `NSManagedImmutableObject`) and some
`_NS*` names. They are not part of the documented interface and are not implemented;
`Scripts/abi-inventory` lists them per target in `ABI-UNDOCUMENTED.md`.

## Building and testing

```sh
Scripts/build-framework.sh CoreData
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CoreData
swift test --filter CoreDataPrivateTests
```

The declarations were written from the installed SDK's headers, `.swiftinterface` declarations
and `.tbd` symbol lists, and Apple's public documentation; the default values and constant
strings marked `QUIRK:` were observed by calling the system framework's public API on macOS 27,
and `Tests/main.swift` pins them. No Apple implementation source was used.
