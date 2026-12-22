#pragma once
#include <os/availability.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <CoreGraphics/CoreGraphics.h>
#import <FileProvider/NSFileProviderExtension.h>
#import <FileProvider/NSFileProviderItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos)
@interface NSFileProviderExtension(NSFileProviderThumbnailing)
- (nonnull NSProgress *)fetchThumbnailsForItemIdentifiers:(nonnull NSArray<NSFileProviderItemIdentifier> *)itemIdentifiers requestedSize:(CGSize)size perThumbnailCompletionHandler:(nonnull void (^)(NSFileProviderItemIdentifier _Nonnull __strong, NSData * _Nullable __strong, NSError * _Nullable))perThumbnailCompletionHandler completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("fetchThumbnails(for:requestedSize:perThumbnailCompletionHandler:completionHandler:)"))) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
