#pragma once
#import <Foundation/NSArray.h>

#import <CoreData/NSPersistentStoreRequest.h>
#import <CoreData/NSPersistentStoreResult.h>

@class NSFetchRequest;
@class NSManagedObjectID;

NS_ASSUME_NONNULL_BEGIN

/// A request that deletes every matching object directly in the store, without loading the objects.
API_AVAILABLE(macosx(10.11),ios(9.0))
@interface NSBatchDeleteRequest : NSPersistentStoreRequest {
}

/// Not available: a delete needs a fetch request or object identifiers.
- (instancetype)init NS_UNAVAILABLE;
/// Creates a request that deletes the objects a fetch request matches.
- (instancetype)initWithFetchRequest:(NSFetchRequest *)fetch NS_DESIGNATED_INITIALIZER;
/// Creates a request that deletes the objects with the given identifiers.
- (instancetype)initWithObjectIDs:(NSArray<NSManagedObjectID *> *)objects;

/// What the request reports back.
@property NSBatchDeleteRequestResultType resultType;

/// The fetch request that picks the objects to delete.
@property (readonly, copy) NSFetchRequest *fetchRequest;

@end

NS_ASSUME_NONNULL_END
