#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSSet.h>
#import <Foundation/NSError.h>
#import <Foundation/NSIndexPath.h>
#import <Foundation/NSOrderedCollectionDifference.h>
#import <CoreData/NSManagedObjectContext.h>
#import <CoreData/NSManagedObject.h>
#import <CoreData/NSFetchRequest.h>

NS_ASSUME_NONNULL_BEGIN

@protocol NSFetchedResultsControllerDelegate;
@protocol NSFetchedResultsSectionInfo;

@class NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>;

/// Keeps the results of a fetch request up to date as the context changes, split into sections, for table and collection views.
API_AVAILABLE(macosx(10.12),ios(3.0))
@interface NSFetchedResultsController<ResultType:id<NSFetchRequestResult>> : NSObject

/// Makes a controller for the request in the context, grouping results by the key path's value and caching sections under the name.
- (instancetype)initWithFetchRequest:(NSFetchRequest<ResultType> *)fetchRequest managedObjectContext: (NSManagedObjectContext *)context sectionNameKeyPath:(nullable NSString *)sectionNameKeyPath cacheName:(nullable NSString *)name;

/// Runs the fetch and starts tracking changes; returns NO with an error on failure.
- (BOOL)performFetch:(NSError **)error;

/// The request whose results the controller holds.
@property(nonatomic,readonly) NSFetchRequest<ResultType> *fetchRequest;

/// The context the request runs in.
@property (nonatomic,readonly) NSManagedObjectContext *managedObjectContext;

/// The key path whose value names each result's section.
@property (nonatomic,nullable, readonly) NSString *sectionNameKeyPath;

/// The name under which section information is cached, or nil for no cache.
@property (nonatomic,nullable, readonly) NSString *cacheName;

/// The object told when the results change.
@property(nullable, nonatomic, assign) id< NSFetchedResultsControllerDelegate > delegate;

/// Removes the named section cache, or every cache when name is nil.
+ (void)deleteCacheWithName:(nullable NSString *)name;

/// The current results, or nil before the first fetch.
@property  (nullable, nonatomic, readonly) NSArray<ResultType> *fetchedObjects;

/// The result at a section and row.
- (ResultType)objectAtIndexPath:(NSIndexPath *)indexPath;

/// The section and row of a result, or nil when it is not among the results.
-(nullable NSIndexPath *)indexPathForObject:(ResultType)object;

/// The index title for a section name; by default its capitalized first letter.
- (nullable NSString *)sectionIndexTitleForSectionName:(NSString *)sectionName;

/// The index titles of all sections.
@property (nonatomic, readonly) NSArray<NSString *> *sectionIndexTitles;

/// The sections of the results.
@property (nullable, nonatomic, readonly) NSArray<id<NSFetchedResultsSectionInfo>> *sections;

/// The section that an index title at a position of the index stands for.
- (NSInteger)sectionForSectionIndexTitle:(NSString *)title atIndex:(NSInteger)sectionIndex;

@end

/// What a fetched results controller reports about one section.
@protocol NSFetchedResultsSectionInfo

/// The section's name.
@property (nonatomic, readonly) NSString *name;

/// The section's index title.
@property(nullable, nonatomic, readonly) NSString *indexTitle;

/// How many results the section holds.
@property (nonatomic, readonly) NSUInteger numberOfObjects;

/// The section's results.
@property (nullable, nonatomic, readonly) NSArray *objects;

@end

/// The kinds of change a fetched results controller reports.
typedef NS_ENUM(NSUInteger, NSFetchedResultsChangeType) {
    /// An item was added.
    NSFetchedResultsChangeInsert = 1,
    /// An item was removed.
    NSFetchedResultsChangeDelete = 2,
    /// An item changed position.
    NSFetchedResultsChangeMove = 3,
    /// An item's values changed.
    NSFetchedResultsChangeUpdate = 4
} API_AVAILABLE(macosx(10.12), ios(3.0));

/// Methods a fetched results controller calls on its delegate as its results change.
@protocol NSFetchedResultsControllerDelegate <NSObject>
@optional

#pragma mark - Snapshots

/// Reports the new results as a diffable data source snapshot.
- (void)controller:(NSFetchedResultsController *)controller didChangeContentWithSnapshot:(NSDiffableDataSourceSnapshot<NSString *, NSManagedObjectID *> *)snapshot API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));

#pragma mark - Differences

/// Reports the change of the results as an ordered difference of object identifiers.
- (void)controller:(NSFetchedResultsController *)controller didChangeContentWithDifference:(NSOrderedCollectionDifference<NSManagedObjectID *> *)diff API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));

#pragma mark - Individual changes

@optional
/// Reports that a result was inserted, deleted, moved or updated.
- (void)controller:(NSFetchedResultsController *)controller didChangeObject:(id)anObject atIndexPath:(nullable NSIndexPath *)indexPath forChangeType:(NSFetchedResultsChangeType)type newIndexPath:(nullable NSIndexPath *)newIndexPath;

@optional
/// Reports that a section was inserted or deleted.
- (void)controller:(NSFetchedResultsController *)controller didChangeSection:(id <NSFetchedResultsSectionInfo>)sectionInfo atIndex:(NSUInteger)sectionIndex forChangeType:(NSFetchedResultsChangeType)type NS_SWIFT_NAME(controller(_:didChange:atSectionIndex:for:));

@optional
/// Reports that a batch of changes is about to be reported.
- (void)controllerWillChangeContent:(NSFetchedResultsController *)controller;

@optional
/// Reports that a batch of changes has been reported.
- (void)controllerDidChangeContent:(NSFetchedResultsController *)controller;

@optional
/// Supplies the index title for a section name, in place of the default.
- (nullable NSString *)controller:(NSFetchedResultsController *)controller sectionIndexTitleForSectionName:(NSString *)sectionName API_AVAILABLE(macosx(10.12),ios(4.0));

@end

NS_ASSUME_NONNULL_END
