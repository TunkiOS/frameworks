/* Values by key that the system may drop when memory is short. See NSCache
 * in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_CACHE_H
#define _SYSROOT_NS_CACHE_H

#include <Foundation/NSObject.h>

@class NSString;
@protocol NSCacheDelegate;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSCache<KeyType, ObjectType> : NSObject

@property (copy) NSString *name;
@property (nullable, assign) id<NSCacheDelegate> delegate;

/* Keys are retained, not copied. */
- (nullable ObjectType)objectForKey:(KeyType)key;
- (void)setObject:(ObjectType)object forKey:(KeyType)key;
- (void)setObject:(ObjectType)object forKey:(KeyType)key cost:(NSUInteger)cost;
- (void)removeObjectForKey:(KeyType)key;
- (void)removeAllObjects;

/* How much it should hold; zero is no limit. */
@property NSUInteger countLimit;
@property NSUInteger totalCostLimit;
@property BOOL evictsObjectsWithDiscardedContent;

@end

@protocol NSCacheDelegate <NSObject>
@optional
- (void)cache:(NSCache *)cache willEvictObject:(id)object;
@end

NS_ASSUME_NONNULL_END

#endif
