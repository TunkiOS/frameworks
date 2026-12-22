// The constants AudioToolbox exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <AudioToolbox/AudioToolbox.h>
#import <AudioToolbox/AUAudioUnit.h>
#import <AudioToolbox/AUAudioUnitImplementation.h>
#import <AudioToolbox/AUCocoaUIView.h>
#import <AudioToolbox/AUComponent.h>
#import <AudioToolbox/AUGraph.h>
#import <AudioToolbox/AUHeadTrackingBinauralRenderer.h>
#import <AudioToolbox/AUMIDIController.h>
#import <AudioToolbox/AUParameters.h>
#import <AudioToolbox/AudioCodec.h>
#import <AudioToolbox/AudioComponent.h>
#import <AudioToolbox/AudioConverter.h>
#import <AudioToolbox/AudioFile.h>
#import <AudioToolbox/AudioFileComponent.h>
#import <AudioToolbox/AudioFileStream.h>
#import <AudioToolbox/AudioFormat.h>
#import <AudioToolbox/AudioHardwareService.h>
#import <AudioToolbox/AudioOutputUnit.h>
#import <AudioToolbox/AudioQueue.h>
#import <AudioToolbox/AudioServices.h>
#import <AudioToolbox/AudioSession.h>
#import <AudioToolbox/AudioUnit.h>
#import <AudioToolbox/AudioUnitCarbonView.h>
#import <AudioToolbox/AudioUnitParameters.h>
#import <AudioToolbox/AudioUnitProperties.h>
#import <AudioToolbox/AudioUnitUtilities.h>
#import <AudioToolbox/AudioWorkInterval.h>
#import <AudioToolbox/CAFFile.h>
#import <AudioToolbox/CAShow.h>
#import <AudioToolbox/CoreAudioClock.h>
#import <AudioToolbox/DefaultAudioOutput.h>
#import <AudioToolbox/ExtendedAudioFile.h>
#import <AudioToolbox/MusicDevice.h>
#import <AudioToolbox/MusicPlayer.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"CoreAudio\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreMIDI\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

const CFStringRef _Nonnull kAudioComponentInstanceInvalidationNotification = CFSTR("com.apple.coreaudio.AudioComponentInstanceInvalidated");
const CFStringRef _Nonnull kAudioComponentRegistrationsChangedNotification = CFSTR("com.apple.coreaudio.AudioComponentRegistrationsChanged");
