#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSString.h>

@class NSPropertyDescription;
@class NSFetchIndexDescription;

NS_ASSUME_NONNULL_BEGIN

/// The kind of index structure built for an element.
typedef NS_ENUM(NSUInteger, NSFetchIndexElementType) {
    /// An ordinary sorted index.
    NSFetchIndexElementTypeBinary,
    /// A spatial index for range queries.
    NSFetchIndexElementTypeRTree,
} API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0));

/// One property covered by a fetch index, with its sort direction and index kind.
API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0))
@interface NSFetchIndexElementDescription : NSObject <NSCoding,NSCopying> {
}

/// Creates an element for a property with the given index kind.
- (instancetype)initWithProperty:(NSPropertyDescription*)property collationType:(NSFetchIndexElementType)collationType;

/// The property the element indexes.
@property (readonly, nullable, retain) NSPropertyDescription *property;
/// The name of the property the element indexes.
@property (readonly, nullable, retain) NSString *propertyName;

/// The kind of index structure.
@property NSFetchIndexElementType collationType;

/// Whether the element is sorted in ascending order.
@property (getter=isAscending) BOOL ascending;

/// The index the element belongs to.
@property (readonly, nonatomic, nullable, assign) NSFetchIndexDescription *indexDescription;

@end

NS_ASSUME_NONNULL_END
