#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>

#define AUDIO_UNIT_VERSION 1070

#include <AudioToolbox/AudioComponent.h>
#include <AudioToolbox/AUComponent.h>
#include <AudioToolbox/AudioOutputUnit.h>
#include <AudioToolbox/AudioUnitProperties.h>
#include <AudioToolbox/AudioUnitParameters.h>
#include <AudioToolbox/MusicDevice.h>
#ifdef __OBJC__
#include <AudioToolbox/AUAudioUnit.h>
#include <AudioToolbox/AUAudioUnitImplementation.h>
#include <AudioToolbox/AUParameters.h>
#endif
#include <AudioToolbox/AudioCodec.h>
