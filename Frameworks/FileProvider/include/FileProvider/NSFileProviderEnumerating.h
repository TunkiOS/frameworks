#pragma once
#include <os/availability.h>
#import <FileProvider/NSFileProviderExtension.h>
#import <FileProvider/NSFileProviderItem.h>
#import <CoreGraphics/CoreGraphics.h>

typedef NSData *NSFileProviderSyncAnchor API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos) __attribute__((swift_wrapper(struct)));
typedef NSData *NSFileProviderPage API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos) extern const NSFileProviderPage _Nonnull NSFileProviderInitialPageSortedByDate;
API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos) extern const NSFileProviderPage _Nonnull NSFileProviderInitialPageSortedByName;

API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderEnumerationObserver <NSObject>
- (void)didEnumerateItems:(nonnull NSArray<id<NSFileProviderItem>> *)updatedItems;
- (void)finishEnumeratingUpToPage:(nullable NSFileProviderPage)nextPage __attribute__((swift_name("finishEnumerating(upTo:)")));
- (void)finishEnumeratingWithError:(nonnull NSError *)error;
@optional
@property (readonly, nonatomic) NSInteger suggestedPageSize API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@end

API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderChangeObserver <NSObject>
- (void)didUpdateItems:(nonnull NSArray<id<NSFileProviderItem>> *)updatedItems;
- (void)didDeleteItemsWithIdentifiers:(nonnull NSArray<NSFileProviderItemIdentifier> *)deletedItemIdentifiers;
- (void)finishEnumeratingChangesUpToSyncAnchor:(nonnull NSFileProviderSyncAnchor)anchor moreComing:(BOOL)moreComing __attribute__((swift_name("finishEnumeratingChanges(upTo:moreComing:)")));
- (void)finishEnumeratingWithError:(nonnull NSError *)error;
@optional
@property (readonly, nonatomic) NSInteger suggestedBatchSize API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@end

API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderEnumerator <NSObject>
- (void)invalidate;
- (void)enumerateItemsForObserver:(nonnull id<NSFileProviderEnumerationObserver>)observer startingAtPage:(nonnull NSFileProviderPage)page __attribute__((swift_name("enumerateItems(for:startingAt:)")));
@optional
- (void)enumerateChangesForObserver:(nonnull id<NSFileProviderChangeObserver>)observer fromSyncAnchor:(nonnull NSFileProviderSyncAnchor)syncAnchor __attribute__((swift_name("enumerateChanges(for:from:)")));
- (void)currentSyncAnchorWithCompletionHandler:(nonnull void (^)(NSFileProviderSyncAnchor _Nullable))completionHandler;
@end

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos)
@interface NSFileProviderExtension(NSFileProviderEnumeration)
- (nullable id<NSFileProviderEnumerator>)enumeratorForContainerItemIdentifier:(nonnull NSFileProviderItemIdentifier)containerItemIdentifier error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("enumerator(for:)")));
@end

#ifdef __cplusplus
}
#endif
