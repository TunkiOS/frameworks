#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSExpression.h>
#import <Foundation/NSData.h>

NS_ASSUME_NONNULL_BEGIN

@class NSEntityDescription;
@class NSPropertyMapping;

/// What an entity mapping does with its entity.
typedef NS_ENUM(NSUInteger, NSEntityMappingType) {
    /// The kind is not set.
    NSUndefinedEntityMappingType    = 0x00,
    /// A custom policy does the work.
    NSCustomEntityMappingType       = 0x01,
    /// The entity is new in the destination model.
    NSAddEntityMappingType          = 0x02,
    /// The entity is dropped from the destination model.
    NSRemoveEntityMappingType       = 0x03,
    /// Instances are copied across unchanged.
    NSCopyEntityMappingType         = 0x04,
    /// Instances are carried across with changes.
    NSTransformEntityMappingType    = 0x05,
};

/// Describes how the instances of one source entity become instances of one destination entity.
API_AVAILABLE(macosx(10.5),ios(3.0))
@interface NSEntityMapping : NSObject {
}

/// The mapping's name, unique in its mapping model.
@property (null_resettable, copy) NSString *name;

/// What kind of change the mapping makes.
@property () NSEntityMappingType mappingType;

/// The name of the entity migrated from.
@property (nullable, copy) NSString *sourceEntityName;

/// The version hash the source entity must have.
@property (nullable, copy) NSData *sourceEntityVersionHash;

/// The name of the entity migrated to.
@property (nullable, copy) NSString *destinationEntityName;

/// The version hash the destination entity must have.
@property (nullable, copy) NSData *destinationEntityVersionHash;

/// The mappings that fill the destination's attributes.
@property (nullable, strong) NSArray<NSPropertyMapping *> *attributeMappings;

/// The mappings that fill the destination's relationships.
@property (nullable, strong) NSArray<NSPropertyMapping *> *relationshipMappings;

/// The expression that picks the source objects to migrate.
@property (nullable, strong) NSExpression *sourceExpression;

/// Extra values kept with the mapping.
@property (nullable, nonatomic, strong) NSDictionary *userInfo;

/// The name of the NSEntityMigrationPolicy subclass that runs the mapping.
@property (nullable, copy) NSString *entityMigrationPolicyClassName;

@end

NS_ASSUME_NONNULL_END
