# NewsFeed

NewsFeed is a private, Swift-only framework of Mac Catalyst and iOS. On Mac
Catalyst the system installs it as
`/System/iOSSupport/System/Library/PrivateFrameworks/NewsFeed.framework/Versions/A/NewsFeed`.
The system's framework exports about 47,000 symbols. This one implements only
what the Weather app imports from it: the `UIColor(hex:)` initializer that
takes a `String`, plus the one that takes an `Int`, which uses the same
reading of the bits.

## Behavior

- `UIColor(hex: String)` accepts an optional `#` and then ASCII hexadecimal
  digits. Three or four digits are RGB or RGBA shorthand, and each digit is
  doubled. Six digits are an opaque RRGGBB. Any other count is read as one
  number whose low 32 bits are RRGGBBAA.
- It does not accept a `0x` prefix or surrounding white space, and it refuses
  numbers past 64 bits. For those inputs it returns
  `UIColor(white: 0, alpha: 0)`.
- `UIColor(hex: Int)` uses the low 32 bits of the number as RRGGBBAA.

There is no documentation for this behavior. It was observed in the system's
NewsFeed on macOS 27.0.1 (26A434), under Mac Catalyst. A test program called
both initializers with chosen inputs and read back the color's components.
The observations are the expectations in `Tests/main.swift`, and the source
marks them with `QUIRK:` comments.

The framework imports the SDK's UIKit (`UsesSDKFrameworks`). The
`PrivateFramework` file gives it its install name in PrivateFrameworks.

## How it was checked

The exported symbol names of the system's NewsFeed were listed with
`dyld_info -exports` on macOS 27.0.1 (26A434). This build exports two symbols,
`$sSo7UIColorC8NewsFeedE3hexABSS_tcfC` and `$sSo7UIColorC8NewsFeedE3hexABSi_tcfC`,
and both are on that list.

```sh
Scripts/test-implemented-framework.sh NewsFeed
```

The same test can run against the system's framework. Build NewsFeed with
its system install name, compile `Tests/main.swift` against that build for
Mac Catalyst without an rpath to it, and run the program. dyld then loads the
system's NewsFeed from the shared cache.

## Missing symbols

All of the system framework's other exports are missing. The Weather app
does not import any of them.
