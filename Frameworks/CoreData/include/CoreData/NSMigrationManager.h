#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSError.h>

NS_ASSUME_NONNULL_BEGIN

@class NSEntityDescription;
@class NSEntityMapping;
@class NSManagedObjectContext;
@class NSManagedObject;
@class NSManagedObjectModel;
@class NSMappingModel;
@class NSMigrationContext;

/// Moves a store's data from one managed object model to another by running a mapping model.
API_AVAILABLE(macosx(10.5),ios(3.0))
@interface NSMigrationManager : NSObject {
}

/// Creates a manager that migrates from the source model to the destination model.
- (instancetype)initWithSourceModel:(NSManagedObjectModel *)sourceModel destinationModel:(NSManagedObjectModel *)destinationModel;

/// Reads the store at the source URL, applies the mapping model and writes the result to the destination URL; returns NO and sets the error on failure.
- (BOOL)migrateStoreFromURL:(NSURL *)sourceURL type:(NSString *)sStoreType options:(nullable NSDictionary *)sOptions withMappingModel:(nullable NSMappingModel *)mappings toDestinationURL:(NSURL *)dURL destinationType:(NSString *)dStoreType destinationOptions:(nullable NSDictionary *)dOptions error:(NSError **)error NS_SWIFT_NAME(migrateStore(from:sourceType:options:with:toDestinationURL:destinationType:destinationOptions:));

/// Whether a store type may supply its own manager to do the migration.
@property () BOOL usesStoreSpecificMigrationManager API_AVAILABLE(macosx(10.7),ios(5.0));

/// Drops the state of a migration so the manager can be used again.
- (void)reset;

/// The mapping model of the running migration.
@property (readonly, strong) NSMappingModel *mappingModel;
/// The model the data is migrated from.
@property (readonly, strong) NSManagedObjectModel *sourceModel;
/// The model the data is migrated to.
@property (readonly, strong) NSManagedObjectModel *destinationModel;

/// The context that holds the source objects.
@property (readonly, strong) NSManagedObjectContext *sourceContext;
/// The context that holds the destination objects.
@property (readonly, strong) NSManagedObjectContext *destinationContext;

/// The source model's entity that the mapping reads from.
- (nullable NSEntityDescription *)sourceEntityForEntityMapping:(NSEntityMapping *)mEntity;
/// The destination model's entity that the mapping writes to.
- (nullable NSEntityDescription *)destinationEntityForEntityMapping:(NSEntityMapping *)mEntity;

/// Records that a destination object was made from a source object under the mapping.
- (void)associateSourceInstance:(NSManagedObject *)sourceInstance withDestinationInstance:(NSManagedObject *)destinationInstance forEntityMapping:(NSEntityMapping *)entityMapping NS_SWIFT_NAME(associate(sourceInstance:withDestinationInstance:for:));

/// The destination objects recorded for the source objects under the named mapping.
- (NSArray<__kindof NSManagedObject *> *)destinationInstancesForEntityMappingNamed:(NSString *)mappingName sourceInstances:(nullable NSArray<__kindof NSManagedObject *> *)sourceInstances NS_SWIFT_NAME(destinationInstances(forEntityMappingName:sourceInstances:));

/// The source objects recorded for the destination objects under the named mapping.
- (NSArray<__kindof NSManagedObject *> *)sourceInstancesForEntityMappingNamed:(NSString *)mappingName destinationInstances:(nullable NSArray<__kindof NSManagedObject *> *)destinationInstances NS_SWIFT_NAME(sourceInstances(forEntityMappingName:destinationInstances:));

/// The entity mapping being run now.
@property (readonly, strong) NSEntityMapping *currentEntityMapping;

/// How far the migration has got, from 0 to 1.
@property (readonly) float migrationProgress;

/// Extra values kept with the manager.
@property (nullable, nonatomic, strong) NSDictionary *userInfo;

/// Stops the running migration, which then fails with the error.
- (void)cancelMigrationWithError:(NSError *)error;

@end

NS_ASSUME_NONNULL_END
