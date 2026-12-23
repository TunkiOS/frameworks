// The names that the audio session uses for its routes, as the system has them.
#include <TargetConditionals.h>
#if TARGET_OS_IPHONE
#import <AudioToolbox/AudioSession.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

const CFStringRef kAudioSession_RouteChangeKey_Reason = CFSTR("OutputDeviceDidChange_Reason");
const CFStringRef kAudioSession_AudioRouteChangeKey_PreviousRouteDescription = CFSTR("ActiveAudioRouteDidChange_OldDetailedRoute");
const CFStringRef kAudioSession_AudioRouteChangeKey_CurrentRouteDescription = CFSTR("ActiveAudioRouteDidChange_NewDetailedRoute");
const CFStringRef kAudioSession_AudioRouteKey_Inputs = CFSTR("RouteDetailedDescription_Inputs");
const CFStringRef kAudioSession_AudioRouteKey_Outputs = CFSTR("RouteDetailedDescription_Outputs");
const CFStringRef kAudioSession_AudioRouteKey_Type = CFSTR("RouteDetailedDescription_PortType");
const CFStringRef kAudioSessionInputRoute_LineIn = CFSTR("LineIn");
const CFStringRef kAudioSessionInputRoute_BuiltInMic = CFSTR("MicrophoneBuiltIn");
const CFStringRef kAudioSessionInputRoute_HeadsetMic = CFSTR("MicrophoneWired");
const CFStringRef kAudioSessionInputRoute_BluetoothHFP = CFSTR("MicrophoneBluetooth");
const CFStringRef kAudioSessionInputRoute_USBAudio = CFSTR("USBInput");
const CFStringRef kAudioSessionOutputRoute_LineOut = CFSTR("LineOut");
const CFStringRef kAudioSessionOutputRoute_Headphones = CFSTR("Headphones");
const CFStringRef kAudioSessionOutputRoute_BluetoothHFP = CFSTR("BluetoothHFPOutput");
const CFStringRef kAudioSessionOutputRoute_BluetoothA2DP = CFSTR("BluetoothA2DPOutput");
const CFStringRef kAudioSessionOutputRoute_BuiltInReceiver = CFSTR("Receiver");
const CFStringRef kAudioSessionOutputRoute_BuiltInSpeaker = CFSTR("Speaker");
const CFStringRef kAudioSessionOutputRoute_USBAudio = CFSTR("USBOutput");
const CFStringRef kAudioSessionOutputRoute_HDMI = CFSTR("HDMIOutput");
const CFStringRef kAudioSessionOutputRoute_AirPlay = CFSTR("AirPlay");
const CFStringRef kAudioSession_InputSourceKey_ID = CFSTR("input source ID");
const CFStringRef kAudioSession_InputSourceKey_Description = CFSTR("input source name");
const CFStringRef kAudioSession_OutputDestinationKey_ID = CFSTR("output destination ID");
const CFStringRef kAudioSession_OutputDestinationKey_Description = CFSTR("output destination name");
#endif
