#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSSet.h>
#import <Foundation/NSString.h>
#import <Foundation/NSError.h>
#import <Foundation/NSURL.h>
#import <CoreData/NSManagedObjectID.h>
#import <CoreData/NSManagedObject.h>

NS_ASSUME_NONNULL_BEGIN

@class NSEntityDescription;

/// One object's values as an atomic store holds them in memory.
API_AVAILABLE(macosx(10.5),ios(3.0))
@interface NSAtomicStoreCacheNode : NSObject {
}

/// Creates a node for an object identifier.
- (instancetype)initWithObjectID:(NSManagedObjectID *)moid;

/// The identifier of the object the node holds.
@property (nonatomic, readonly, strong) NSManagedObjectID *objectID;

/// The node's values by property name.
@property (nullable, nonatomic, strong) NSMutableDictionary<NSString *, id> *propertyCache;

/// The value stored under a property name.
- (nullable id)valueForKey:(NSString*)key;

/// Stores a value under a property name.
- (void)setValue:(nullable id)value forKey:(NSString*)key;

@end

NS_ASSUME_NONNULL_END
