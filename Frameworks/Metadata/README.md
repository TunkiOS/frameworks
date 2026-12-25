# Metadata

The public C interface of Metadata for 64-bit macOS. Items, the schema and the life of a query have behavior;
there is no index, so queries find nothing and there are no labels.

## What is here

- 6 headers, with the declarations the SDK fixes.
- 55 functions in Swift, and one that takes its arguments one after another in Objective-C
  (`Sources/Variadic.m`). The portable part is the `MetadataPrivate` module
  (`Private/Sources/MetadataPrivate`), which uses nothing of the system and builds on Linux:
  - `Schema.swift`: the attributes known by name, the kind of their values, and a name to show for each.
  - `FileFacts.swift`: the attributes of a file, worked out of what the file system says of it.
  - `QueryText.swift`: whether text is a query.
  - `QueryState.swift`: the life of a query, from being made to being done or stopped.
- `Sources/Objects.swift` has the objects behind `MDItemRef` and `MDQueryRef` and asks for the types of content. `Sources/Items.swift`, `Sources/Queries.swift` and `Sources/SchemaFunctions.swift`
  have the C functions.
- A placeholder for 1 function (`Sources/Placeholders.m`).
- 211 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## Behavior

- An item is a file that is there: one object for a path for as long as it is held, and nothing for a path
  with no file. An address that is no file gives an item with no attributes.
- An item lists the fifteen attributes of the file system, and also answers its path, name to show, title,
  type of content with the types that one conforms to, kind, and the dates and size of its content. They are
  read anew each time. A file's type is the one its name's extension has for the functions for
  types of content, which are looked for in what the process has loaded.
- The schema has the 149 attributes that the framework exports a name for and the system's schema knows,
  each with the type of its values and whether it has several. A name to show is the attribute's own name in
  words.
- A query is made from text that reads as a query expression, and from nothing else. Run, it gathers no
  results, then posts `kMDQueryProgressNotification` and `kMDQueryDidFinishNotification` from the main queue
  or the queue it was given, or before the call is over when it is asked to be synchronous. It runs once,
  and not after it was stopped.

## What is not

- An index: a query finds nothing, where the system's finds the files its index covers. The search scope,
  the result and value functions and the sort comparators are kept and never used.
- The attributes an importer would read from a file's content, and the system's other attribute names.
- Labels: there are none, and none can be made.
- Sentences that describe attributes, and the attributes that matter for a type of content, whose lists are
  empty.
- `MDItemGetCacheFileDescriptors`, which stops the program.
- Function-like macros: `MDItemCopyAttributeList`.
- Declarations the SDK's stub does not export are declared only: `MDItemCopyAttributeList`, `MDQueryGetSortOptionFlagsForAttribute`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Metadata .build/scaffolds/Metadata
Scripts/check-scaffold.py Metadata
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh Metadata
swift test --filter MetadataPrivateTests
```
