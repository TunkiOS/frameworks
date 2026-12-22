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

/// A request to set audio source in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetAudioSourceInCarIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithAudioSource:(INCarAudioSource)audioSource relativeAudioSourceReference:(INRelativeReference)relativeAudioSourceReference __attribute__((objc_designated_initializer));
/// The audio source.
@property (readonly, assign, atomic) INCarAudioSource audioSource;
/// The relative audio source reference.
@property (readonly, assign, atomic) INRelativeReference relativeAudioSourceReference;
@end

@class INSetAudioSourceInCarIntentResponse;

/// Something that can set audio source in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetAudioSourceInCarIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSetAudioSourceInCar:(nonnull INSetAudioSourceInCarIntent *)intent completion:(nonnull void (^)(INSetAudioSourceInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSetAudioSourceInCar:(nonnull INSetAudioSourceInCarIntent *)intent completion:(nonnull void (^)(INSetAudioSourceInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the audio source, and calls the block with what the app makes of it.
- (void)resolveAudioSourceForSetAudioSourceInCar:(nonnull INSetAudioSourceInCarIntent *)intent withCompletion:(nonnull void (^)(INCarAudioSourceResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAudioSource(for:with:)")));
/// Looks at the relative audio source reference, and calls the block with what the app makes of it.
- (void)resolveRelativeAudioSourceReferenceForSetAudioSourceInCar:(nonnull INSetAudioSourceInCarIntent *)intent withCompletion:(nonnull void (^)(INRelativeReferenceResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRelativeAudioSourceReference(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
