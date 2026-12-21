#pragma once
#import <Foundation/NSDictionary.h>
#import <Foundation/NSData.h>
#import <Foundation/NSSet.h>

NS_ASSUME_NONNULL_BEGIN

@class NSPersistentHistoryTransaction;
@class NSManagedObjectID;
@class NSPropertyDescription;
@class NSEntityDescription;
@class NSFetchRequest;
@class NSManagedObjectContext;

/// What happened to an object in a recorded change.
typedef NS_ENUM (NSInteger, NSPersistentHistoryChangeType) {
    /// The object was added.
    NSPersistentHistoryChangeTypeInsert,
    /// The object's values were changed.
    NSPersistentHistoryChangeTypeUpdate,
    /// The object was removed.
    NSPersistentHistoryChangeTypeDelete,
} API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0));

/// One object's change, as recorded in a store's persistent history.
API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0))
@interface NSPersistentHistoryChange : NSObject <NSCopying>

/// The entity that describes history changes in the context's store, or nil when the store keeps no history.
+ (nullable NSEntityDescription *)entityDescriptionWithContext:(NSManagedObjectContext *)context API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));

/// The entity that describes history changes.
@property (class,nullable,readonly) NSEntityDescription *entityDescription API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));
/// A fetch request over history changes, for narrowing a history request.
@property (class,nullable,readonly) NSFetchRequest *fetchRequest API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));

/// The change's number in the store's history.
@property (readonly) int64_t changeID;
/// The identifier of the object that changed.
@property (readonly,copy) NSManagedObjectID *changedObjectID;
/// Whether the object was inserted, updated or deleted.
@property (readonly) NSPersistentHistoryChangeType changeType;
/// Values kept from a deleted object, or nil.
@property (nullable,readonly,copy) NSDictionary *tombstone;
/// The transaction the change belongs to.
@property (nullable,readonly,strong) NSPersistentHistoryTransaction *transaction;
/// The properties an update changed, or nil for other changes.
@property (nullable,readonly,copy) NSSet<NSPropertyDescription *> *updatedProperties;

@end

NS_ASSUME_NONNULL_END
