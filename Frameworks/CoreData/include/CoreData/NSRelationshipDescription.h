#pragma once
#import <Foundation/NSObject.h>
#import <CoreData/NSPropertyDescription.h>

NS_ASSUME_NONNULL_BEGIN

@class NSEntityDescription;

/// What happens to related objects when the source object is deleted.
typedef NS_ENUM(NSUInteger, NSDeleteRule) {
    /// Leave the related objects untouched.
    NSNoActionDeleteRule,
    /// Clear the inverse relationship of the related objects.
    NSNullifyDeleteRule,
    /// Delete the related objects too.
    NSCascadeDeleteRule,
    /// Refuse the deletion while related objects exist.
    NSDenyDeleteRule
} ;

/// Describes a relationship from one entity to another: its destination, inverse, cardinality and delete rule.
API_AVAILABLE(macosx(10.4),ios(3.0))
@interface NSRelationshipDescription : NSPropertyDescription {
}

/// The entity the relationship leads to.
@property (nullable, nonatomic, assign) NSEntityDescription *destinationEntity;
/// The relationship that leads back from the destination.
@property (nullable, nonatomic, assign) NSRelationshipDescription *inverseRelationship;

/// The largest number of related objects allowed; 0 means no limit.
@property () NSUInteger maxCount;
/// The smallest number of related objects required.
@property () NSUInteger minCount;

/// What deleting the source object does to the related objects.
@property () NSDeleteRule deleteRule;

/// Whether the relationship can hold more than one object.
@property (getter=isToMany, readonly) BOOL toMany;

/// A hash identifying the relationship's version, used to match model versions.
@property (readonly, copy) NSData *versionHash API_AVAILABLE(macosx(10.5),ios(3.0));

/// Whether a to-many relationship keeps its objects in order.
@property (getter=isOrdered) BOOL ordered API_AVAILABLE(macosx(10.7),ios(5.0));

@end

NS_ASSUME_NONNULL_END
