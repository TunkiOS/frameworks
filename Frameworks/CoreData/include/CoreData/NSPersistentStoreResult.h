#pragma once
#import <Foundation/NSArray.h>
#import <CoreData/NSFetchRequest.h>

NS_ASSUME_NONNULL_BEGIN

@class NSError;
@class NSProgress;
@class NSManagedObjectContext;
@class NSFetchRequest;
@class NSPersistentStoreAsynchronousResult;
@class NSAsynchronousFetchResult;
@class NSAsynchronousFetchRequest;

/// What a batch insert reports back.
typedef NS_ENUM(NSUInteger, NSBatchInsertRequestResultType) {
    /// Only whether the insert succeeded.
    NSBatchInsertRequestResultTypeStatusOnly = 0x0,
    /// The identifiers of the inserted objects.
    NSBatchInsertRequestResultTypeObjectIDs = 0x1,
    /// How many objects were inserted.
    NSBatchInsertRequestResultTypeCount = 0x2
} API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));

/// What a batch update reports back.
typedef NS_ENUM(NSUInteger, NSBatchUpdateRequestResultType) {
    /// Only whether the update succeeded.
    NSStatusOnlyResultType = 0x0,
    /// The identifiers of the updated objects.
    NSUpdatedObjectIDsResultType = 0x1,
    /// How many objects were updated.
    NSUpdatedObjectsCountResultType = 0x2
} API_AVAILABLE(macosx(10.10), ios(8.0));

/// What a batch delete reports back.
typedef NS_ENUM(NSUInteger, NSBatchDeleteRequestResultType) {
    /// Only whether the delete succeeded.
    NSBatchDeleteResultTypeStatusOnly = 0x0,
    /// The identifiers of the deleted objects.
    NSBatchDeleteResultTypeObjectIDs = 0x1,
    /// How many objects were deleted.
    NSBatchDeleteResultTypeCount = 0x2,
} API_AVAILABLE(macosx(10.11), ios(9.0));

/// What a history request reports back.
typedef NS_ENUM(NSInteger, NSPersistentHistoryResultType) {
    /// Only whether the request succeeded.
    NSPersistentHistoryResultTypeStatusOnly = 0x0,
    /// The identifiers of the history objects.
    NSPersistentHistoryResultTypeObjectIDs = 0x1,
    /// How many history entries matched.
    NSPersistentHistoryResultTypeCount = 0x2,
    /// The transactions, without their changes.
    NSPersistentHistoryResultTypeTransactionsOnly = 0x3,
    /// The changes, without their transactions.
    NSPersistentHistoryResultTypeChangesOnly = 0x4,
    /// The transactions with their changes.
    NSPersistentHistoryResultTypeTransactionsAndChanges = 0x5,
} API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0));

/// Abstract base of what a store request returns.
API_AVAILABLE(macosx(10.10),ios(8.0))
@interface NSPersistentStoreResult : NSObject

@end

/// The result of a request that runs in the background, with progress and cancellation.
API_AVAILABLE(macosx(10.10),ios(8.0))
@interface NSPersistentStoreAsynchronousResult : NSPersistentStoreResult {
}

/// The context the request was run for.
@property (strong, readonly) NSManagedObjectContext* managedObjectContext;
/// The error the request ended with, if any.
@property (nullable, strong, readonly) NSError* operationError;
/// The request's progress, if it reports any.
@property (nullable, strong, readonly) NSProgress* progress;

/// Stops the request if it has not finished.
- (void)cancel;

@end

/// The result of a background fetch.
API_AVAILABLE(macosx(10.10),ios(8.0))
@interface NSAsynchronousFetchResult<ResultType:id<NSFetchRequestResult>> : NSPersistentStoreAsynchronousResult {
}

/// The request that produced the result.
@property (strong, readonly) NSAsynchronousFetchRequest<ResultType> * fetchRequest;
/// The fetched objects, or nil if the fetch failed or was cancelled.
@property (nullable, strong, readonly) NSArray<ResultType> * finalResult;

@end

/// The result of a batch insert.
API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0))
@interface NSBatchInsertResult : NSPersistentStoreResult {
}

/// The value the result type asked for: a status, identifiers or a count.
@property (nullable, strong, readonly) id result;
/// The kind of value in the result.
@property (readonly) NSBatchInsertRequestResultType resultType;

@end

/// The result of a batch update.
API_AVAILABLE(macosx(10.10),ios(8.0))
@interface NSBatchUpdateResult : NSPersistentStoreResult {
}

/// The value the result type asked for: a status, identifiers or a count.
@property (nullable, strong, readonly) id result;
/// The kind of value in the result.
@property (readonly) NSBatchUpdateRequestResultType resultType;

@end

/// The result of a batch delete.
API_AVAILABLE(macosx(10.11),ios(9.0))
@interface NSBatchDeleteResult : NSPersistentStoreResult {
}

/// The value the result type asked for: a status, identifiers or a count.
@property (nullable, strong, readonly) id result;
/// The kind of value in the result.
@property (readonly) NSBatchDeleteRequestResultType resultType;

@end

/// The result of a history request.
API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0))
@interface NSPersistentHistoryResult : NSPersistentStoreResult {
}

/// The value the result type asked for.
@property (nullable, strong, readonly) id result;
/// The kind of value in the result.
@property (readonly) NSPersistentHistoryResultType resultType;

@end

/// What a CloudKit event request reports back.
typedef NS_ENUM(NSInteger, NSPersistentCloudKitContainerEventResultType) {
    /// The matching events.
    NSPersistentCloudKitContainerEventResultTypeEvents = 0,
    /// How many events matched.
    NSPersistentCloudKitContainerEventResultTypeCountEvents
} API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0)) NS_SWIFT_NAME(NSPersistentCloudKitContainerEventResult.ResultType);

/// The result of a CloudKit event request.
API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0))
@interface NSPersistentCloudKitContainerEventResult : NSPersistentStoreResult

/// The events or their count, as the result type asked.
@property (nullable, strong, readonly) id result;
/// The kind of value in the result.
@property (readonly) NSPersistentCloudKitContainerEventResultType resultType;

/// Not available: results come from executing a request.
- (instancetype)init NS_UNAVAILABLE;
/// Not available: results come from executing a request.
+ (instancetype)new NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
