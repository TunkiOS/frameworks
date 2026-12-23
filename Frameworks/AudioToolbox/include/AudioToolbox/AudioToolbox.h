#pragma once
#include <os/availability.h>

#define AUDIO_TOOLBOX_VERSION 1060

#include <Availability.h>
#include <TargetConditionals.h>
#include <AudioToolbox/AudioCodec.h>
#include <AudioToolbox/AUAudioUnit.h>
#include <AudioToolbox/AUAudioUnitImplementation.h>
#include <AudioToolbox/AUComponent.h>
#include <AudioToolbox/AUGraph.h>
#include <AudioToolbox/AUHeadTrackingBinauralRenderer.h>
#include <AudioToolbox/AUParameters.h>
#include <AudioToolbox/AudioComponent.h>
#include <AudioToolbox/AudioConverter.h>
#include <AudioToolbox/AudioFile.h>
#include <AudioToolbox/AudioFileStream.h>
#include <AudioToolbox/AudioFormat.h>
#include <AudioToolbox/AudioOutputUnit.h>
#include <AudioToolbox/AudioQueue.h>
#include <AudioToolbox/AudioServices.h>
#include <AudioToolbox/AudioUnitParameters.h>
#include <AudioToolbox/AudioUnitProperties.h>
#include <AudioToolbox/AudioUnitUtilities.h>
#include <AudioToolbox/AudioWorkInterval.h>
#include <AudioToolbox/CAFFile.h>
#include <AudioToolbox/CAShow.h>
#include <AudioToolbox/ExtendedAudioFile.h>
#include <AudioToolbox/MusicDevice.h>
#include <AudioToolbox/MusicPlayer.h>
#include <AudioToolbox/AudioFileComponent.h>
#include <AudioToolbox/AUMIDIController.h>
#include <AudioToolbox/CoreAudioClock.h>
#include <AudioToolbox/AudioSession.h>
#include <stdio.h>

#ifdef __cplusplus
extern "C" {
#endif

struct FSRef;
__attribute__((visibility("default"))) extern OSStatus GetNameFromSoundBank(const struct FSRef * _Nonnull inSoundBankRef, CFStringRef _Nullable * _Nonnull outName) API_DEPRECATED("No longer supported.", macos(10.2, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
/// What a sound bank is called. The caller releases it.
__attribute__((visibility("default"))) extern OSStatus CopyNameFromSoundBank(CFURLRef _Nonnull inURL, CFStringRef _Nullable * _Nonnull outName) API_AVAILABLE(macos(10.5), ios(7.0), watchos(2.0), tvos(9.0));
/// The instruments of a sound bank, each with its name and numbers. The caller releases it.
__attribute__((visibility("default"))) extern OSStatus CopyInstrumentInfoFromSoundBank(CFURLRef _Nonnull inURL, CFArrayRef _Nullable * _Nonnull outInstrumentInfo) API_AVAILABLE(macos(10.8), ios(7.0), watchos(2.0), tvos(9.0));

#define kInstrumentInfoKey_Name "name"
#define kInstrumentInfoKey_MSB "MSB"
#define kInstrumentInfoKey_LSB "LSB"
#define kInstrumentInfoKey_Program "program"

#ifdef __cplusplus
}
#endif
