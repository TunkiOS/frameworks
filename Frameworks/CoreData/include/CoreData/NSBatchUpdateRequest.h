#pragma once
#import <Foundation/NSPredicate.h>
#import <Foundation/NSDictionary.h>

#import <CoreData/NSPersistentStoreRequest.h>
#import <CoreData/NSPersistentStoreResult.h>

NS_ASSUME_NONNULL_BEGIN

@class NSEntityDescription;

/// A request that sets properties of every matching object directly in the store, without loading the objects.
API_AVAILABLE(macosx(10.10),ios(8.0))
@interface NSBatchUpdateRequest : NSPersistentStoreRequest {
}

/// Makes a request for objects of the named entity.
+ (instancetype)batchUpdateRequestWithEntityName:(NSString*)entityName;

/// Creates a request for objects of the named entity.
- (instancetype)initWithEntityName:(NSString *)entityName NS_DESIGNATED_INITIALIZER;
/// Creates a request for objects of an entity.
- (instancetype)initWithEntity:(NSEntityDescription *)entity NS_DESIGNATED_INITIALIZER;

/// The name of the entity whose objects are updated.
@property (copy, readonly) NSString* entityName;
/// The entity whose objects are updated.
@property (strong, readonly) NSEntityDescription *entity;
/// Limits the update to objects that match, or all objects when nil.
@property (nullable, strong) NSPredicate *predicate;

/// Whether objects of subentities are updated too.
@property BOOL includesSubentities;

/// What the request reports back.
@property NSBatchUpdateRequestResultType resultType;

/// New values, or expressions computing them, by property name or description.
@property (nullable, copy) NSDictionary *propertiesToUpdate;

@end

NS_ASSUME_NONNULL_END
