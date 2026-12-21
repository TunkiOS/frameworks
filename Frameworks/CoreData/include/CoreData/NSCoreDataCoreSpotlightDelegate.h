#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSNotification.h>

#import <CoreData/CoreDataDefines.h>

#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)

@class NSManagedObjectContext;
@class NSPersistentStoreCoordinator;
@class NSPersistentStoreDescription;
@class NSManagedObjectModel;
@class NSManagedObject;
@class CSSearchableIndex;
@class CSSearchableItem;
@class CSSearchableItemAttributeSet;

NS_ASSUME_NONNULL_BEGIN

/// Posted when the delegate has brought its Spotlight index up to date with the store.
COREDATA_EXTERN NSNotificationName const NSCoreDataCoreSpotlightDelegateIndexDidUpdateNotification API_AVAILABLE(macosx(11.0),ios(14.0),tvos(NA),watchos(NA));

/// Keeps a Spotlight index of a store's objects in step with the store.
API_AVAILABLE(macosx(10.13),ios(11.0)) API_UNAVAILABLE(tvos,watchos)
@interface NSCoreDataCoreSpotlightDelegate : NSObject {
}

/// Whether the delegate is indexing now.
@property (getter=isIndexingEnabled, readonly) BOOL indexingEnabled API_AVAILABLE(macosx(12.0),ios(15.0),tvos(NA),watchos(NA));

/// The domain the indexed items are grouped under.
- (NSString *)domainIdentifier;

/// The name of the Spotlight index to use, or nil for the default index.
- (nullable NSString *)indexName;

/// Not available; a delegate needs a store.
- (instancetype)init NS_UNAVAILABLE;

/// Creates a delegate that indexes the described store of the coordinator.
- (instancetype)initForStoreWithDescription:(NSPersistentStoreDescription *)description
                                coordinator:(NSPersistentStoreCoordinator *)psc NS_DESIGNATED_INITIALIZER API_AVAILABLE(macosx(10.15),ios(13.0),tvos(NA),watchos(NA));

/// Creates a delegate for the described store with the given model.
- (instancetype)initForStoreWithDescription:(NSPersistentStoreDescription *)description
                                      model:(NSManagedObjectModel *)model API_DEPRECATED_WITH_REPLACEMENT("initForStoreWithDescription:coordinator:", macosx(10.13,12.0),ios(11.0,15.0));

/// Starts keeping the index up to date.
- (void)startSpotlightIndexing API_AVAILABLE(macosx(10.15),ios(13.0),tvos(NA),watchos(NA));

/// Stops keeping the index up to date.
- (void)stopSpotlightIndexing API_AVAILABLE(macosx(10.15),ios(13.0),tvos(NA),watchos(NA));

/// Removes everything the delegate indexed, then calls the handler.
- (void)deleteSpotlightIndexWithCompletionHandler:(void (^)(NSError * _Nullable error))completionHandler API_AVAILABLE(macosx(11.0),ios(14.0),tvos(NA),watchos(NA));

/// The searchable attributes for an object, or nil to leave it out of the index; override to choose them.
- (nullable CSSearchableItemAttributeSet *)attributeSetForObject:(NSManagedObject*)object;

/// Rebuilds the whole index when Spotlight asks, then calls the handler.
- (void)searchableIndex:(CSSearchableIndex *)searchableIndex reindexAllSearchableItemsWithAcknowledgementHandler:(void (^)(void))acknowledgementHandler;

/// Rebuilds the index entries with the identifiers when Spotlight asks, then calls the handler.
- (void)searchableIndex:(CSSearchableIndex *)searchableIndex reindexSearchableItemsWithIdentifiers:(NSArray <NSString *> *)identifiers
 acknowledgementHandler:(void (^)(void))acknowledgementHandler;

@end

NS_ASSUME_NONNULL_END

#endif
