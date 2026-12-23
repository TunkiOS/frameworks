#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <QuickLookThumbnailing/QLThumbnailGenerationRequest.h>
#import <QuickLookThumbnailing/QLThumbnailErrors.h>
#import <QuickLookThumbnailing/QLThumbnailRepresentation.h>
#import <QuickLookThumbnailing/QLThumbnailingBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Makes thumbnails of files.
API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLThumbnailGenerator : NSObject
/// The generator that a program needs no more than one of.
@property (readonly, class) QLThumbnailGenerator *sharedGenerator NS_SWIFT_NAME(shared) __attribute__((swift_name("shared")));
/// Makes the best thumbnail that the request allows, or gives an error.
- (void)generateBestRepresentationForRequest:(nonnull QLThumbnailGenerationRequest *)request completionHandler:(nonnull void (^)(QLThumbnailRepresentation * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("generateBestRepresentation(for:completion:)")));
/// Calls the block for each kind of thumbnail as soon as there is one.
- (void)generateRepresentationsForRequest:(nonnull QLThumbnailGenerationRequest *)request updateHandler:(void (^ _Nullable)(QLThumbnailRepresentation * _Nullable __strong, QLThumbnailRepresentationType, NSError * _Nullable))updateHandler __attribute__((swift_name("generateRepresentations(for:update:)")));
/// Stops a request, which then ends with an error.
- (void)cancelRequest:(nonnull QLThumbnailGenerationRequest *)request;
/// Writes the best thumbnail to a file, as an image of a type.
- (void)saveBestRepresentationForRequest:(nonnull QLThumbnailGenerationRequest *)request toFileAtURL:(nonnull NSURL *)fileURL asContentType:(nonnull UTType *)contentType completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("saveBestRepresentation(for:to:as:completion:)")));
/// Writes the best thumbnail to a file, as an image of a type that is given by its identifier.
- (void)saveBestRepresentationForRequest:(nonnull QLThumbnailGenerationRequest *)request toFileAtURL:(nonnull NSURL *)fileURL withContentType:(nonnull NSString *)contentType completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("saveBestRepresentation(for:to:contentType:completion:)"))) API_DEPRECATED("No longer supported.", macos(11.0, 15.0), ios(14.0, 18.0));
@end

#ifdef __cplusplus
}
#endif
