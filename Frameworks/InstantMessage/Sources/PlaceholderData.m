// The constants InstantMessage exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <InstantMessage/IMAVControl.h>
#import <InstantMessage/IMAVManager.h>
#import <InstantMessage/IMService.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const IMAVManagerStateChangedNotification = @"IMAVManagerStateChanged";
NSString *const IMAVManagerURLToShareChangedNotification = @"IMAVManagerURLToShareChanged";
NSString *const IMCapabilityAudioConference = @"__kIMCapabilityAudioConference";
NSString *const IMCapabilityDirectIM = @"__kIMCapabilityDirectIM";
NSString *const IMCapabilityFileSharing = @"__kIMCapabilityFileSharing";
NSString *const IMCapabilityFileTransfer = @"__kIMCapabilityFileTransfer";
NSString *const IMCapabilityText = @"__kIMCapabilityText";
NSString *const IMCapabilityVideoConference = @"__kIMCapabilityVideoConference";
NSString *const IMMyStatusChangedNotification = @"__kIMMyStatusChangedNotification";
NSString *IMPersonAVBusyKey = @"__kIMPersonAVBusyKey";
NSString *IMPersonCapabilitiesKey = @"__kIMPersonCapabilitiesKey";
NSString *IMPersonEmailKey = @"__kIMPersonEmailKey";
NSString *IMPersonFirstNameKey = @"__kIMPersonFirstNameKey";
NSString *IMPersonIdleSinceKey = @"__kIMPersonIdleSinceKey";
NSString *const IMPersonInfoChangedNotification = @"__kIMPersonInfoChangedNotification";
NSString *IMPersonLastNameKey = @"__kIMPersonLastNameKey";
NSString *IMPersonPictureDataKey = @"__kIMPersonPictureDataKey";
NSString *IMPersonScreenNameKey = @"__kIMPersonScreenNameKey";
NSString *IMPersonServiceNameKey = @"__kIMPersonServiceNameKey";
NSString *const IMPersonStatusChangedNotification = @"__kIMPersonStatusChangedNotification";
NSString *IMPersonStatusKey = @"__kIMPersonStatusKey";
NSString *IMPersonStatusMessageKey = @"__kIMPersonStatusMessageKey";
NSString *const IMServiceStatusChangedNotification = @"__kIMServiceStatusChangedNotification";
NSString *const IMStatusImagesChangedAppearanceNotification = @"__kIMStatusImagesChangedAppearanceNotification";
