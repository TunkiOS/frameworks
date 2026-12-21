#pragma once
#import <Foundation/NSArray.h>
#import <CoreData/NSPersistentStoreRequest.h>
#import <CoreData/NSManagedObject.h>
#import <CoreData/NSManagedObjectID.h>

NS_ASSUME_NONNULL_BEGIN

@class NSEntityDescription;
@class NSManagedObjectModel;
@class NSPredicate;
@class NSPersistentStore;
@class NSSortDescriptor;

/// What a fetch request returns for each match.
typedef NS_OPTIONS(NSUInteger, NSFetchRequestResultType) {
    /// Managed objects.
    NSManagedObjectResultType NS_SWIFT_NAME(managedObjectResultType) = 0x00,
    /// The identifiers of the managed objects.
    NSManagedObjectIDResultType = 0x01,
    /// Dictionaries of the fetched property values.
    NSDictionaryResultType API_AVAILABLE(macosx(10.6), ios(3.0)) = 0x02,
    /// A single number: how many objects match.
    NSCountResultType API_AVAILABLE(macosx(10.6), ios(3.0)) = 0x04
};

/// The kinds of value a fetch request can return.
@protocol NSFetchRequestResult <NSObject>
@end

/// Numbers can be fetch results, as counts.
@interface NSNumber (NSFetchedResultSupport) <NSFetchRequestResult>
@end

/// Dictionaries can be fetch results, holding property values.
@interface NSDictionary (NSFetchedResultSupport) <NSFetchRequestResult>
@end

/// Managed objects can be fetch results.
@interface NSManagedObject (NSFetchedResultSupport) <NSFetchRequestResult>
@end

/// Managed object identifiers can be fetch results.
@interface NSManagedObjectID (NSFetchedResultSupport) <NSFetchRequestResult>
@end

/// A description of which objects to retrieve from persistent stores, and how.
API_AVAILABLE(macosx(10.4),ios(3.0))
@interface NSFetchRequest<__covariant ResultType:id<NSFetchRequestResult>> : NSPersistentStoreRequest <NSCoding, NSCopying> {
}

/// Makes a request for objects of the named entity.
+ (instancetype)fetchRequestWithEntityName:(NSString*)entityName API_AVAILABLE(macosx(10.7),ios(4.0));

/// Makes a request with no entity set.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a request for objects of the named entity.
- (instancetype)initWithEntityName:(NSString*)entityName API_AVAILABLE(macosx(10.7),ios(4.0));

/// Runs the request in the context of the current queue's managed object context, returning the results or nil with an error.
- (nullable NSArray<ResultType> *)execute:(NSError **)error  API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));

/// The entity whose objects are fetched.
@property (nullable, nonatomic, strong) NSEntityDescription *entity;
/// The name of the entity whose objects are fetched.
@property (nullable, nonatomic, readonly, strong) NSString *entityName API_AVAILABLE(macosx(10.7),ios(4.0));

/// The condition objects must meet to be returned.
@property (nullable, nonatomic, strong) NSPredicate *predicate;

/// The order of the results.
@property (nullable, nonatomic, strong) NSArray<NSSortDescriptor *> *sortDescriptors;

/// The most results to return; 0 means no limit.
@property (nonatomic) NSUInteger fetchLimit;

/// The stores to search; nil means every store of the coordinator.
@property (nullable, nonatomic, strong) NSArray<NSPersistentStore *> *affectedStores;

/// What kind of value is returned for each match.
@property (nonatomic) NSFetchRequestResultType resultType API_AVAILABLE(macosx(10.5),ios(3.0));

/// Whether objects of the entity's subentities match too.
@property (nonatomic) BOOL includesSubentities API_AVAILABLE(macosx(10.5),ios(3.0));

/// Whether property values are loaded with the objects.
@property (nonatomic) BOOL includesPropertyValues API_AVAILABLE(macosx(10.5),ios(3.0));

/// Whether returned objects start as faults rather than loaded.
@property (nonatomic) BOOL returnsObjectsAsFaults API_AVAILABLE(macosx(10.5),ios(3.0));

/// Relationship key paths whose destinations are loaded along with the results.
@property (nullable, nonatomic, copy) NSArray<NSString *> *relationshipKeyPathsForPrefetching API_AVAILABLE(macosx(10.5),ios(3.0));

/// Whether unsaved changes in the context are taken into account.
@property (nonatomic) BOOL includesPendingChanges API_AVAILABLE(macosx(10.6),ios(3.0));

/// Whether duplicate dictionary results are dropped.
@property (nonatomic) BOOL returnsDistinctResults API_AVAILABLE(macosx(10.6),ios(3.0));

/// The properties (descriptions or names) to fetch for dictionary results.
@property (nullable, nonatomic, copy) NSArray *propertiesToFetch API_AVAILABLE(macosx(10.6),ios(3.0));

/// How many matches to skip before the first returned result.
@property (nonatomic) NSUInteger fetchOffset API_AVAILABLE(macosx(10.6),ios(3.0));

/// How many objects are loaded at a time as results are accessed; 0 loads all at once.
@property (nonatomic) NSUInteger fetchBatchSize API_AVAILABLE(macosx(10.6),ios(3.0));

/// Whether objects already in the context are refreshed with the fetched values.
@property (nonatomic) BOOL shouldRefreshRefetchedObjects API_AVAILABLE(macosx(10.7),ios(5.0));

/// The properties to group dictionary results by.
@property (nullable, nonatomic, copy) NSArray *propertiesToGroupBy API_AVAILABLE(macosx(10.7),ios(5.0));

/// The condition grouped results must meet to be returned.
@property (nullable, nonatomic, strong) NSPredicate *havingPredicate API_AVAILABLE(macosx(10.7),ios(5.0));

@end

@class NSAsynchronousFetchResult<ResultType:id<NSFetchRequestResult>>;

/// A block called with the outcome of an asynchronous fetch.
typedef void (^NSPersistentStoreAsynchronousFetchResultCompletionBlock)(NSAsynchronousFetchResult *result);

/// A fetch that runs in the background and reports its results to a block.
API_AVAILABLE(macosx(10.10),ios(8.0))
@interface NSAsynchronousFetchRequest<ResultType:id<NSFetchRequestResult>> : NSPersistentStoreRequest {
}
/// The fetch request to run.
@property (strong, readonly) NSFetchRequest<ResultType> * fetchRequest;
/// The block called when the fetch finishes.
@property (nullable, strong, readonly) NSPersistentStoreAsynchronousFetchResultCompletionBlock completionBlock;
/// A guess at the number of results, used to report progress.
@property (nonatomic) NSInteger estimatedResultCount;

/// Makes an asynchronous request that runs `request` and calls `blk` with the result.
- (instancetype)initWithFetchRequest:(NSFetchRequest<ResultType> *)request completionBlock:(nullable void(^)(NSAsynchronousFetchResult<ResultType> *))blk;

@end

NS_ASSUME_NONNULL_END
