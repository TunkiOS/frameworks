#pragma once
#import <CoreData/NSManagedObjectID.h>
#import <Foundation/NSDictionary.h>

NS_ASSUME_NONNULL_BEGIN

@class NSPropertyDescription;

/// The values of one object at one version, as an incremental store hands them over.
API_AVAILABLE(macosx(10.7),ios(5.0))
@interface NSIncrementalStoreNode : NSObject {
}

/// Creates a node with an object's values by property name and its version.
- (instancetype)initWithObjectID:(NSManagedObjectID*)objectID withValues:(NSDictionary<NSString *, id> *)values version:(uint64_t)version;

/// Replaces the node's values and version.
- (void)updateWithValues:(NSDictionary<NSString *, id> *)values version:(uint64_t)version;

/// The identifier of the object the node holds.
@property (nonatomic, readonly, strong) NSManagedObjectID *objectID;

/// The version of the values, which grows with each change.
@property (nonatomic, readonly) uint64_t version;

/// The value of a property, or nil if it has none.
- (nullable id)valueForPropertyDescription:(NSPropertyDescription*)prop;

@end

NS_ASSUME_NONNULL_END
