#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSSet.h>

#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class NSEntityDescription;
@class NSFetchRequest;
@class NSData;
@class NSBundle;

/// A schema: the entities, configurations and fetch request templates of a data model.
API_AVAILABLE(macosx(10.4),ios(3.0))
@interface NSManagedObjectModel : NSObject <NSCoding, NSCopying, NSFastEnumeration> {
}

/// Combines the models found in the bundles (the main bundle when nil) into one.
+ (nullable NSManagedObjectModel *)mergedModelFromBundles:(nullable NSArray<NSBundle *> *)bundles;

/// Combines the given models into one.
+ (nullable NSManagedObjectModel *)modelByMergingModels:(nullable NSArray<NSManagedObjectModel *> *)models;

/// Creates an empty model.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Loads a compiled model from a file, or returns nil if it cannot be read.
- (nullable instancetype)initWithContentsOfURL:(NSURL *)url;

/// The model's entities, keyed by name.
@property (readonly, copy) NSDictionary<NSString *, NSEntityDescription *> *entitiesByName;
/// The model's entities.
@property (strong) NSArray<NSEntityDescription *> *entities;

/// The names of the model's configurations.
@property (readonly, strong) NSArray<NSString *> *configurations;
/// The entities of a configuration, or nil if there is no such configuration.
- (nullable NSArray<NSEntityDescription *> *)entitiesForConfiguration:(nullable NSString *)configuration NS_SWIFT_NAME(entities(forConfigurationName:));
/// Sets the entities that make up a configuration.
- (void)setEntities:(NSArray<NSEntityDescription *> *)entities forConfiguration:(NSString *)configuration NS_SWIFT_NAME(setEntities(_:forConfigurationName:));

/// Stores a fetch request template under a name, or removes it when nil.
- (void)setFetchRequestTemplate:(nullable NSFetchRequest *)fetchRequestTemplate forName:(NSString *)name;
/// The fetch request template stored under a name.
- (nullable NSFetchRequest *)fetchRequestTemplateForName:(NSString *)name;
/// A copy of a named template with its variables replaced by the given values.
- (nullable NSFetchRequest *)fetchRequestFromTemplateWithName:(NSString *)name substitutionVariables:(NSDictionary<NSString *, id> *)variables;

/// Localized names of the model's entities, properties and error messages.
@property (nullable, strong) NSDictionary<NSString *, NSString *> *localizationDictionary;

/// Combines the models in the bundles that match a store's metadata into one.
+ (nullable NSManagedObjectModel *)mergedModelFromBundles:(nullable NSArray<NSBundle *> *)bundles forStoreMetadata:(NSDictionary<NSString *, id> *)metadata API_AVAILABLE(macosx(10.5),ios(3.0));

/// Combines the given models into one that matches a store's metadata.
+ (nullable NSManagedObjectModel *)modelByMergingModels:(NSArray<NSManagedObjectModel *> *)models forStoreMetadata:(NSDictionary<NSString *, id> *)metadata API_AVAILABLE(macosx(10.5),ios(3.0));

/// The model's fetch request templates, keyed by name.
@property (readonly, copy) NSDictionary<NSString *, NSFetchRequest *> *fetchRequestTemplatesByName API_AVAILABLE(macosx(10.5),ios(3.0));

/// Developer-defined identifiers of the model's version.
@property (copy) NSSet *versionIdentifiers API_AVAILABLE(macosx(10.5),ios(3.0));

/// Whether a configuration of the model can open a store with the given metadata.
- (BOOL)isConfiguration:(nullable NSString *)configuration compatibleWithStoreMetadata:(NSDictionary<NSString *, id> *)metadata NS_SWIFT_NAME(isConfiguration(withName:compatibleWithStoreMetadata:)) API_AVAILABLE(macosx(10.5),ios(3.0));

/// The version hashes of the model's entities, keyed by entity name.
@property (readonly, copy) NSDictionary<NSString *, NSData *> *entityVersionHashesByName API_AVAILABLE(macosx(10.5),ios(3.0));

/// A checksum identifying the model's version.
@property (readonly, copy) NSString *versionChecksum API_AVAILABLE(macosx(14.0),ios(17.0),tvos(17.0),watchos(10.0));

/// The checksums of each version in a versioned model bundle, keyed by version name.
+ (nullable NSDictionary<NSString *, NSString *> *)checksumsForVersionedModelAtURL:(NSURL *)modelURL
                                                                             error:(NSError **)error NS_REFINED_FOR_SWIFT API_AVAILABLE(macosx(14.0),ios(17.0),tvos(17.0),watchos(10.0));

@end

NS_ASSUME_NONNULL_END
