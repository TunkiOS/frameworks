#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSSet.h>
#import <Foundation/NSDate.h>
#import <Foundation/NSLock.h>
#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class NSError;
@class NSFetchRequest;
@class NSPersistentStoreRequest;
@class NSPersistentStoreResult;
@class NSManagedObject;
@class NSManagedObjectID;
@class NSPersistentStore;
@class NSPersistentStoreCoordinator;
@class NSPropertyDescription;
@class NSQueryGenerationToken;
@class NSUndoManager;
@class NSNotification;

/// Posted by a context just before it saves.
COREDATA_EXTERN NSString * const NSManagedObjectContextWillSaveNotification API_AVAILABLE(macosx(10.5),ios(3.0));
/// Posted by a context after it saved, with the inserted, updated and deleted objects in the user info.
COREDATA_EXTERN NSString * const NSManagedObjectContextDidSaveNotification API_AVAILABLE(macosx(10.4),ios(3.0));

/// Posted by a context when the objects it tracks change, at the end of an event or when changes are processed.
COREDATA_EXTERN NSString * const NSManagedObjectContextObjectsDidChangeNotification API_AVAILABLE(macosx(10.4),ios(3.0));

/// Posted by a context after it saved, with the identifiers of the changed objects in the user info.
COREDATA_EXTERN NSString * const NSManagedObjectContextDidSaveObjectIDsNotification API_AVAILABLE(macosx(10.12.4),ios(10.3),tvos(10.2),watchos(3.2));
/// Posted by a context after it merged changes, with the identifiers of the affected objects in the user info.
COREDATA_EXTERN NSString * const NSManagedObjectContextDidMergeChangesObjectIDsNotification API_AVAILABLE(macosx(10.12.4),ios(10.3),tvos(10.2),watchos(3.2));

/// User info key for the set of inserted objects.
COREDATA_EXTERN NSString * const NSInsertedObjectsKey API_AVAILABLE(macosx(10.4),ios(3.0));
/// User info key for the set of updated objects.
COREDATA_EXTERN NSString * const NSUpdatedObjectsKey API_AVAILABLE(macosx(10.4),ios(3.0));
/// User info key for the set of deleted objects.
COREDATA_EXTERN NSString * const NSDeletedObjectsKey API_AVAILABLE(macosx(10.4),ios(3.0));

/// User info key for the set of refreshed objects.
COREDATA_EXTERN NSString * const NSRefreshedObjectsKey API_AVAILABLE(macosx(10.5),ios(3.0));
/// User info key for the set of invalidated objects.
COREDATA_EXTERN NSString * const NSInvalidatedObjectsKey API_AVAILABLE(macosx(10.5),ios(3.0));

/// User info key for the query generation token of the save.
COREDATA_EXTERN NSString * const NSManagedObjectContextQueryGenerationKey API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));

/// User info key present when every object of the context was invalidated.
COREDATA_EXTERN NSString * const NSInvalidatedAllObjectsKey API_AVAILABLE(macosx(10.5),ios(3.0));

/// User info key for the identifiers of inserted objects.
COREDATA_EXTERN NSString * const NSInsertedObjectIDsKey API_AVAILABLE(macosx(10.12.4),ios(10.3),tvos(10.2),watchos(3.2));
/// User info key for the identifiers of updated objects.
COREDATA_EXTERN NSString * const NSUpdatedObjectIDsKey API_AVAILABLE(macosx(10.12.4),ios(10.3),tvos(10.2),watchos(3.2));
/// User info key for the identifiers of deleted objects.
COREDATA_EXTERN NSString * const NSDeletedObjectIDsKey API_AVAILABLE(macosx(10.12.4),ios(10.3),tvos(10.2),watchos(3.2));

/// User info key for the identifiers of refreshed objects.
COREDATA_EXTERN NSString * const NSRefreshedObjectIDsKey API_AVAILABLE(macosx(10.12.4),ios(10.3),tvos(10.2),watchos(3.2));
/// User info key for the identifiers of invalidated objects.
COREDATA_EXTERN NSString * const NSInvalidatedObjectIDsKey API_AVAILABLE(macosx(10.12.4),ios(10.3),tvos(10.2),watchos(3.2));

/// A merge policy that fails a save when it finds a conflict.
COREDATA_EXTERN id NSErrorMergePolicy API_AVAILABLE(macosx(10.4),ios(3.0));

/// A merge policy that keeps the store's value for each conflicting property.
COREDATA_EXTERN id NSMergeByPropertyStoreTrumpMergePolicy API_AVAILABLE(macosx(10.4),ios(3.0));

/// A merge policy that keeps the in-memory value for each conflicting property.
COREDATA_EXTERN id NSMergeByPropertyObjectTrumpMergePolicy API_AVAILABLE(macosx(10.4),ios(3.0));

/// A merge policy that writes the in-memory objects over the store's whole.
COREDATA_EXTERN id NSOverwriteMergePolicy API_AVAILABLE(macosx(10.4),ios(3.0));

/// A merge policy that drops the in-memory changes of conflicting objects.
COREDATA_EXTERN id NSRollbackMergePolicy API_AVAILABLE(macosx(10.4),ios(3.0));

/// How a context confines its work to threads or queues.
typedef NS_ENUM(NSUInteger, NSManagedObjectContextConcurrencyType) {
    /// The context is used only from the thread that made it.
    NSConfinementConcurrencyType API_DEPRECATED( "Choose a queue-based concurrency type", macosx(10.4,10.11), ios(3.0,9.0)) = 0x00,
    /// The context owns a private serial queue for its work.
    NSPrivateQueueConcurrencyType		= 0x01,
    /// The context does its work on the main queue.
    NSMainQueueConcurrencyType			= 0x02
} API_AVAILABLE(macosx(10.7), ios(5.0));

/// A scratch space of managed objects: it tracks their changes and saves them to its coordinator or parent context.
API_AVAILABLE(macosx(10.4),ios(3.0))
NS_SWIFT_NONISOLATED NS_SWIFT_SENDABLE
#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)
@interface NSManagedObjectContext : NSObject <NSCoding, NSLocking> {
}
#else
@interface NSManagedObjectContext : NSObject <NSCoding> {
}
#endif

/// Makes a confined context.
+ (instancetype)new API_DEPRECATED( "Create the context with -initWithConcurrencyType:", macosx(10.4,10.11), ios(3.0,9.0));
/// Makes a confined context.
- (instancetype)init API_DEPRECATED( "Create the context with -initWithConcurrencyType:", macosx(10.4,10.11), ios(3.0,9.0));
/// Makes a context with the given concurrency type.
- (instancetype)initWithConcurrencyType:(NSManagedObjectContextConcurrencyType)ct NS_DESIGNATED_INITIALIZER  API_AVAILABLE(macosx(10.7),ios(5.0));

/// Schedules the block on the context's queue and returns at once.
- (void)performBlock:(void (^NS_SWIFT_SENDABLE)(void))block API_AVAILABLE(macosx(10.7),ios(5.0));

/// Runs the block on the context's queue and returns when it has finished.
- (void)performBlockAndWait:(void (NS_NOESCAPE NS_SWIFT_SENDABLE^)(void))block NS_SWIFT_NAME(performAndWait(_:)) API_AVAILABLE(macosx(10.7),ios(5.0));

/// The coordinator the context reads from and saves to.
@property (nullable, strong) NSPersistentStoreCoordinator *persistentStoreCoordinator;

/// The context this one saves into, instead of a coordinator.
@property (nullable, strong) NSManagedObjectContext *parentContext API_AVAILABLE(macosx(10.7),ios(5.0));

/// A name for the context, for debugging.
@property (nullable, copy) NSString *name API_AVAILABLE(macosx(10.10),ios(8.0));

/// The undo manager that records the context's changes, if any.
@property (nullable, nonatomic, strong) NSUndoManager *undoManager;

/// Whether the context has unsaved changes.
@property (nonatomic, readonly) BOOL hasChanges;
/// A dictionary for the app's own values kept with the context.
@property (nonatomic, readonly, strong) NSMutableDictionary *userInfo API_AVAILABLE(macosx(10.7),ios(5.0));
/// The concurrency type the context was made with.
@property (readonly) NSManagedObjectContextConcurrencyType concurrencyType API_AVAILABLE(macosx(10.7),ios(5.0));

/// The object with the identifier if the context already holds it, otherwise nil.
- (nullable __kindof NSManagedObject *)objectRegisteredForID:(NSManagedObjectID *)objectID NS_SWIFT_NAME(registeredObject(for:));

/// The object with the identifier, as a fault if it is not loaded yet.
- (__kindof NSManagedObject *)objectWithID:(NSManagedObjectID *)objectID;

/// The object with the identifier, loaded from the store if needed, or nil with an error when it does not exist.
- (nullable __kindof NSManagedObject*)existingObjectWithID:(NSManagedObjectID*)objectID error:(NSError**)error API_AVAILABLE(macosx(10.6),ios(3.0));

/// Runs the fetch request and returns its results, or nil with an error.
- (nullable NSArray *)executeFetchRequest:(NSFetchRequest *)request error:(NSError **)error NS_REFINED_FOR_SWIFT;

/// Runs a store request, such as a batch update or an asynchronous fetch, and returns its result.
- (nullable __kindof NSPersistentStoreResult *)executeRequest:(NSPersistentStoreRequest*)request error:(NSError **)error API_AVAILABLE(macosx(10.10),ios(8.0));

/// Adds the object to the context, to be saved at the next save.
- (void)insertObject:(NSManagedObject *)object;
/// Marks the object to be deleted at the next save.
- (void)deleteObject:(NSManagedObject *)object;

/// Reloads the object's values from the store; with flag set, its unsaved changes are applied again on top.
- (void)refreshObject:(NSManagedObject *)object mergeChanges:(BOOL)flag NS_SWIFT_NAME(refresh(_:mergeChanges:));

/// Makes the next save check the object for conflicts with the store.
- (void)detectConflictsForObject:(NSManagedObject *)object;

/// Receives key-value observing changes of objects the context watches.
- (void)observeValueForKeyPath:(nullable NSString *)keyPath ofObject:(nullable id)object change:(nullable NSDictionary<NSString *, id> *)change context:(nullable void *)context;

/// Applies pending changes to the object graph and posts change notifications now.
- (void)processPendingChanges;

/// Chooses the store a newly inserted object is saved to.
- (void)assignObject:(id)object toPersistentStore:(NSPersistentStore *)store;

/// The objects inserted since the last save.
@property (nonatomic, readonly, strong) NSSet<__kindof NSManagedObject *> *insertedObjects;
/// The objects changed since the last save.
@property (nonatomic, readonly, strong) NSSet<__kindof NSManagedObject *> *updatedObjects;
/// The objects deleted since the last save.
@property (nonatomic, readonly, strong) NSSet<__kindof NSManagedObject *> *deletedObjects;
/// Every object the context holds.
@property (nonatomic, readonly, strong) NSSet<__kindof NSManagedObject *> *registeredObjects;

/// Undoes the last change through the context's undo manager.
- (void)undo;
/// Redoes the last undone change through the context's undo manager.
- (void)redo;
/// Forgets every object the context holds.
- (void)reset;
/// Discards the unsaved changes.
- (void)rollback;
/// Saves the unsaved changes to the parent context or the stores; returns NO with an error on failure.
- (BOOL)save:(NSError **)error;

/// Turns every unchanged object back into a fault and reloads changed ones.
- (void)refreshAllObjects API_AVAILABLE(macosx(10.11),ios(8.3));

#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)
/// Locks the context for use on the current thread.
- (void)lock API_DEPRECATED( "Use a queue-based context with -performBlockAndWait:", macosx(10.4,10.10), ios(3.0,8.0));
/// Unlocks the context.
- (void)unlock API_DEPRECATED( "Use a queue-based context with -performBlockAndWait:", macosx(10.4,10.10), ios(3.0,8.0));
/// Locks the context if it is free; returns whether it did.
- (BOOL)tryLock API_DEPRECATED( "Use a queue-based context with -performBlock:", macosx(10.4,10.10), ios(3.0,8.0));
#endif

/// Whether delete rules are applied at the end of each event rather than at save.
@property (nonatomic) BOOL propagatesDeletesAtEndOfEvent;

/// Whether the context keeps strong references to every object it holds.
@property (nonatomic) BOOL retainsRegisteredObjects;

/// Whether faults for objects deleted from the store are treated as deleted instead of raising.
@property BOOL shouldDeleteInaccessibleFaults API_AVAILABLE(macosx(10.11),ios(9.0));

/// Decides whether a fault for an object missing from the store is handled by the context; subclasses may override.
- (BOOL)shouldHandleInaccessibleFault:(NSManagedObject*)fault forObjectID:(NSManagedObjectID*)oid triggeredByProperty:(nullable NSPropertyDescription*)property API_AVAILABLE(macosx(10.11),ios(9.0));

/// How old cached store values may be before fetching an object reloads them.
@property () NSTimeInterval stalenessInterval;

/// How conflicts with the store are resolved at save.
@property (strong) id mergePolicy;

/// Gives permanent identifiers to objects that have temporary ones.
- (BOOL)obtainPermanentIDsForObjects:(NSArray<NSManagedObject *> *)objects error:(NSError **)error API_AVAILABLE(macosx(10.5),ios(3.0));

/// Brings the changes of another context's save notification into this context.
- (void)mergeChangesFromContextDidSaveNotification:(NSNotification *)notification API_AVAILABLE(macosx(10.5),ios(3.0));

/// Brings changes described by a dictionary of object identifiers or URIs into the given contexts.
+ (void)mergeChangesFromRemoteContextSave:(NSDictionary*)changeNotificationData intoContexts:(NSArray<NSManagedObjectContext*> *)contexts API_AVAILABLE(macosx(10.11),ios(9.0));

/// The query generation the context is pinned to, or nil when it is not pinned.
@property (nullable, nonatomic, strong, readonly) NSQueryGenerationToken *queryGenerationToken API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));

/// Pins the context to a query generation, or unpins it with nil.
- (BOOL)setQueryGenerationFromToken:(nullable NSQueryGenerationToken *)generation error:(NSError **)error API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));

/// Whether changes saved by the parent are merged into this context automatically.
@property (nonatomic) BOOL automaticallyMergesChangesFromParent API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));

/// The author recorded in persistent history for the context's saves.
@property (nullable, copy) NSString *transactionAuthor API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0));

@end

// Counting is declared apart from the class's main interface because it reports failure through
// its error argument while returning a count, which a Swift implementation cannot express. The
// method belongs to the same class and has the same selector and types.
/// Counting the matches of a fetch request.
@interface NSManagedObjectContext (NSFetchCounting)

/// The number of objects the fetch request would return.
- (NSUInteger) countForFetchRequest: (NSFetchRequest *)request error: (NSError **)error API_AVAILABLE(macosx(10.5),ios(3.0)) __attribute__((swift_error(nonnull_error)));

@end

NS_ASSUME_NONNULL_END
