#pragma once
#import <Foundation/NSArray.h>

NS_ASSUME_NONNULL_BEGIN

@class NSMigrationStage;

/// Migrates a store through a sequence of stages, each moving it one model version further.
API_AVAILABLE(macosx(14.0),ios(17.0),tvos(17.0),watchos(10.0))
@interface NSStagedMigrationManager : NSObject

/// The stages, in the order they run.
@property (readonly, strong) NSArray<__kindof NSMigrationStage *> *stages;

/// The container whose store is being migrated, while a migration runs.
@property (readonly, strong, nullable) NSPersistentContainer *container;

/// Not available; a manager needs its stages.
- (instancetype)init NS_UNAVAILABLE;
/// Creates a manager that runs the stages in order.
- (instancetype)initWithMigrationStages:(NSArray<__kindof NSMigrationStage *> *)stages NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;

@end

NS_ASSUME_NONNULL_END
