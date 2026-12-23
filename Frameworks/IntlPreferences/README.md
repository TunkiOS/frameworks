# IntlPreferences

The private framework behind the language and region settings. It has no public header or documentation.

## Layout

- `include/IntlPreferences`: a header written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0.
- `Private/Sources/IntlPreferencesPrivate`: digits and writing directions. It builds on Linux.
- `Sources`: `IntlUtility`.
- `Tests`: a program that passes on this framework and on Apple's.

## Not implemented

The rest of `IntlUtility`, such as calendars, the names of languages and the languages chosen for each program, and all other classes.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh IntlPreferences
swift test --filter IntlPreferencesPrivateTests
```
