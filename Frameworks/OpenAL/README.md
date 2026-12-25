# OpenAL

OpenAL 1.1 for 64-bit macOS, written in Swift from the published specification.

## What is here

- 5 headers, with the declarations the SDK fixes, and all 98 functions they declare.
- `Private/Sources/OpenALPrivate`: the sources, buffers and listener, the distance models, cones, Doppler shift and
  panning, the mixer, and a reader of WAVE files. It builds on Linux.
- `Sources`: the C functions, contexts and devices, and the output. A context plays through one audio queue of
  AudioToolbox, from the first source that starts. If no queue can be started, a clock takes the sound at the same
  pace, so that sources still end.
- The functions of `MacOSX_OALExtensions.h` for the mixer, static buffers and source notifications, from
  `alGetProcAddress`. The settings of the mixer are kept and given back; of them only the output rate changes anything.

## What is not

- Recording: `alcCaptureOpenDevice` opens nothing, and `ALC_EXT_CAPTURE` isn't among the extensions.
- The ASA extension (reverb, occlusion, obstruction) and the output capturer. Their functions aren't given by
  `alGetProcAddress`, and the extension isn't named.
- Names of single output devices: there is one, the usual output.
- Sound of one channel is panned between two channels. There is no filtering for the ears, and no more speakers.

## Differences from the system's library

- A wrong device or context pointer is refused with an error. The system takes some and crashes on others.
- `alcGetIntegerv` gives the frequency of a context that was made without attributes. The system leaves the result alone.
- `alutLoadWAVMemory` works. On macOS 27.0 the system's crashes.

## Checking

```sh
swift test --filter OpenALPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh OpenAL
Scripts/check-scaffold.py OpenAL
```

`Tests/main.m` also runs against the system's library when it is compiled with `-DSYSTEM` and linked to that.
Everything it plays is silent.
