#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>

#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class NSEntityDescription;
@class NSData;
@class NSPredicate;

/// Base class of an entity's properties: attributes, relationships, fetched and expression properties.
API_AVAILABLE(macosx(10.4),ios(3.0))
@interface NSPropertyDescription : NSObject <NSCoding, NSCopying> {
}

/// The entity the property belongs to.
@property (nonatomic, readonly, assign) NSEntityDescription *entity;

/// The property's name.
@property (nonatomic, copy) NSString *name;

/// Whether an object may be saved without a value for the property.
@property (getter=isOptional) BOOL optional;

/// Whether the property's value is kept in memory only and never saved.
@property (getter=isTransient) BOOL transient;

/// The predicates a value must satisfy to be valid.
@property (readonly, strong) NSArray<NSPredicate *> *validationPredicates;
/// The messages reported when the matching validation predicate fails.
@property (readonly, strong) NSArray *validationWarnings;
/// Sets the validation predicates and their warning messages together, one message per predicate.
- (void)setValidationPredicates:(nullable NSArray<NSPredicate *> *)validationPredicates withValidationWarnings:(nullable NSArray<NSString *> *)validationWarnings;

/// App-defined information kept with the property.
@property (nullable, nonatomic, strong) NSDictionary *userInfo;

/// Whether the store indexes the property.
@property (getter=isIndexed) BOOL indexed API_DEPRECATED( "Replaced by the entity's indexes property", macosx(10.5,10.13),ios(3.0,11.0),tvos(9.0, 11.0),watchos(2.0, 4.0));

/// A hash identifying the property's version, used to match model versions.
@property (readonly, copy) NSData *versionHash API_AVAILABLE(macosx(10.5),ios(3.0));

/// A value mixed into the version hash to mark a change the hash would not see.
@property (nullable, copy) NSString *versionHashModifier API_AVAILABLE(macosx(10.5),ios(3.0));

/// Whether Spotlight indexes the property's value.
@property (getter=isIndexedBySpotlight) BOOL indexedBySpotlight API_AVAILABLE(macosx(10.6),ios(3.0));

/// Whether the property's value is written to external record files.
@property (getter=isStoredInExternalRecord) BOOL storedInExternalRecord API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight", macosx(10.6,10.13),ios(3.0,11.0));

/// The property's earlier name, used to match it across model versions in a migration.
@property (nullable, copy) NSString *renamingIdentifier API_AVAILABLE(macosx(10.6),ios(3.0));

@end

NS_ASSUME_NONNULL_END
