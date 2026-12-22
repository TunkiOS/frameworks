// The constants MediaAccessibility exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <MediaAccessibility/MAAudibleMedia.h>
#import <MediaAccessibility/MACaptionAppearance.h>
#import <MediaAccessibility/MAFlashingLightsProcessing.h>
#import <MediaAccessibility/MAImageCaptioning.h>
#import <MediaAccessibility/MAMusicHaptics.h>
#import <MediaAccessibility/MAVideoAccommodations.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreText\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOSurface\"");

const CFStringRef MAMediaCharacteristicDescribesMusicAndSoundForAccessibility = CFSTR("public.accessibility.describes-music-and-sound");
const CFStringRef MAMediaCharacteristicDescribesVideoForAccessibility = CFSTR("public.accessibility.describes-video");
const CFStringRef MAMediaCharacteristicTranscribesSpokenDialogForAccessibility = CFSTR("public.accessibility.transcribes-spoken-dialog");
const NSNotificationName MAMusicHapticsManagerActiveStatusDidChangeNotification = @"com.apple.accessibility.haptic.music.status.changed";
const CFStringRef _Nonnull kMAAudibleMediaSettingsChangedNotification = CFSTR("com.apple.mediaaccessibility.audibleMediaSettingsChanged");
const CFStringRef _Nonnull kMACaptionAppearanceSettingsChangedNotification = CFSTR("com.apple.mediaaccessibility.captionAppearanceSettingsChanged");
const CFStringRef kMADimFlashingLightsChangedNotification = CFSTR("com.apple.accessibility.dim.flashing.lights.mitigation");
