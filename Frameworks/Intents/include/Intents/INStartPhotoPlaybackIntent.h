#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INConditionalOperator.h>
#import <Intents/INPhotoAttributeOptions.h>

@class CLPlacemark;
@class INDateComponentsRange;
@class INDateComponentsRangeResolutionResult;
@class INPerson;
@class INPersonResolutionResult;
@class INPlacemarkResolutionResult;
@class INStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartPhotoPlaybackIntent : INIntent
- (nonnull instancetype)initWithDateCreated:(nullable INDateComponentsRange *)dateCreated locationCreated:(nullable CLPlacemark *)locationCreated albumName:(nullable NSString *)albumName searchTerms:(nullable NSArray<NSString *> *)searchTerms includedAttributes:(INPhotoAttributeOptions)includedAttributes excludedAttributes:(INPhotoAttributeOptions)excludedAttributes peopleInPhoto:(nullable NSArray<INPerson *> *)peopleInPhoto __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dateCreated;
@property (readonly, copy, atomic, nullable) CLPlacemark *locationCreated;
@property (readonly, copy, atomic, nullable) NSString *albumName;
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *searchTerms;
@property (readonly, assign, atomic) INConditionalOperator searchTermsOperator;
@property (readonly, assign, atomic) INPhotoAttributeOptions includedAttributes;
@property (readonly, assign, atomic) INPhotoAttributeOptions excludedAttributes;
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *peopleInPhoto;
@property (readonly, assign, atomic) INConditionalOperator peopleInPhotoOperator;
@end

@class INStartPhotoPlaybackIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INStartPhotoPlaybackIntentHandling <NSObject>
- (void)handleStartPhotoPlayback:(nonnull INStartPhotoPlaybackIntent *)intent completion:(nonnull void (^)(INStartPhotoPlaybackIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmStartPhotoPlayback:(nonnull INStartPhotoPlaybackIntent *)intent completion:(nonnull void (^)(INStartPhotoPlaybackIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveDateCreatedForStartPhotoPlayback:(nonnull INStartPhotoPlaybackIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDateCreated(for:with:)")));
- (void)resolveLocationCreatedForStartPhotoPlayback:(nonnull INStartPhotoPlaybackIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveLocationCreated(for:with:)")));
- (void)resolveAlbumNameForStartPhotoPlayback:(nonnull INStartPhotoPlaybackIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAlbumName(for:with:)")));
- (void)resolvePeopleInPhotoForStartPhotoPlayback:(nonnull INStartPhotoPlaybackIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolvePeopleInPhoto(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
