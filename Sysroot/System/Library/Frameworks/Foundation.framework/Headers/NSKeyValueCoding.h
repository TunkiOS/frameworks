/* Reading and changing an object's properties by name. See
 * NSKeyValueCoding and "Key-Value Coding Programming Guide" in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_KEYVALUECODING_H
#define _SYSROOT_NS_KEYVALUECODING_H

#include <Foundation/NSArray.h>
#include <Foundation/NSDictionary.h>
#include <Foundation/NSException.h>
#include <Foundation/NSOrderedSet.h>
#include <Foundation/NSSet.h>

@class NSError, NSString;

NS_ASSUME_NONNULL_BEGIN

/* The object has no such property. */
FOUNDATION_EXPORT const NSExceptionName NSUndefinedKeyException;

/* Steps of a key path that compute something of a collection. */
typedef NSString *NSKeyValueOperator NS_TYPED_ENUM;
FOUNDATION_EXPORT const NSKeyValueOperator NSAverageKeyValueOperator;
FOUNDATION_EXPORT const NSKeyValueOperator NSCountKeyValueOperator;
FOUNDATION_EXPORT const NSKeyValueOperator NSMaximumKeyValueOperator;
FOUNDATION_EXPORT const NSKeyValueOperator NSMinimumKeyValueOperator;
FOUNDATION_EXPORT const NSKeyValueOperator NSSumKeyValueOperator;
FOUNDATION_EXPORT const NSKeyValueOperator NSDistinctUnionOfArraysKeyValueOperator;
FOUNDATION_EXPORT const NSKeyValueOperator NSDistinctUnionOfObjectsKeyValueOperator;
FOUNDATION_EXPORT const NSKeyValueOperator NSDistinctUnionOfSetsKeyValueOperator;
FOUNDATION_EXPORT const NSKeyValueOperator NSUnionOfArraysKeyValueOperator;
FOUNDATION_EXPORT const NSKeyValueOperator NSUnionOfObjectsKeyValueOperator;
FOUNDATION_EXPORT const NSKeyValueOperator NSUnionOfSetsKeyValueOperator;

@interface NSObject (NSKeyValueCoding)

/* Whether instance variables may be used where there is no method. */
@property (class, readonly) BOOL accessInstanceVariablesDirectly;

/* A property, by its key or by keys joined with periods. */
- (nullable id)valueForKey:(NSString *)key;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)keyPath;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)keyPath;
- (BOOL)validateValue:(inout id _Nullable *_Nonnull)value forKey:(NSString *)key error:(out NSError **)error;
- (BOOL)validateValue:(inout id _Nullable *_Nonnull)value forKeyPath:(NSString *)keyPath error:(out NSError **)error;

/* A collection whose changes are the property's. */
- (NSMutableArray *)mutableArrayValueForKey:(NSString *)key;
- (NSMutableArray *)mutableArrayValueForKeyPath:(NSString *)keyPath;
- (NSMutableOrderedSet *)mutableOrderedSetValueForKey:(NSString *)key;
- (NSMutableOrderedSet *)mutableOrderedSetValueForKeyPath:(NSString *)keyPath;
- (NSMutableSet *)mutableSetValueForKey:(NSString *)key;
- (NSMutableSet *)mutableSetValueForKeyPath:(NSString *)keyPath;

/* Many at once. */
- (NSDictionary<NSString *, id> *)dictionaryWithValuesForKeys:(NSArray<NSString *> *)keys;
- (void)setValuesForKeysWithDictionary:(NSDictionary<NSString *, id> *)values NS_SWIFT_NAME(setValuesForKeys(_:));

/* A key there is no property for, and null for a number. */
- (nullable id)valueForUndefinedKey:(NSString *)key;
- (void)setValue:(nullable id)value forUndefinedKey:(NSString *)key;
- (void)setNilValueForKey:(NSString *)key;

@end

/* Collections pass the key on to each object, dictionaries look it up. */
@interface NSArray<ObjectType> (NSKeyValueCoding)
- (id)valueForKey:(NSString *)key;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
@end

@interface NSDictionary<KeyType, ObjectType> (NSKeyValueCoding)
- (nullable ObjectType)valueForKey:(NSString *)key;
@end

@interface NSMutableDictionary<KeyType, ObjectType> (NSKeyValueCoding)
- (void)setValue:(nullable ObjectType)value forKey:(NSString *)key;
@end

@interface NSOrderedSet<ObjectType> (NSKeyValueCoding)
- (id)valueForKey:(NSString *)key;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
@end

@interface NSSet<ObjectType> (NSKeyValueCoding)
- (id)valueForKey:(NSString *)key;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
@end

NS_ASSUME_NONNULL_END

#endif
