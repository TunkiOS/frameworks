#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSSet.h>
#import <Foundation/NSKeyValueObserving.h>

#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class NSEntityDescription;
@class NSError;
@class NSManagedObjectContext;
@class NSManagedObjectID;
@class NSFetchRequest;

/// The events after which an object is told that its values were reloaded from a snapshot.
typedef NS_OPTIONS(NSUInteger, NSSnapshotEventType) {
    /// Undoing an insertion.
    NSSnapshotEventUndoInsertion = 1 << 1,
    /// Undoing a deletion.
    NSSnapshotEventUndoDeletion = 1 << 2,
    /// Undoing an update.
    NSSnapshotEventUndoUpdate = 1 << 3,
    /// Rolling back the context.
    NSSnapshotEventRollback = 1 << 4,
    /// Refreshing the object.
    NSSnapshotEventRefresh = 1 << 5,
    /// Resolving a conflict with a merge policy.
    NSSnapshotEventMergePolicy = 1 << 6
};

/// The base class of the objects a managed object context tracks and saves; its properties are described by an entity.
API_AVAILABLE(macosx(10.4),ios(3.0)) NS_REQUIRES_PROPERTY_DEFINITIONS

NS_SWIFT_NONISOLATED NS_SWIFT_NONSENDABLE
@interface NSManagedObject : NSObject {
}

/// Whether changes to properties the model does not describe leave the context unchanged; YES unless a subclass says otherwise.
@property(class, readonly) BOOL contextShouldIgnoreUnmodeledPropertyChanges API_AVAILABLE(macosx(10.6),ios(3.0));

/// The entity this class is the managed object class of, looked up in the loaded models.
+ (NSEntityDescription*)entity API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));

#ifndef __swift__
/// A new fetch request for this class's entity.
+ (NSFetchRequest*)fetchRequest API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0)) NS_REFINED_FOR_SWIFT;
#endif

/// Makes an object of the entity and, when a context is given, inserts it there.
- (__kindof NSManagedObject*)initWithEntity:(NSEntityDescription *)entity insertIntoManagedObjectContext:(nullable NSManagedObjectContext *)context NS_DESIGNATED_INITIALIZER;

/// Makes an object of this class's entity and inserts it into the context.
-(instancetype)initWithContext:(NSManagedObjectContext*)moc API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));

/// The context the object belongs to, or nil once it is removed from one.
@property (nullable, nonatomic, readonly, assign) NSManagedObjectContext *managedObjectContext;
/// The entity that describes the object.
@property (nonatomic, readonly, strong) NSEntityDescription *entity;
/// The identifier of the object.
@property (nonatomic, readonly, strong) NSManagedObjectID *objectID;

/// Whether the object was inserted and not yet saved.
@property (nonatomic, getter=isInserted, readonly) BOOL inserted;
/// Whether the object has unsaved changes.
@property (nonatomic, getter=isUpdated, readonly) BOOL updated;
/// Whether the object will be deleted at the next save.
@property (nonatomic, getter=isDeleted, readonly) BOOL deleted;

/// Whether the object was inserted, deleted or changed since the last save.
@property (nonatomic, readonly) BOOL hasChanges API_AVAILABLE(macosx(10.7),ios(5.0));

/// Whether a persistent property's value differs from the last saved one.
@property (nonatomic, readonly) BOOL hasPersistentChangedValues API_AVAILABLE(macosx(10.9),ios(7.0));

/// Whether the object's values have not been loaded yet.
@property (nonatomic, getter=isFault, readonly) BOOL fault;

/// Whether the named relationship's destination has not been loaded yet.
- (BOOL)hasFaultForRelationshipNamed:(NSString *)key API_AVAILABLE(macosx(10.5),ios(3.0));

/// The identifiers of the named relationship's destinations, read without loading them.
- (NSArray<NSManagedObjectID *> *)objectIDsForRelationshipNamed:(NSString *)key API_AVAILABLE(macosx(10.11),ios(8.3));

/// The object's loading state: 0 when its values are fully available.
@property (nonatomic, readonly) NSUInteger faultingState API_AVAILABLE(macosx(10.5),ios(3.0));

/// Announces a read of the property, loading the object if it is a fault.
- (void)willAccessValueForKey:(nullable NSString *)key;
/// Marks the end of a read announced with willAccessValueForKey:.
- (void)didAccessValueForKey:(nullable NSString *)key;

/// Announces a change of the property to observers and the context.
- (void)willChangeValueForKey:(NSString *)key;
/// Marks the end of a change announced with willChangeValueForKey:.
- (void)didChangeValueForKey:(NSString *)key;
/// Announces a change to a to-many property's set of objects.
- (void)willChangeValueForKey:(NSString *)inKey withSetMutation:(NSKeyValueSetMutationKind)inMutationKind usingObjects:(NSSet *)inObjects;
/// Marks the end of a set change announced with willChangeValueForKey:withSetMutation:usingObjects:.
- (void)didChangeValueForKey:(NSString *)inKey withSetMutation:(NSKeyValueSetMutationKind)inMutationKind usingObjects:(NSSet *)inObjects;

/// Called after the object's values were loaded from a store.
- (void)awakeFromFetch;

/// Called once, when the object is first inserted into a context.
- (void)awakeFromInsert;

/// Called after the object's values were restored by one of the given events.
- (void)awakeFromSnapshotEvents:(NSSnapshotEventType)flags API_AVAILABLE(macosx(10.6),ios(3.0));

/// Called before the object is deleted, so it can clean up related state.
- (void)prepareForDeletion API_AVAILABLE(macosx(10.6),ios(3.0));

/// Called before the object's changes are saved.
- (void)willSave;

/// Called after the object's changes were saved.
- (void)didSave;

/// Called before the object's values are discarded and it becomes a fault.
- (void)willTurnIntoFault API_AVAILABLE(macosx(10.5),ios(3.0));

/// Called after the object became a fault.
- (void)didTurnIntoFault;

/// The value of the property, with access notifications.
- (nullable id)valueForKey:(NSString *)key;

/// Sets the value of the property, with change notifications.
- (void)setValue:(nullable id)value forKey:(NSString *)key;

/// The stored value of the property, without notifications.
- (nullable id)primitiveValueForKey:(NSString *)key;
/// Sets the stored value of the property, without notifications.
- (void)setPrimitiveValue:(nullable id)value forKey:(NSString *)key;

/// The last saved values of the given properties, or of all of them when keys is nil.
- (NSDictionary<NSString *, id> *)committedValuesForKeys:(nullable NSArray<NSString *> *)keys;

/// The properties changed since the last save, with their new values.
- (NSDictionary<NSString *, id> *)changedValues;

/// The properties changed since the last change notification or save, with their new values.
- (NSDictionary<NSString *, id> *)changedValuesForCurrentEvent API_AVAILABLE(macosx(10.7),ios(5.0));

/// Checks a proposed value for the property against the model's rules, possibly replacing it.
- (BOOL)validateValue:(id _Nullable * _Nonnull)value forKey:(NSString *)key error:(NSError **)error;
/// Checks that the object may be deleted.
- (BOOL)validateForDelete:(NSError **)error;
/// Checks that the object may be inserted.
- (BOOL)validateForInsert:(NSError **)error;
/// Checks that the object's changes may be saved.
- (BOOL)validateForUpdate:(NSError **)error;

#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
/// Stores the key-value observing bookkeeping for the object.
- (void)setObservationInfo:(nullable void*)inObservationInfo;
/// The key-value observing bookkeeping stored for the object.
- (nullable void*)observationInfo;
#endif

@end

NS_ASSUME_NONNULL_END
