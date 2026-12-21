#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSRange.h>

#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class NSManagedObjectModel;
@class NSManagedObjectContext;
@class NSManagedObject;
@class NSData;
@class NSPropertyDescription;
@class NSRelationshipDescription;
@class NSAttributeDescription;
@class NSFetchIndexDescription;
@class NSExpression;

/// Describes one entity of a model: its name, class, properties and place in the inheritance tree.
API_AVAILABLE(macosx(10.4),ios(3.0))
@interface NSEntityDescription : NSObject <NSCoding, NSCopying, NSFastEnumeration> {
}

/// Finds the entity with the given name in the model of the context's coordinator.
+ (nullable NSEntityDescription *)entityForName:(NSString *)entityName inManagedObjectContext:(NSManagedObjectContext *)context NS_SWIFT_NAME(entity(forEntityName:in:));
/// Creates a new object of the named entity and inserts it into the context.
+ (__kindof NSManagedObject *)insertNewObjectForEntityForName:(NSString *)entityName inManagedObjectContext:(NSManagedObjectContext *)context NS_SWIFT_NAME(insertNewObject(forEntityName:into:));

/// The model the entity belongs to.
@property (readonly, assign) NSManagedObjectModel *managedObjectModel;
/// The name of the class instantiated for the entity's objects.
@property (null_resettable, copy) NSString *managedObjectClassName;

/// The entity's name.
@property (nullable, copy) NSString *name;

/// Whether the entity is abstract, so that it cannot have objects of its own.
@property (getter=isAbstract) BOOL abstract;
/// The entity's direct subentities, keyed by name.
@property (readonly, copy) NSDictionary<NSString *, NSEntityDescription *> *subentitiesByName;
/// The entity's direct subentities.
@property (strong) NSArray<NSEntityDescription *> *subentities;
/// The entity this one inherits from, if any.
@property (nullable, readonly, assign) NSEntityDescription *superentity;

/// The entity's properties, keyed by name.
@property (readonly, copy) NSDictionary<NSString *, __kindof NSPropertyDescription *> *propertiesByName;
/// The entity's properties.
@property (strong) NSArray<__kindof NSPropertyDescription *> *properties;

/// App-defined information kept with the entity.
@property (nullable, nonatomic, strong) NSDictionary *userInfo;

/// The entity's attributes, keyed by name.
@property (readonly, copy) NSDictionary<NSString *, NSAttributeDescription *> *attributesByName;
/// The entity's relationships, keyed by name.
@property (readonly, copy) NSDictionary<NSString *, NSRelationshipDescription *> *relationshipsByName;
/// The entity's relationships that lead to the given entity.
- (NSArray<NSRelationshipDescription *> *)relationshipsWithDestinationEntity:(NSEntityDescription *)entity NS_SWIFT_NAME(relationships(forDestination:));

/// Whether this entity is the given one or inherits from it.
- (BOOL)isKindOfEntity:(NSEntityDescription *)entity NS_SWIFT_NAME(isKindOf(entity:)) API_AVAILABLE(macosx(10.5),ios(3.0));

/// A hash identifying the entity's version, used to match model versions.
@property (readonly, copy) NSData *versionHash API_AVAILABLE(macosx(10.5),ios(3.0));

/// A value mixed into the version hash to mark a change the hash would not see.
@property (nullable, copy) NSString *versionHashModifier API_AVAILABLE(macosx(10.5),ios(3.0));

/// The entity's earlier name, used to match it across model versions in a migration.
@property (nullable, copy) NSString *renamingIdentifier API_AVAILABLE(macosx(10.6),ios(3.0));

/// The fetch indexes defined on the entity.
@property (copy) NSArray <NSFetchIndexDescription *>*indexes API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0));

/// Groups of properties whose combined values must be unique among the entity's objects.
@property (strong)NSArray<NSArray<id> *> *uniquenessConstraints API_AVAILABLE(macosx(10.11),ios(9.0));

/// Groups of properties indexed together, the older form of indexes.
@property (strong) NSArray<NSArray<id> *> *compoundIndexes API_DEPRECATED( "Replaced by the indexes property", macosx(10.5,10.13),ios(3.0,11.0),tvos(9.0, 11.0),watchos(2.0, 4.0));

/// The expression that gives the display name of the entity's objects in Spotlight.
@property (nonatomic, retain) NSExpression *coreSpotlightDisplayNameExpression API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0));

@end

NS_ASSUME_NONNULL_END
