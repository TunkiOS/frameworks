#pragma once
#import <CoreData/NSManagedObjectModel.h>
#import <CoreData/NSMigrationStage.h>

NS_ASSUME_NONNULL_BEGIN

@class NSManagedObjectModelReference;
@class NSCustomMigrationStage;
@class NSStagedMigrationManager;

/// A migration step between two model versions that runs code of the app's before and after the store changes.
API_AVAILABLE(macosx(14.0),ios(17.0),tvos(17.0),watchos(10.0))
@interface NSCustomMigrationStage : NSMigrationStage

/// The model the stage migrates from.
@property (readonly, strong) NSManagedObjectModelReference *currentModel;
/// The model the stage migrates to.
@property (readonly, strong) NSManagedObjectModelReference *nextModel;

/// Runs before the store is changed; returning NO with an error stops the migration.
@property (nullable, copy) BOOL (^willMigrateHandler)(NSStagedMigrationManager *migrationManager, NSCustomMigrationStage *migrationStage, NSError * _Nullable *outError) NS_REFINED_FOR_SWIFT;

/// Runs after the store is changed; returning NO with an error stops the migration.
@property (nullable, copy) BOOL (^didMigrateHandler)(NSStagedMigrationManager *migrationManager, NSCustomMigrationStage *migrationStage, NSError * _Nullable *outError) NS_REFINED_FOR_SWIFT;

/// Not available; a stage needs its two models.
- (instancetype)init NS_UNAVAILABLE;
/// Creates a stage that migrates from the current model to the next one.
- (instancetype)initWithCurrentModelReference:(NSManagedObjectModelReference *)currentModel
                           nextModelReference:(NSManagedObjectModelReference *)nextModel NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;

@end

NS_ASSUME_NONNULL_END
