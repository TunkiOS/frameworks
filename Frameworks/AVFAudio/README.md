# AVFAudio

[AVFAudio](https://developer.apple.com/documentation/avfaudio): formats, buffers and files of sound, converters, the engine with its
nodes, mixers and effects, music from MIDI files, players, recorders, and the interface of speech.

## Layout

- `include/AVFAudio`: the declarations the SDK fixes, and the names that Swift has for some of them (`AVFAudio.apinotes`).
- `Private/Sources/AVFAudioPrivate`: everything that needs no Objective-C: files, resampling, effects, mixing, the graph of an
  engine, instruments, sequences and the player for files. It builds on Linux. Coded sound goes through
  [Media](https://github.com/PureSwift/Media), which uses FFmpeg's libraries.
- `Sources`: the classes, which are thin, and Swift files between them and the private module.
- Devices are those of the platform layer's audio extension. Without a platform library there are none: an engine then renders
  on demand only, and players and recorders don't start.
- `AVAudioSession` and its relatives exist only on iOS and Mac Catalyst. A program has its devices for itself here: the session keeps
  its settings, activating it always works, nothing interrupts it, and its route is the platform's loudspeaker and, for the categories
  that record, its microphone.

## Behavior

The public tests say the same of this framework and of Apple's on macOS 27: formats and their descriptions, buffers, times, files
in WAVE, AIFF, CAF and MPEG-4, converters, engines that render on demand, how nodes are connected, mixing, taps, the defaults of
effects, environments, sequencers, errors and exceptions.

These are different:

- Reverb, distortion and time stretching are of our own making and don't sound equal to Apple's.
- Instruments have a plain tone until they are given a recorded sound.
- No text is spoken. A synthesizer takes about the time that speech would, tells its delegate of each word, and writes silence.
- `AVSpeechUtterance` keeps the text of all SSML tags. Apple's leaves some out.

## Not implemented

- Sound banks, presets, `AUAudioUnit` and `AudioUnit` access, and audio units of other makers.
- Coded files and packets (AAC, Apple Lossless, MP3) on iOS and Mac Catalyst, where FFmpeg's libraries aren't linked.
- An audio session's notifications, other than the one for muting. Its preferences for sample rate, buffers and channels are only kept.
- Voice processing, and the choice of a device or of its channels.
- What is kept without an effect: dither, the quality of sample rate conversion, how content is described to an encoder, head
  tracking and spatial experiences.
- Voices made by people themselves, and voices of other programs.
- A tap with a format of another rate than the bus.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AVFAudio
Scripts/test-implemented-framework.sh AVFAudio
swift test --filter AVFAudioPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AVFAudio .build/scaffolds/AVFAudio
Scripts/check-scaffold.py AVFAudio
```

The public tests use a platform library of their own, `Tests/MockPlatform.c`. It needs the platform layer's headers, in
`../tunki-platform/include` or where `TKP_INCLUDE` says.
