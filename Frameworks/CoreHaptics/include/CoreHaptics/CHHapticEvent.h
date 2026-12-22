#pragma once
#include <os/availability.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSDate.h>
#import <Foundation/NSObject.h>
#import <Foundation/NSObjCRuntime.h>

@class CHHapticEventParameter;
typedef NSString *CHHapticEventType __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern CHHapticEventType CHHapticEventTypeHapticTransient API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventType CHHapticEventTypeHapticContinuous API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventType CHHapticEventTypeAudioContinuous API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventType CHHapticEventTypeAudioCustom API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
typedef NSUInteger CHHapticAudioResourceID;

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos)
@interface CHHapticEvent : NSObject
@property (readonly) CHHapticEventType _Nonnull type;
@property (readonly) NSArray<CHHapticEventParameter *> * _Nonnull eventParameters;
@property (readwrite) NSTimeInterval relativeTime;
@property (readwrite) NSTimeInterval duration;
- (nullable instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithEventType:(nonnull CHHapticEventType)type parameters:(nonnull NSArray<CHHapticEventParameter *> *)eventParams relativeTime:(NSTimeInterval)time;
- (nonnull instancetype)initWithEventType:(nonnull CHHapticEventType)type parameters:(nonnull NSArray<CHHapticEventParameter *> *)eventParams relativeTime:(NSTimeInterval)time duration:(NSTimeInterval)duration;
- (nonnull instancetype)initWithAudioResourceID:(CHHapticAudioResourceID)resID parameters:(nonnull NSArray<CHHapticEventParameter *> *)eventParams relativeTime:(NSTimeInterval)time;
- (nonnull instancetype)initWithAudioResourceID:(CHHapticAudioResourceID)resID parameters:(nonnull NSArray<CHHapticEventParameter *> *)eventParams relativeTime:(NSTimeInterval)time duration:(NSTimeInterval)duration;
@end

#ifdef __cplusplus
}
#endif
