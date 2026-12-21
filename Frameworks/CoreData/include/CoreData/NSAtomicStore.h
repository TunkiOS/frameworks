#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSSet.h>
#import <Foundation/NSString.h>
#import <Foundation/NSError.h>
#import <Foundation/NSURL.h>
#import <CoreData/NSPersistentStore.h>
#import <CoreData/NSAtomicStoreCacheNode.h>
#import <CoreData/NSManagedObject.h>

NS_ASSUME_NONNULL_BEGIN

@class NSPersistentStoreCoordinator;
@class NSEntityDescription;
@class NSManagedObjectID;

/// Abstract store that reads and writes all of its data at once, keeping it in memory as cache nodes in between.
API_AVAILABLE(macosx(10.5),ios(3.0))
@interface NSAtomicStore : NSPersistentStore {
}

/// Creates a store for a coordinator, a model configuration, a location and options.
- (instancetype)initWithPersistentStoreCoordinator:(nullable NSPersistentStoreCoordinator *)coordinator configurationName:(nullable NSString *)configurationName URL:(NSURL *)url options:(nullable NSDictionary *)options;

/// Reads the whole store into cache nodes; subclasses override it, returning NO with an error on failure.
- (BOOL)load:(NSError **)error;

/// Writes the whole store out; subclasses override it, returning NO with an error on failure.
- (BOOL)save:(NSError **)error;

/// Makes a cache node for a newly inserted object; subclasses override it.
- (NSAtomicStoreCacheNode *)newCacheNodeForManagedObject:(NSManagedObject *)managedObject;

/// Copies a changed object's values into its cache node; subclasses override it.
- (void)updateCacheNode:(NSAtomicStoreCacheNode *)node fromManagedObject:(NSManagedObject *)managedObject;

/// Every cache node the store holds.
- (NSSet<__kindof NSAtomicStoreCacheNode *> *)cacheNodes;

/// Adds cache nodes to the store.
- (void)addCacheNodes:(NSSet<__kindof NSAtomicStoreCacheNode *> *)cacheNodes;

/// Called before cache nodes of deleted objects are dropped.
- (void)willRemoveCacheNodes:(NSSet<__kindof NSAtomicStoreCacheNode *> *)cacheNodes;

/// The cache node of an object identifier, or nil if there is none.
- (nullable NSAtomicStoreCacheNode *)cacheNodeForObjectID:(NSManagedObjectID *)objectID;

/// The object identifier for an entity and a store-specific reference value.
- (NSManagedObjectID *)objectIDForEntity:(NSEntityDescription *)entity referenceObject:(id)data NS_SWIFT_NAME(objectID(for:withReferenceObject:));

/// Makes the store-specific reference value of a new object; subclasses override it.
- (id)newReferenceObjectForManagedObject:(NSManagedObject *)managedObject;

/// The store-specific reference value of an object identifier.
- (id)referenceObjectForObjectID:(NSManagedObjectID *)objectID;

@end

NS_ASSUME_NONNULL_END
