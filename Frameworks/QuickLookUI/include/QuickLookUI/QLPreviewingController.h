#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <QuickLook/QLBase.h>

@class QLPreviewReply;
@class QLFilePreviewRequest;
typedef void (^QLPreviewItemLoadingBlock)(NSError * _Nullable) API_DEPRECATED("No longer supported.", macos(10.13, 10.14)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@protocol QLPreviewingController <NSObject>
@optional
- (void)preparePreviewOfSearchableItemWithIdentifier:(nonnull NSString *)identifier queryString:(NSString * _Nullable)queryString completionHandler:(nonnull void (^)(NSError * _Nullable))handler __attribute__((swift_name("preparePreviewOfSearchableItem(identifier:queryString:completionHandler:)")));
- (void)preparePreviewOfFileAtURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSError * _Nullable))handler __attribute__((swift_name("preparePreviewOfFile(at:completionHandler:)")));
- (void)providePreviewForFileRequest:(nonnull QLFilePreviewRequest *)request completionHandler:(nonnull void (^)(QLPreviewReply * _Nullable __strong, NSError * _Nullable))handler __attribute__((swift_name("providePreview(for:completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
