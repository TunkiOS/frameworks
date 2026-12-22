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

API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLThumbnailGenerator : NSObject
@property (readonly, class) QLThumbnailGenerator *sharedGenerator NS_SWIFT_NAME(shared) __attribute__((swift_name("shared")));
- (void)generateBestRepresentationForRequest:(nonnull QLThumbnailGenerationRequest *)request completionHandler:(nonnull void (^)(QLThumbnailRepresentation * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("generateBestRepresentation(for:completion:)")));
- (void)generateRepresentationsForRequest:(nonnull QLThumbnailGenerationRequest *)request updateHandler:(void (^ _Nullable)(QLThumbnailRepresentation * _Nullable __strong, QLThumbnailRepresentationType, NSError * _Nullable))updateHandler __attribute__((swift_name("generateRepresentations(for:update:)")));
- (void)cancelRequest:(nonnull QLThumbnailGenerationRequest *)request;
- (void)saveBestRepresentationForRequest:(nonnull QLThumbnailGenerationRequest *)request toFileAtURL:(nonnull NSURL *)fileURL asContentType:(nonnull UTType *)contentType completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("saveBestRepresentation(for:to:as:completion:)")));
- (void)saveBestRepresentationForRequest:(nonnull QLThumbnailGenerationRequest *)request toFileAtURL:(nonnull NSURL *)fileURL withContentType:(nonnull NSString *)contentType completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("saveBestRepresentation(for:to:contentType:completion:)"))) API_DEPRECATED("No longer supported.", macos(11.0, 15.0), ios(14.0, 18.0));
@end

#ifdef __cplusplus
}
#endif
