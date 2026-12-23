# AudioToolbox

An implementation of the C functions of [Audio Toolbox](https://developer.apple.com/documentation/audiotoolbox): formats, converters, files, units,
graphs, queues, music, clocks and system sounds. It exports the public C and Objective-C interface of the system's library for 64-bit macOS, and is
built for Mac Catalyst and iOS too.

## What works

- **Formats and converters**: plain samples of every kind, µ-law, A-law, IMA4, AAC and Apple Lossless, with changes of rate and channels. MPEG audio,
  FLAC, Opus and AC-3 can be decoded.
- **Files**: AIFF, AIFC, WAVE, Next, CAF, MPEG-4, ADTS and MPEG audio, by path, behind a program's functions, piece by piece from a stream, or in any
  format with `ExtAudioFile`. All but MPEG audio can be written, too.
- **Components**: those that are always there, and those that a program registers.
- **Units**: outputs, the generic output, a converter, a changer of speed, the mixers and an instrument, with parameters, listeners and presets.
- **Graphs** of units.
- **Queues** that play, record or give their sound to the program, with changes of speed and with functions in the way of the sound.
- **Music**: sequences, their tracks and events, MIDI files, and players.
- **Clocks**, with tempos, meters and time code.
- **System sounds**, the names and instruments of sound banks (DLS and SF2), and on iOS the functions of the audio session.

On macOS and Mac Catalyst sound goes through our Core Audio, on iOS through the platform layer's audio extension (`TKPAudio.h`). What needs neither
is in the module `AudioToolboxPrivate`.

## What is different

- The classes are placeholders, `AUAudioUnit` and its relatives among them, and so are the functions with an `FSRef`, those for icons and extensions
  of components, and `AudioWorkIntervalCreate`.
- Formats beyond samples, µ-law, A-law and IMA4 need the media engine, which is there on macOS only. Decoding MPEG audio, FLAC, Opus and AC-3 is not
  tested.
- Of the kinds of file, those of AC-3, FLAC, Sound Designer II, Wave64 and a few more are unknown. RF64 can be read and not written.
- There are no effects, so the usual graph of a sequence has no compressor. `kAudioUnitSubType_VoiceProcessingIO` leaves the voice alone.
- The instrument plays each note as a plain tone, whatever the bank or the program.
- The presets of units are written in a layout of our own, which the system's units don't read.
- Recording without a device for it fails with `kAudioQueueErr_InvalidDevice`.
- There is one way to change speed and keep the pitch. The qualities and methods that a program chooses are kept without effect.
- Clocks don't follow MIDI, and send none.
- The audio session keeps what it is told, but changes no device. Nothing interrupts it.
- `AudioComponentCopyConfigurationInfo` tells of the buses only.
- `CAShow` prints its own lines.

## What the headers leave out

- Inline functions, which compile into the program: `GetAudioUnitParameterDisplayType`, `MusicSequenceGetSMPTEResolution`, `MusicSequenceSetSMPTEResolution`, `NextAudioFileRegion`, `NumAudioFileMarkersToNumBytes`, `NumBytesToNumAudioFileMarkers`, `SetAudioUnitParameterDisplayType`.
- Function-like macros: `AUGRAPH_DEPRECATED`, `AudioUnitDisplayTypeIsCubeRoot`, `AudioUnitDisplayTypeIsCubed`, `AudioUnitDisplayTypeIsExponential`, `AudioUnitDisplayTypeIsLogarithmic`, `AudioUnitDisplayTypeIsSquareRoot`, `AudioUnitDisplayTypeIsSquared`, `NextCAFRegion`.
- Exports that no public header declares, and any Swift interface.

Constants and types that nothing here acts on have no comment in the headers.

## Tests

`Private/Tests` tests the logic, and `Tests/main.m` the public interface. The latter holds for the system's library too, but for the checks that play or
record: they run over the platform library in `Tests/MockPlatform.c`, so that nothing is ever heard.

```sh
swift test --filter AudioToolboxPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AudioToolbox
clang -fobjc-arc Frameworks/AudioToolbox/Tests/main.m -framework AudioToolbox -framework Foundation -o .build/audio-toolbox-tests
Scripts/check-scaffold.py AudioToolbox
```
