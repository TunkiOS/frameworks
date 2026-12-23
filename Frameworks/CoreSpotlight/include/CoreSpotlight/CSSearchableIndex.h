#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItem.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of the errors of indexes.
extern NSString *const _Nonnull CSIndexErrorDomain API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
enum __attribute__((enum_extensibility(open))) CSIndexErrorCode : NSInteger;
typedef enum CSIndexErrorCode CSIndexErrorCode;

/// Why an index couldn't do something.
enum API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) CSIndexErrorCode : NSInteger {
    /// It isn't known.
    CSIndexErrorCodeUnknownError = -1,
    /// The index can't be reached.
    CSIndexErrorCodeIndexUnavailableError = -1000,
    /// An item isn't valid.
    CSIndexErrorCodeInvalidItemError = -1001,
    /// The state is too long.
    CSIndexErrorCodeInvalidClientStateError = -1002,
    /// The connection to the index broke.
    CSIndexErrorCodeRemoteConnectionError = -1003,
    /// The program has too many items.
    CSIndexErrorCodeQuotaExceeded = -1004,
    /// This device has no index.
    CSIndexErrorCodeIndexingUnsupported = -1005,
    /// The state isn't the one that was expected.
    CSIndexErrorCodeMismatchedClientState API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos) = -1006
};
@protocol CSSearchableIndexDelegate;

/// The index that a program's items are in.
API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableIndex : NSObject
/// Gives the index items again when they are lost.
@property (weak, nullable) id<CSSearchableIndexDelegate> indexDelegate;
/// How the index's file is protected.
@property (readonly, nonatomic) NSFileProtectionType _Nonnull protectionClass API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether this device has an index.
+ (BOOL)isIndexingAvailable;
/// The program's index.
+ (nonnull instancetype)defaultSearchableIndex;
/// The program's index with a name. Only such an index can take batches.
- (nonnull instancetype)initWithName:(nonnull NSString *)name;
/// The program's index with a name, whose file is protected in a way.
- (nonnull instancetype)initWithName:(nonnull NSString *)name protectionClass:(nullable NSFileProtectionType)protectionClass;
/// Adds items, or changes those with the same identifiers.
- (void)indexSearchableItems:(nonnull NSArray<CSSearchableItem *> *)items completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
/// Removes items.
- (void)deleteSearchableItemsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
/// Removes the items of some domains and of the domains in them.
- (void)deleteSearchableItemsWithDomainIdentifiers:(nonnull NSArray<NSString *> *)domainIdentifiers completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
/// Removes all items.
- (void)deleteAllSearchableItemsWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
@end

/// Several changes that are made together.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableIndex(CSOptionalBatching)
/// Collects changes from now on.
- (void)beginIndexBatch;
/// Makes the collected changes if the last state is the expected one, and keeps the new one.
- (void)endIndexBatchWithExpectedClientState:(nullable NSData *)expectedClientState newClientState:(nonnull NSData *)newClientState completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler __attribute__((swift_name("endIndexBatch(expectedClientState:newClientState:completionHandler:)"))) API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// Makes the collected changes, and keeps a state that says how far the program is.
- (void)endIndexBatchWithClientState:(nonnull NSData *)clientState completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
/// Finds the state that was kept with the last batch.
- (void)fetchLastClientStateWithCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler;
@end

/// What is in other programs' items.
API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface CSSearchableIndex(CSExternalProvider)
/// Asks a program for an item's data in a type.
- (void)fetchDataForBundleIdentifier:(nonnull NSString *)bundleIdentifier itemIdentifier:(nonnull NSString *)itemIdentifier contentType:(nonnull UTType *)contentType completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler;
@end

/// Gives an index its items again.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@protocol CSSearchableIndexDelegate <NSObject>
/// All items have to be added again. The handler must be called at the end.
- (void)searchableIndex:(nonnull CSSearchableIndex *)searchableIndex reindexAllSearchableItemsWithAcknowledgementHandler:(nonnull void (^)(void))acknowledgementHandler;
/// Some items have to be added again. The handler must be called at the end.
- (void)searchableIndex:(nonnull CSSearchableIndex *)searchableIndex reindexSearchableItemsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers acknowledgementHandler:(nonnull void (^)(void))acknowledgementHandler;
@optional
/// The index is busy and takes items more slowly.
- (void)searchableIndexDidThrottle:(nonnull CSSearchableIndex *)searchableIndex;
/// The index takes items as usual again.
- (void)searchableIndexDidFinishThrottle:(nonnull CSSearchableIndex *)searchableIndex;
/// An item's data in a type.
- (nullable NSData *)dataForSearchableIndex:(nonnull CSSearchableIndex *)searchableIndex itemIdentifier:(nonnull NSString *)itemIdentifier typeIdentifier:(nonnull NSString *)typeIdentifier error:(out NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.13), ios(11.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// A file with an item's data in a type.
- (nullable NSURL *)fileURLForSearchableIndex:(nonnull CSSearchableIndex *)searchableIndex itemIdentifier:(nonnull NSString *)itemIdentifier typeIdentifier:(nonnull NSString *)typeIdentifier inPlace:(BOOL)inPlace error:(out NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.13), ios(11.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Gives the handler the items with some identifiers.
- (void)searchableItemsForIdentifiers:(nonnull NSArray<NSString *> *)identifiers searchableItemsHandler:(nonnull void (^)(NSArray<CSSearchableItem *> * _Nonnull))searchableItemsHandler __attribute__((swift_async(not_swift_private, 2))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
/// Gives the handler the items with some identifiers, whose files are protected in a way.
- (void)searchableItemsForIdentifiers:(nonnull NSArray<NSString *> *)identifiers protectionClass:(nonnull NSFileProtectionType)protectionClass searchableItemsHandler:(nonnull void (^)(NSArray<CSSearchableItem *> * _Nonnull))searchableItemsHandler __attribute__((swift_async(not_swift_private, 3))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
/// The system has found out more about some items.
- (void)searchableItemsDidUpdate:(nonnull NSArray<CSSearchableItem *> *)items API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
