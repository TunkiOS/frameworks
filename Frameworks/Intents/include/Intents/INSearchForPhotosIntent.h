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

/// A request to search for photos.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForPhotosIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithDateCreated:(nullable INDateComponentsRange *)dateCreated locationCreated:(nullable CLPlacemark *)locationCreated albumName:(nullable NSString *)albumName searchTerms:(nullable NSArray<NSString *> *)searchTerms includedAttributes:(INPhotoAttributeOptions)includedAttributes excludedAttributes:(INPhotoAttributeOptions)excludedAttributes peopleInPhoto:(nullable NSArray<INPerson *> *)peopleInPhoto __attribute__((objc_designated_initializer));
/// When it was.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dateCreated;
/// The location created.
@property (readonly, copy, atomic, nullable) CLPlacemark *locationCreated;
/// The album name.
@property (readonly, copy, atomic, nullable) NSString *albumName;
/// The search terms.
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *searchTerms;
/// How many of the search terms have to be so.
@property (readonly, assign, atomic) INConditionalOperator searchTermsOperator;
/// The included attributes.
@property (readonly, assign, atomic) INPhotoAttributeOptions includedAttributes;
/// The excluded attributes.
@property (readonly, assign, atomic) INPhotoAttributeOptions excludedAttributes;
/// The people in photo.
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *peopleInPhoto;
/// How many of the people in photo have to be so.
@property (readonly, assign, atomic) INConditionalOperator peopleInPhotoOperator;
@end

@class INSearchForPhotosIntentResponse;

/// Something that can search for photos.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchForPhotosIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSearchForPhotos:(nonnull INSearchForPhotosIntent *)intent completion:(nonnull void (^)(INSearchForPhotosIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSearchForPhotos:(nonnull INSearchForPhotosIntent *)intent completion:(nonnull void (^)(INSearchForPhotosIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the date created, and calls the block with what the app makes of it.
- (void)resolveDateCreatedForSearchForPhotos:(nonnull INSearchForPhotosIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDateCreated(for:with:)")));
/// Looks at the location created, and calls the block with what the app makes of it.
- (void)resolveLocationCreatedForSearchForPhotos:(nonnull INSearchForPhotosIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveLocationCreated(for:with:)")));
/// Looks at the album name, and calls the block with what the app makes of it.
- (void)resolveAlbumNameForSearchForPhotos:(nonnull INSearchForPhotosIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAlbumName(for:with:)")));
/// Looks at the search terms, and calls the block with what the app makes of it.
- (void)resolveSearchTermsForSearchForPhotos:(nonnull INSearchForPhotosIntent *)intent withCompletion:(nonnull void (^)(NSArray<INStringResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveSearchTerms(for:with:)"))) API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos);
/// Looks at the people in photo, and calls the block with what the app makes of it.
- (void)resolvePeopleInPhotoForSearchForPhotos:(nonnull INSearchForPhotosIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolvePeopleInPhoto(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
