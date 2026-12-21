#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSSet.h>
#import <CoreData/NSPersistentStoreRequest.h>

NS_ASSUME_NONNULL_BEGIN

@class NSPersistentStoreRequest;
@class NSManagedObject;

/// A request to write a context's inserted, updated and deleted objects to a store.
API_AVAILABLE(macosx(10.7),ios(5.0))
@interface NSSaveChangesRequest : NSPersistentStoreRequest {
}

/// Creates a request for the given sets of changed objects.
- (instancetype)initWithInsertedObjects:(nullable NSSet<NSManagedObject *> *)insertedObjects updatedObjects:(nullable NSSet<NSManagedObject *> *)updatedObjects deletedObjects:(nullable NSSet<NSManagedObject *> *)deletedObjects lockedObjects:(nullable NSSet<NSManagedObject *> *)lockedObjects NS_SWIFT_NAME(init(inserted:updated:deleted:locked:));

/// Objects to add to the store.
@property (nullable, readonly, strong) NSSet<__kindof NSManagedObject *> *insertedObjects;

/// Objects whose changes are to be written.
@property (nullable, readonly, strong) NSSet<__kindof NSManagedObject *> *updatedObjects;

/// Objects to remove from the store.
@property (nullable, readonly, strong) NSSet<__kindof NSManagedObject *> *deletedObjects;

/// Unchanged objects whose stored versions must still match for the save to succeed.
@property (nullable, readonly, strong) NSSet<__kindof NSManagedObject *> *lockedObjects;

@end

NS_ASSUME_NONNULL_END
