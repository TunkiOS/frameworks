#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSPredicate.h>
#import <Foundation/NSString.h>

@class NSEntityDescription;
@class NSFetchIndexElementDescription;

NS_ASSUME_NONNULL_BEGIN

/// Describes a store index on an entity: its name, the properties it covers and an optional filter.
API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0))
@interface NSFetchIndexDescription : NSObject <NSCoding,NSCopying> {
}

/// Creates an index with a name and its elements.
- (instancetype)initWithName:(NSString*)name elements:(nullable NSArray <NSFetchIndexElementDescription *>*)elements;

/// The index's name.
@property (copy) NSString *name;

/// The properties the index covers, in order.
@property (copy) NSArray <NSFetchIndexElementDescription *>*elements;
/// The entity the index belongs to.
@property (readonly, nonatomic, nullable, assign) NSEntityDescription *entity;

/// A predicate limiting the index to the objects that match it.
@property (nullable, copy) NSPredicate *partialIndexPredicate;

@end

NS_ASSUME_NONNULL_END
