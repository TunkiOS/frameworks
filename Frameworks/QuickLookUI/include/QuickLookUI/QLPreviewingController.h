#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <QuickLook/QLBase.h>

@class QLPreviewReply;
@class QLFilePreviewRequest;
/// Called when an item has been loaded, or with an error.
typedef void (^QLPreviewItemLoadingBlock)(NSError * _Nullable) API_DEPRECATED("No longer supported.", macos(10.13, 10.14)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

/// What the view controller of a preview extension does.
__attribute__((visibility("default")))
@protocol QLPreviewingController <NSObject>
@optional
/// Gets ready to show an item that Spotlight found.
- (void)preparePreviewOfSearchableItemWithIdentifier:(nonnull NSString *)identifier queryString:(NSString * _Nullable)queryString completionHandler:(nonnull void (^)(NSError * _Nullable))handler __attribute__((swift_name("preparePreviewOfSearchableItem(identifier:queryString:completionHandler:)")));
/// Gets ready to show a file.
- (void)preparePreviewOfFileAtURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSError * _Nullable))handler __attribute__((swift_name("preparePreviewOfFile(at:completionHandler:)")));
/// Answers a request with data instead of a view.
- (void)providePreviewForFileRequest:(nonnull QLFilePreviewRequest *)request completionHandler:(nonnull void (^)(QLPreviewReply * _Nullable __strong, NSError * _Nullable))handler __attribute__((swift_name("providePreview(for:completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
