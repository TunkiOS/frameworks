# OSServices

The public C and Objective-C interface of OSServices for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 12 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 133 functions (`Sources/Placeholders.m`).
- 33 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `DisposeKCCallbackUPP`, `DisposeSleepQUPP`, `InvokeKCCallbackUPP`, `InvokeSleepQUPP`, `KeychainManagerAvailable`, `NewKCCallbackUPP`, `NewSleepQUPP`.
- Exports that no public header declares, and any Swift interface.

## The library for 32-bit Linux

`Scripts/build-osservices-32.sh` builds OSServices for 32-bit i386 and ppc
Linux, with the Power Manager (`Sources32/Power.swift`) and nothing else: the
71 functions that the `Power.h` of those processors' time declared. They answer
for a machine with no battery, no modem, and no sleep, dimming or disk
spindown of its own to control: nothing to count or report, settings taken and
changing nothing, records filled with zeros, and `unimpErr` from the calls
that need the hardware, `UpdateSystemActivity` among them, there being no idle
timer here to put off. The sleep queue takes no note of what is installed,
since nothing here puts the machine to sleep. A universal procedure pointer is
its procedure.

The processor's speed is the host's, read once from `/proc/cpuinfo` and, where
there is one, `/sys/devices/system/cpu/cpu0/cpufreq`: 0 where neither says.
That is our own choice; the speed can't be set.

```sh
Scripts/build-hitoolbox-32-swift.sh i386
Scripts/test-osservices-32.sh i386
```

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh OSServices .build/scaffolds/OSServices
Scripts/check-scaffold.py OSServices
```
