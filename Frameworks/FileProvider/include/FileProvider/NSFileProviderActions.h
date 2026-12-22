#pragma once
#include <os/availability.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <FileProvider/NSFileProviderExtension.h>
#import <Foundation/Foundation.h>

typedef NSString *NSFileProviderExtensionActionIdentifier API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos)
@interface NSFileProviderExtension(NSFileProviderActions)
- (void)importDocumentAtURL:(nonnull NSURL *)fileURL toParentItemIdentifier:(nonnull NSFileProviderItemIdentifier)parentItemIdentifier completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)createDirectoryWithName:(nonnull NSString *)directoryName inParentItemIdentifier:(nonnull NSFileProviderItemIdentifier)parentItemIdentifier completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)renameItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier toName:(nonnull NSString *)itemName completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)reparentItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier toParentItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)parentItemIdentifier newName:(nullable NSString *)newName completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)trashItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)untrashItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier toParentItemIdentifier:(nullable NSFileProviderItemIdentifier)parentItemIdentifier completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)deleteItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)setLastUsedDate:(nullable NSDate *)lastUsedDate forItemIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)setTagData:(nullable NSData *)tagData forItemIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)setFavoriteRank:(nullable NSNumber *)favoriteRank forItemIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
