#pragma once
#include <os/availability.h>

#define AUDIO_UNIT_VERSION 1070

#include <AudioUnit/AUComponent.h>
#include <AudioUnit/AudioCodec.h>
#include <AudioUnit/AudioComponent.h>
#include <AudioUnit/AudioOutputUnit.h>
#include <AudioUnit/AudioUnitParameters.h>
#include <AudioUnit/AudioUnitProperties.h>
#include <AudioUnit/MusicDevice.h>
#ifdef __OBJC__
#include <AudioUnit/AUAudioUnit.h>
#include <AudioUnit/AUAudioUnitImplementation.h>
#include <AudioUnit/AUParameters.h>
#endif
