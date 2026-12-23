#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

#define AVAUDIOUNITCOMPONENT_HAVE_AUDIOCOMPONENT 1

#import <AudioToolbox/AudioComponent.h>
#import <AudioToolbox/AUComponent.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The name of the type for units of the kind "output".
extern NSString *const AVAudioUnitTypeOutput API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The name of the type for units of the kind "music device".
extern NSString *const AVAudioUnitTypeMusicDevice API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The name of the type for units of the kind "music effect".
extern NSString *const AVAudioUnitTypeMusicEffect API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The name of the type for units of the kind "format converter".
extern NSString *const AVAudioUnitTypeFormatConverter API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The name of the type for units of the kind "effect".
extern NSString *const AVAudioUnitTypeEffect API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The name of the type for units of the kind "mixer".
extern NSString *const AVAudioUnitTypeMixer API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The name of the type for units of the kind "panner".
extern NSString *const AVAudioUnitTypePanner API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The name of the type for units of the kind "generator".
extern NSString *const AVAudioUnitTypeGenerator API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The name of the type for units of the kind "offline effect".
extern NSString *const AVAudioUnitTypeOfflineEffect API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The name of the type for units of the kind "MIDI processor".
extern NSString *const AVAudioUnitTypeMIDIProcessor API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// What the units of the system name as who made them.
extern NSString *const AVAudioUnitManufacturerNameApple API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);

/// A kind of unit that there is.
API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitComponent : NSObject {
@protected
    void *_impl;
}
/// What it is called.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// Which type it is of, as one of the AVAudioUnitType constants.
@property (readonly, nonatomic) NSString * _Nonnull typeName;
/// The same, in the user's language.
@property (readonly, nonatomic) NSString * _Nonnull localizedTypeName;
/// Who made it.
@property (readonly, nonatomic) NSString * _Nonnull manufacturerName;
/// Its version, with the major number above 16 bits, the minor above 8, and the patch below.
@property (readonly, nonatomic) NSUInteger version;
/// Its version, for reading.
@property (readonly, nonatomic) NSString * _Nonnull versionString;
/// Where it is.
@property (readonly, nonatomic, nullable) NSURL *componentURL API_DEPRECATED("No longer supported.", macos(10.10, 10.11));
/// The processors it is built for.
@property (nonnull, readonly, nonatomic) NSArray<NSNumber *> *availableArchitectures API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos);
/// Whether it works in a sandbox.
@property (readonly, getter=isSandboxSafe, nonatomic) BOOL sandboxSafe;
/// Whether it takes MIDI events.
@property (readonly, nonatomic) BOOL hasMIDIInput;
/// Whether it gives MIDI events.
@property (readonly, nonatomic) BOOL hasMIDIOutput;
/// The component of AudioToolbox, if there is one.
@property (readonly, nonatomic) AudioComponent _Nonnull audioComponent;
/// Words that the user gave it. They last as long as the program here.
@property (nonnull, copy) NSArray<NSString *> *userTagNames API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos);
/// Those and the words it came with.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull allTagNames;
/// Its type, kind and maker.
@property (readonly, nonatomic) AudioComponentDescription audioComponentDescription;
/// Where its icon is.
@property (readonly, nonatomic, nullable) NSURL *iconURL API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos);
#if TARGET_OS_OSX
/// Its icon.
@property (readonly, nonatomic, nullable) NSImage *icon API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos, watchos);
#endif
/// Whether it passes the system's test.
@property (readonly, nonatomic) BOOL passesAUVal API_AVAILABLE(ios(16.0), macos(10.10)) API_UNAVAILABLE(tvos, watchos);
/// Whether it has a view of its own.
@property (readonly, nonatomic) BOOL hasCustomView API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos);
/// What it says about its channels and more.
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull configurationDictionary API_AVAILABLE(ios(16.0), macos(10.10)) API_UNAVAILABLE(tvos, watchos);
/// Whether it takes so many channels and gives so many.
- (BOOL)supportsNumberInputChannels:(NSInteger)numInputChannels outputChannels:(NSInteger)numOutputChannels API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
@end

/// Sent when the words for a kind of unit changed.
extern NSString *const AVAudioUnitComponentTagsDidChangeNotification API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);

/// Finds the kinds of units there are.
API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitComponentManager : NSObject {
@protected
    void *_impl;
}
/// All words in use.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull tagNames;
/// The words that the system uses, in the user's language.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull standardLocalizedTagNames;
/// The one there is.
+ (nonnull instancetype)sharedAudioUnitComponentManager;
/// The kinds that fit a predicate.
- (nonnull NSArray<AVAudioUnitComponent *> *)componentsMatchingPredicate:(nonnull NSPredicate *)predicate;
/// The kinds a block says yes to.
- (nonnull NSArray<AVAudioUnitComponent *> *)componentsPassingTest:(nonnull BOOL (^)(AVAudioUnitComponent * _Nonnull __strong, BOOL * _Nonnull))testHandler;
/// The kinds that fit a description, in which 0 fits everything.
- (nonnull NSArray<AVAudioUnitComponent *> *)componentsMatchingDescription:(AudioComponentDescription)desc;
@end

/// Sent when there are other kinds of units than before.
extern const NSNotificationName AVAudioUnitComponentManagerRegistrationsChangedNotification __attribute__((swift_name("AVAudioUnitComponentManager.registrationsChangedNotification"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
