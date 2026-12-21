#pragma once
#import <Foundation/NSArray.h>
#import <CoreData/NSPersistentStore.h>
#import <CoreData/NSPersistentStoreRequest.h>

NS_ASSUME_NONNULL_BEGIN

@class NSManagedObjectContext;
@class NSManagedObjectID;
@class NSManagedObject;
@class NSRelationshipDescription;
@class NSIncrementalStoreNode;
@class NSEntityDescription;

/// Abstract store that loads and saves data piece by piece, as requests ask for it.
API_AVAILABLE(macosx(10.7),ios(5.0))
@interface NSIncrementalStore : NSPersistentStore {
}

/// Reads the store's metadata; subclasses override it, returning NO with an error on failure.
-(BOOL)loadMetadata:(NSError **)error;

/// Answers a fetch or save request; subclasses override it, returning nil with an error on failure.
- (nullable id)executeRequest:(NSPersistentStoreRequest *)request withContext:(nullable NSManagedObjectContext*)context error:(NSError **)error;

/// The attribute and to-one values of an object, for filling in a fault; subclasses override it.
- (nullable NSIncrementalStoreNode *)newValuesForObjectWithID:(NSManagedObjectID*)objectID withContext:(NSManagedObjectContext*)context error:(NSError**)error;

/// The destination identifier or identifiers of an object's relationship; subclasses override it.
- (nullable id)newValueForRelationship:(NSRelationshipDescription*)relationship forObjectWithID:(NSManagedObjectID*)objectID withContext:(nullable NSManagedObjectContext *)context error:(NSError **)error;

/// A unique identifier for a new store at a location.
+ (id)identifierForNewStoreAtURL:(NSURL*)storeURL;

/// Assigns permanent identifiers to newly inserted objects; subclasses override it.
- (nullable NSArray<NSManagedObjectID *> *)obtainPermanentIDsForObjects:(NSArray<NSManagedObject *> *)array error:(NSError **)error;

/// Called when a context starts using objects of the store.
- (void)managedObjectContextDidRegisterObjectsWithIDs:(NSArray<NSManagedObjectID *> *)objectIDs;

/// Called when a context stops using objects of the store.
- (void)managedObjectContextDidUnregisterObjectsWithIDs:(NSArray<NSManagedObjectID *> *)objectIDs;

/// Makes the object identifier for an entity and a store-specific reference value.
- (NSManagedObjectID *)newObjectIDForEntity:(NSEntityDescription *)entity referenceObject:(id)data NS_SWIFT_NAME(newObjectID(for:referenceObject:));

/// The store-specific reference value of an object identifier.
- (id)referenceObjectForObjectID:(NSManagedObjectID *)objectID;

@end

NS_ASSUME_NONNULL_END
