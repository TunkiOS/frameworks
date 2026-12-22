#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

#define AVAUDIOUNITCOMPONENT_HAVE_AUDIOCOMPONENT 1

#import <AudioToolbox/AudioComponent.h>
#import <AudioToolbox/AUComponent.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const AVAudioUnitTypeOutput API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAudioUnitTypeMusicDevice API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAudioUnitTypeMusicEffect API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAudioUnitTypeFormatConverter API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAudioUnitTypeEffect API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAudioUnitTypeMixer API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAudioUnitTypePanner API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAudioUnitTypeGenerator API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAudioUnitTypeOfflineEffect API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAudioUnitTypeMIDIProcessor API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAudioUnitManufacturerNameApple API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitComponent : NSObject {
@protected
    void *_impl;
}
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) NSString * _Nonnull typeName;
@property (readonly, nonatomic) NSString * _Nonnull localizedTypeName;
@property (readonly, nonatomic) NSString * _Nonnull manufacturerName;
@property (readonly, nonatomic) NSUInteger version;
@property (readonly, nonatomic) NSString * _Nonnull versionString;
@property (readonly, nonatomic, nullable) NSURL *componentURL API_DEPRECATED("No longer supported.", macos(10.10, 10.11));
@property (readonly, nonatomic) NSArray<NSNumber *> *availableArchitectures API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, getter=isSandboxSafe, nonatomic) BOOL sandboxSafe;
@property (readonly, nonatomic) BOOL hasMIDIInput;
@property (readonly, nonatomic) BOOL hasMIDIOutput;
@property (readonly, nonatomic) AudioComponent _Nonnull audioComponent;
@property (copy) NSArray<NSString *> *userTagNames API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull allTagNames;
@property (readonly, nonatomic) AudioComponentDescription audioComponentDescription;
@property (readonly, nonatomic, nullable) NSURL *iconURL API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nonatomic, nullable) NSImage *icon API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nonatomic) BOOL passesAUVal API_AVAILABLE(ios(16.0), macos(10.10)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL hasCustomView API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull configurationDictionary API_AVAILABLE(ios(16.0), macos(10.10)) API_UNAVAILABLE(tvos, watchos);
- (BOOL)supportsNumberInputChannels:(NSInteger)numInputChannels outputChannels:(NSInteger)numOutputChannels API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
@end

extern NSString *const AVAudioUnitComponentTagsDidChangeNotification API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitComponentManager : NSObject {
@protected
    void *_impl;
}
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull tagNames;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull standardLocalizedTagNames;
+ (nonnull instancetype)sharedAudioUnitComponentManager;
- (nonnull NSArray<AVAudioUnitComponent *> *)componentsMatchingPredicate:(nonnull NSPredicate *)predicate;
- (nonnull NSArray<AVAudioUnitComponent *> *)componentsPassingTest:(nonnull BOOL (^)(AVAudioUnitComponent * _Nonnull __strong, BOOL * _Nonnull))testHandler;
- (nonnull NSArray<AVAudioUnitComponent *> *)componentsMatchingDescription:(AudioComponentDescription)desc;
@end

extern const NSNotificationName AVAudioUnitComponentManagerRegistrationsChangedNotification __attribute__((swift_name("AVAudioUnitComponentManager.registrationsChangedNotification"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
