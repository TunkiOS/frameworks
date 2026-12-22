#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCarAudioSource.h>
#import <Intents/INRelativeReference.h>

@class INCarAudioSourceResolutionResult;
@class INRelativeReferenceResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetAudioSourceInCarIntent : INIntent
- (nonnull instancetype)initWithAudioSource:(INCarAudioSource)audioSource relativeAudioSourceReference:(INRelativeReference)relativeAudioSourceReference __attribute__((objc_designated_initializer));
@property (readonly, assign, atomic) INCarAudioSource audioSource;
@property (readonly, assign, atomic) INRelativeReference relativeAudioSourceReference;
@end

@class INSetAudioSourceInCarIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetAudioSourceInCarIntentHandling <NSObject>
- (void)handleSetAudioSourceInCar:(nonnull INSetAudioSourceInCarIntent *)intent completion:(nonnull void (^)(INSetAudioSourceInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSetAudioSourceInCar:(nonnull INSetAudioSourceInCarIntent *)intent completion:(nonnull void (^)(INSetAudioSourceInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveAudioSourceForSetAudioSourceInCar:(nonnull INSetAudioSourceInCarIntent *)intent withCompletion:(nonnull void (^)(INCarAudioSourceResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAudioSource(for:with:)")));
- (void)resolveRelativeAudioSourceReferenceForSetAudioSourceInCar:(nonnull INSetAudioSourceInCarIntent *)intent withCompletion:(nonnull void (^)(INRelativeReferenceResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRelativeAudioSourceReference(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
