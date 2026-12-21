# CoreData

The Objective-C interface is declared in `include/CoreData` and implemented in Swift
(`@objc @implementation`, in `Sources`). The generic classes (`NSFetchRequest`,
`NSAsynchronousFetchRequest`, `NSAsynchronousFetchResult`, `NSFetchedResultsController`), the
class factory methods, the constants and the merge-policy globals are in `Sources/Constants.m`,
because `@implementation` cannot implement a generic class or a class method that Swift imports
as an initializer. The framework's Swift API (store, attribute and concurrency types, the Swift
names of the notifications and their message types, the `CocoaError.Code` values) is in
`Sources/CoreDataOverlay.swift`. The portable store engine is `CoreDataPrivate` (`Private`),
built with SwiftPM over CoreModel and CoreModel-SQLite; the classes here are built on it, and
otherwise use only the public API of Foundation, Combine and the Objective-C runtime.

`Sources/ModelConversion.swift` and `Sources/ValueConversion.swift` translate descriptions,
values and errors between the two layers; `Sources/FetchExecution.swift` turns requests into the
engine's, and `Sources/DynamicAccessors.swift` adds the accessors of dynamic properties.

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

The Core Data stack works end to end:

- Models load from compiled `.mom` files and `.momd` directories (`initWithContentsOfURL:`,
  `mergedModelFromBundles:`, `NSPersistentContainer(name:)`), merge, give fetch request
  templates with substitutions, and report version hashes and checksums (SHA-256 digests of
  what decides how an entity is stored; they do not equal the system framework's).
- Coordinators add, remove and destroy SQLite and in-memory stores (binary and XML stores are
  kept in memory), read and write store metadata, turn URIs into object IDs, and post the
  store-change notifications. An SQLite store at `/dev/null` is kept in memory.
- Containers load their stores, make the main-queue view context and background contexts.
- Contexts run blocks on their own queue, the main queue or the calling thread; insert, delete,
  fetch, count, save (to the stores or to a parent), roll back, reset, refresh and merge saves
  from other contexts (automatically into children and the coordinator's other contexts when
  asked); they post the objects-did-change, will-save, did-save and did-save-IDs notifications.
- Managed objects read and write modeled properties by key and through the dynamic accessors of
  subclasses (`@dynamic`, `@NSManaged`, including to-many mutators), keep relationship inverses,
  report their change state, changed and committed values, and receive their life-cycle calls.
- Fetch requests filter, sort, limit and offset; predicates and sort descriptors the SQLite store
  can evaluate run there, the rest (key paths, `MATCHES`, `[d]`, custom selectors and
  comparators) run over the objects through Foundation. Results are objects, IDs, dictionaries or
  counts. Batch update, delete and insert requests run; the fetched results controller groups
  objects into sections and reports changes to its delegate.

- Models, every description, fetch requests and contexts archive with `NSCoding` under the keys
  the model compiler writes, and decode archives of the system framework (and it decodes ours);
  subclasses add their own keys. Store metadata keeps values of every property list type and the
  model the store was made for.
- Mapping models load from `.cdm` files, are found in bundles and inferred; migration managers
  run entity mappings through migration policies, and coordinators migrate stores made for
  another model when they are added, and move stores with `migratePersistentStore`.
- SQLite stores added with history tracking record a transaction for each save, with its author,
  context name and changes (and the values attributes keep on deletion); history requests fetch
  and delete them, and coordinators give history tokens.
- Subclasses of `NSAtomicStore` and `NSIncrementalStore` registered for a store type are added,
  read and told about saves through the methods they override.

Not implemented, or acting as if there is nothing to do: no store syncs with CloudKit (CloudKit
containers act as local ones, with no events, records or shares), Core Spotlight delegates turn
indexing on and off but hand no items to Core Spotlight, the external-record and ubiquitous
content methods fail as the system framework's now do, and the XPC store is absent. Objects of an
atomic or incremental store keep the engine's IDs for objects they insert, so a new object's URI
names the engine's row rather than the reference object the store chose. Undo registers nothing
with the context's undo manager. Validation runs when an object is saved, not in the
`validateFor…` methods.

A Swift subclass of `NSManagedObject` compiled against this framework's own Swift module does
not inherit `init(context:)`, which the module declares in an extension; programs built against
the SDK send `initWithContext:` as a message and are unaffected. The tests send it the same way.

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

The test program also loads the system's Core Data (through its other dependencies), so the
process holds two classes of each name; it makes its fetch requests and fetched results
controllers from this framework's classes explicitly, and compares collections as `NSSet` and
`NSArray`, because Swift resolves generic Objective-C classes, and checks casts to collections of
them, by class object. The end-to-end tests compile `Tests/Library.xcdatamodel` with `momc`.


```sh
Scripts/build-framework.sh CoreData
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CoreData
swift test --filter CoreDataPrivateTests
```

The declarations were written from the installed SDK's headers, `.swiftinterface` declarations
and `.tbd` symbol lists, and Apple's public documentation; the default values and constant
strings marked `QUIRK:` were observed by calling the system framework's public API on macOS 27,
and `Tests/main.swift` pins them. No Apple implementation source was used.
