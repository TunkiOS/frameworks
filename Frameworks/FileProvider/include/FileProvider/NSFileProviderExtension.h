#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <FileProvider/NSFileProviderItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos)
@interface NSFileProviderExtension : NSObject
- (nullable NSFileProviderItem)itemForIdentifier:(nonnull NSFileProviderItemIdentifier)identifier error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("item(for:)"))) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos);
- (nullable NSURL *)URLForItemWithPersistentIdentifier:(nonnull NSFileProviderItemIdentifier)identifier;
- (nullable NSFileProviderItemIdentifier)persistentIdentifierForItemAtURL:(nonnull NSURL *)url;
- (void)providePlaceholderAtURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)startProvidingItemAtURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("startProvidingItem(at:completionHandler:)")));
- (void)stopProvidingItemAtURL:(nonnull NSURL *)url __attribute__((swift_name("stopProvidingItem(at:)")));
- (void)itemChangedAtURL:(nonnull NSURL *)url;
@end

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos)
@interface NSFileProviderExtension(Deprecated)
+ (BOOL)writePlaceholderAtURL:(nonnull NSURL *)placeholderURL withMetadata:(nonnull NSDictionary<NSURLResourceKey,id> *)metadata error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", ios(8.0, 11.0)) API_UNAVAILABLE(macos, tvos, watchos);
+ (nonnull NSURL *)placeholderURLForURL:(nonnull NSURL *)url API_DEPRECATED("No longer supported.", ios(8.0, 11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nonatomic) NSString *providerIdentifier API_DEPRECATED("No longer supported.", ios(8.0, 11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nonatomic) NSURL *documentStorageURL API_DEPRECATED("No longer supported.", ios(8.0, 11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
