#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSError.h>

#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// Key under which a migration expression finds the running migration manager.
COREDATA_EXTERN NSString * const NSMigrationManagerKey API_AVAILABLE(macosx(10.5),ios(3.0));
/// Key under which a migration expression finds the object being migrated from.
COREDATA_EXTERN NSString * const NSMigrationSourceObjectKey API_AVAILABLE(macosx(10.5),ios(3.0));
/// Key under which a migration expression finds the object being migrated to.
COREDATA_EXTERN NSString * const NSMigrationDestinationObjectKey API_AVAILABLE(macosx(10.5),ios(3.0));
/// Key under which a migration expression finds the entity mapping in use.
COREDATA_EXTERN NSString * const NSMigrationEntityMappingKey API_AVAILABLE(macosx(10.5),ios(3.0));
/// Key under which a migration expression finds the property mapping in use.
COREDATA_EXTERN NSString * const NSMigrationPropertyMappingKey API_AVAILABLE(macosx(10.5),ios(3.0));
/// Key under which a migration expression finds the entity migration policy in use.
COREDATA_EXTERN NSString * const NSMigrationEntityPolicyKey API_AVAILABLE(macosx(10.5),ios(3.0));

@class NSManagedObject;
@class NSEntityMapping;
@class NSMigrationManager;
@class NSError;

/// Customizes how the instances of one entity are carried across a migration; subclass it and override the stages you need.
API_AVAILABLE(macosx(10.5),ios(3.0))
@interface NSEntityMigrationPolicy : NSObject

/// Called before any instance of the mapping is migrated; returns NO and sets the error to stop the migration.
- (BOOL)beginEntityMapping:(NSEntityMapping *)mapping manager:(NSMigrationManager *)manager error:(NSError **)error NS_SWIFT_NAME(begin(_:with:));

/// Makes the destination objects for one source object and records the association with the manager.
- (BOOL)createDestinationInstancesForSourceInstance:(NSManagedObject *)sInstance entityMapping:(NSEntityMapping *)mapping manager:(NSMigrationManager *)manager error:(NSError **)error NS_SWIFT_NAME(createDestinationInstances(forSource:in:manager:));

/// Called once every destination object of the mapping has been made.
- (BOOL)endInstanceCreationForEntityMapping:(NSEntityMapping *)mapping manager:(NSMigrationManager *)manager error:(NSError **)error NS_SWIFT_NAME(endInstanceCreation(forMapping:manager:));

/// Sets up the relationships of one destination object.
- (BOOL)createRelationshipsForDestinationInstance:(NSManagedObject *)dInstance entityMapping:(NSEntityMapping *)mapping manager:(NSMigrationManager *)manager error:(NSError **)error NS_SWIFT_NAME(createRelationships(forDestination:in:manager:));

/// Called once every relationship of the mapping's destination objects has been set.
- (BOOL)endRelationshipCreationForEntityMapping:(NSEntityMapping *)mapping manager:(NSMigrationManager *)manager error:(NSError **)error NS_SWIFT_NAME(endRelationshipCreation(forMapping:manager:));

/// A last chance to validate the migrated objects with rules of your own.
- (BOOL)performCustomValidationForEntityMapping:(NSEntityMapping *)mapping manager:(NSMigrationManager *)manager error:(NSError **)error NS_SWIFT_NAME(performCustomValidation(forMapping:manager:));

/// Called when the mapping has finished, after validation.
- (BOOL)endEntityMapping:(NSEntityMapping *)mapping manager:(NSMigrationManager *)manager error:(NSError **)error;

@end

NS_ASSUME_NONNULL_END
