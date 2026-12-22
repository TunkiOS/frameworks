// Placeholder bodies for what AudioUnit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AudioUnit/AudioUnit.h>
#import <AudioUnit/AUAudioUnit.h>
#import <AudioUnit/AUAudioUnitImplementation.h>
#import <AudioUnit/AUCocoaUIView.h>
#import <AudioUnit/AUComponent.h>
#import <AudioUnit/AUParameters.h>
#import <AudioUnit/AudioCodec.h>
#import <AudioUnit/AudioComponent.h>
#import <AudioUnit/AudioOutputUnit.h>
#import <AudioUnit/AudioUnitCarbonView.h>
#import <AudioUnit/AudioUnitParameters.h>
#import <AudioUnit/AudioUnitProperties.h>
#import <AudioUnit/MusicDevice.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AudioToolbox\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AudioUnit: %s is not implemented\n", name);
    abort();
}
