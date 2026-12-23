# CoreSpotlight

The public C and Objective-C interface of CoreSpotlight for 64-bit macOS and iOS, with an index that a program can fill and search.

**The index is in memory.** It is empty when a program starts, has only what that program put there, and nothing else searches
it: items don't show up in any system search.

## What is here

- 20 headers, with the declarations the SDK fixes.
- `CSSearchableIndex`: indexing, updates, expiration, deletion by identifier and domain, batches and client states.
- `CSSearchQuery`: query strings with comparisons, wildcards, the modifiers `c`, `d` and `w`, `InRange`, `&&`, `||`, `!`,
  parentheses and `$time`.
- `CSUserQuery`: items of which the words start with those that were typed, ranked by the attributes they are in.
- `CSSearchableItem`, `CSSearchableItemAttributeSet`, `CSCustomAttributeKey`, `CSPerson` and `CSLocalizedString`, which can
  be copied and, but for the last, archived.
- `CoreSpotlightPrivate`, which builds without Objective-C: the index, and the queries.

## What is not

- An index that lasts, or is shared with other programs. Protection classes are kept but do nothing.
- Suggestions, semantic search, and learning from what users choose.
- Running import and index extensions. Their classes do what an extension that overrides nothing does.
- Data of other programs' items: asking for it gives an error.
- Archives of the system's classes: ours have their own keys.
- iOS: it is only known to build.
- Function-like macros: `CS_AVAILABLE`, `CS_CLASS_AVAILABLE`, `CS_DEPRECATED`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CoreSpotlight
swift test --filter CoreSpotlightPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CoreSpotlight .build/scaffolds/CoreSpotlight
Scripts/check-scaffold.py CoreSpotlight
FRAMEWORK_TARGET=arm64-apple-ios18.0 Scripts/build-implemented-framework.sh CoreSpotlight .build/ios
```
