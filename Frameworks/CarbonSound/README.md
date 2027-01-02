# CarbonSound

Carbon's Sound Manager, which was a subframework of the 32-bit Carbon and is
not in the SDK for 64-bit macOS. It is built only as a Linux library for
32-bit i386 and ppc, `libCarbonSound.so`, for loaders that run 32-bit Mac
programs on Linux. There is no Mach-O build, and there are no headers here.

## What is here

`Sources32/Sound.swift` exports these functions of the 32-bit `Sound.h`, as
thin calls into the sound engine of
[Graphite](https://github.com/PureSwift/Graphite) (`GraphiteSound`), which
mixes channels' sampled sounds:

- Channels: `SndNewChannel`, `SndDisposeChannel`, `SndDoCommand`,
  `SndDoImmediate`, `SndChannelStatus`, `SndManagerStatus`,
  `SndSoundManagerVersion`.
- Sounds: `SndPlay`, `GetSoundHeaderOffset`.
- The alert sound and the volumes: `SysBeep`, `SndGetSysBeepState`,
  `SndSetSysBeepState`, `GetSysBeepVolume`, `SetSysBeepVolume`,
  `GetDefaultOutputVolume`, `SetDefaultOutputVolume`.
- `UnsignedFixedMulDiv`, worked in 64 bits.
- `NewSndCallBackUPP`, `DisposeSndCallBackUPP`, `InvokeSndCallBackUPP`: a
  universal procedure pointer is its procedure.

`Sources32/SoundHeaders.swift` has the two calls that write the header of a
sound a program is about to record, from Graphite's writers: `SetupSndHeader`,
a format 1 `'snd '` resource's in a handle, and `SetupAIFFHeader`, an AIFF or
AIFF-C file's at an open file's position.

`Sources32/SoundPreferences.swift` has the two calls that keep a sound
component's settings between runs, `SetSoundPreference` and
`GetSoundPreference`, over CarbonCore's Folder, File, Resource and Memory
Managers. The settings are resources, by the type and name given, in one
resource file in the Preferences folder. The reference doesn't name the
file, so its name (`Sound Preferences`), type and creator are our own, as
are `resNotFound` for settings that were never kept and `paramErr` for a
missing name or handle.

`Sources32/SoundComponents.swift` has the calls to sound components:
`OpenMixerSoundComponent`, `CloseMixerSoundComponent` and the 13
`SoundComponent…` calls. Graphite's engine mixes and plays by itself, and
there is no Component Manager instance of a sound component, so each
`SoundComponent…` call answers `badComponentInstance`, and the two mixer
calls `invalidComponentID`, which the reference lists for closing the mixer
and is our own choice for opening it. What a call would give back is
cleared first.

`Sources32/SoundInput.swift` and `SoundInput.c` have the Sound Input Manager
of a machine with no sound input: `SPBVersion`, `SPBGetIndexedDevice`,
`SPBOpenDevice`, `SPBCloseDevice`, `SPBSignInDevice`, `SPBSignOutDevice`,
`SPBRecord`, `SPBPauseRecording`, `SPBResumeRecording`, `SPBStopRecording`,
`SPBGetRecordingStatus`, `SPBGetDeviceInfo`, `SPBSetDeviceInfo`,
`SPBMillisecondsToBytes`, `SPBBytesToMilliseconds`, `SndRecord`, and the
interrupt and completion routines' universal procedure pointers. There are no
devices to list and none to open, so no reference number is a device's, and
each call answers with the Sound Input Manager's result code for that:
`siBadSoundInDevice`, or `siBadDeviceName` for a device opened by name and
`siBadRefNum` for one closed. `SndRecord` shows no dialog.

A channel is found by where its `SndChannel` record is in the program's
memory. Of the record only `callBack` is written, and `qLength` in a record
made here; the queue is Graphite's, of 128 commands whatever `qLength` says.

## The sound device

This library opens no audio device. A host (the loader) attaches one to
Graphite's `SoundSystem.shared`, through the `libGraphiteToolbox.so` both
link. Until it does there is no sound hardware: `SndNewChannel` answers
`notEnoughHardwareErr` and a program goes on without sound. That rule, and
these below, are our own:

- `SysBeep` does nothing: there is no alert sound here to play. Its state and
  volume are kept and given back.
- The default output volume is kept while there is no device, for the one
  that comes.
- `SndNewChannel` takes a synth of 0 or `kUseOptionalOutputDevice` as sampled
  sound on the device there is. Square-wave and wave-table channels are
  `unimpErr`.
- `SndDisposeChannel` without `quietNow`, `SndPlay` when it isn't
  asynchronous, and `SndDoCommand` with a full queue and `noWait` false wait
  for the device to play. Called from a channel's callback, which the device's
  thread runs, they don't wait, since nothing plays until the callback
  returns.
- `SndPlay` plays the first sampled sound of the resource, not its other
  commands.
- A `bufferCmd` and a `soundCmd` both play the sound header they point at,
  whose samples are copied when the command is sent. Commands Graphite
  doesn't have (`availableCmd`, `versionCmd`, `getVolumeCmd`, `getRateCmd`
  and the like, which answer in the command) are passed over with `noErr`
  and answer nothing.
- `SndChannelStatus` gives `scChannelBusy` and `scChannelPaused`; the rest of
  the record is 0.
- `SndSoundManagerVersion` is Graphite's, 3.0.9, and `SPBVersion` the same.
- `SPBOpenDevice` with an empty name, which asks for the default input
  device, answers `siNoSoundInHardware`.
- `SetupSndHeader` and `SetupAIFFHeader` know `'NONE'` and the compression
  types Graphite does (`'ima4'`, `'ulaw'`, `'alaw'`, `'MAC3'`, `'MAC6'`;
  `SetupAIFFHeader` also `'sowt'`, `'twos'` and `'raw '`), and answer
  `siInvalidCompression` for others. An AIFF-C file's compression name is
  empty. `SetupSndHeader` answers `paramErr` for a handle too small for the
  header, which it doesn't resize.
- `UnsignedFixedMulDiv` rounds to the nearest, holds at the largest value, and
  gives that largest for a divisor of 0.

## What is not

The rest of `Sound.h`: `GetCompressionInfo`, `GetCompressionName`,
`SndGetInfo`, `SndSetInfo`, `SoundManagerGetInfo`, `SoundManagerSetInfo`, the
sound converter, `GetSoundOutputInfo`, `SetSoundOutputInfo`, the sound
input components' calls (`SndInput…`), and `ParseSndHeader` and `ParseAIFFHeader`, with their
universal procedure pointers.

## Building and checking

`Scripts/build-hitoolbox-32-swift.sh` builds it after CarbonCore, whose
handles `'snd '` resources are in:

```sh
Scripts/build-hitoolbox-32-swift.sh i386
Scripts/test-carbonsound-32.sh i386
```

`Tests/Load32.c` opens the library by its path and calls it with no device
attached. Channels that play are tested in Graphite, where a test can pull
the mixer's frames.
