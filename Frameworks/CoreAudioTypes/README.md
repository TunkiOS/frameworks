# CoreAudioTypes

The public C and Objective-C interface of CoreAudioTypes for 64-bit macOS. It is headers only: the SDK has no library for it.

## What is here

- 3 headers, with the declarations the SDK fixes.

## What is not

- Inline functions, which compile into the program: `AudioChannelLayoutTag_GetNumberOfChannels`.
- Function-like macros: `TestAudioFormatNativeEndian`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
Scripts/check-scaffold.py CoreAudioTypes
```
