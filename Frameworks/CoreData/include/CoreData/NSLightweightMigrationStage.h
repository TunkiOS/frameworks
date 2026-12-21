#pragma once
#import <Foundation/NSArray.h>
#import <CoreData/NSMigrationStage.h>

NS_ASSUME_NONNULL_BEGIN

/// A migration step that moves a store through model versions whose differences can be inferred.
API_AVAILABLE(macosx(14.0),ios(17.0),tvos(17.0),watchos(10.0))
@interface NSLightweightMigrationStage : NSMigrationStage

/// The version checksums of the models the stage covers.
@property (readonly, strong) NSArray<NSString *> *versionChecksums;

/// Not available; a stage needs its model checksums.
- (instancetype)init NS_UNAVAILABLE;
/// Creates a stage over the models with these version checksums.
- (instancetype)initWithVersionChecksums:(NSArray<NSString *> *)versionChecksums NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;

@end

NS_ASSUME_NONNULL_END
