# Intents

The public C and Objective-C interface of Intents for 64-bit macOS and Mac Catalyst. Programs can make intents, responses and shortcuts and read
them back. There is no Siri and no Shortcuts app here, so nothing ever asks a program to handle one.

## What is here

- 405 headers, with the declarations the SDK fixes, and 117 classes.
- The values of intents: people, calls, messages, files, images, phrases, places, trips and reservations. They are copied,
  compared, described and archived by their instance variables (`Sources/Values.m`).
- `INIntent` and `INIntentResponse`, with the dynamic properties that Xcode gives an app's subclasses.
- `INInteraction`, with the status that a response's code means.
- `IntentsPrivate`, which builds without Objective-C: how dynamic properties are read, what codes mean, what people are called,
  and the formats of texts that are localized later.
- What only programs for iOS and Mac Catalyst can name (`Sources/MobileIntents.m`): media items, searches and destinations, the
  intents to play and find media, to start audio and video calls and to search the call history, tasks with the triggers of
  their reminders, and shortcuts that are relevant at a time or place. The macOS library has these 24 classes too.

## How it behaves

- An app's intents keep every dynamic property. The system's keep the ones that the app's intent definition file describes.
- A donated interaction, a suggested shortcut and a deletion succeed, and nothing is kept.
- Relevant shortcuts and upcoming media are taken and not kept.
- There are no voice shortcuts. Focus is restricted, so that no program can ask for it.

## What is not

- Intent definition files: `intentDescription` and `keyImage` are nil, and `INShortcut` takes any intent.
- User activities in archives, which can't be archived securely.
- `INRecurrenceRule`, which macOS doesn't have. A rule of EventKit is only given back.
- Texts for later are localized when they are made.
- Archives of the system's classes: ours have their own keys.
- Constants whose value could not be read here: `IntentsVersionString`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh Intents
Scripts/test-implemented-framework.sh Intents
swift test --filter IntentsPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Intents .build/scaffolds/Intents
Scripts/check-scaffold.py Intents
```
