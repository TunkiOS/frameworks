/* A dictionary that can hold its keys or values weakly. See NSMapTable in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_MAPTABLE_H
#define _SYSROOT_NS_MAPTABLE_H

#include <Foundation/NSEnumerator.h>
#include <Foundation/NSPointerFunctions.h>
#include <Foundation/NSString.h>

@class NSDictionary<KeyType, ObjectType>;

NS_ASSUME_NONNULL_BEGIN

typedef NSUInteger NSMapTableOptions;
static const NSPointerFunctionsOptions NSMapTableStrongMemory = NSPointerFunctionsStrongMemory;
static const NSPointerFunctionsOptions NSMapTableWeakMemory = NSPointerFunctionsWeakMemory;
static const NSPointerFunctionsOptions NSMapTableCopyIn = NSPointerFunctionsCopyIn;
static const NSPointerFunctionsOptions NSMapTableObjectPointerPersonality = NSPointerFunctionsObjectPointerPersonality;

FOUNDATION_EXPORT
@interface NSMapTable<KeyType, ObjectType> : NSObject <NSCopying, NSSecureCoding, NSFastEnumeration>

- (instancetype)initWithKeyOptions:(NSPointerFunctionsOptions)keys
                      valueOptions:(NSPointerFunctionsOptions)values
                          capacity:(NSUInteger)capacity NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithKeyPointerFunctions:(NSPointerFunctions *)keys
                      valuePointerFunctions:(NSPointerFunctions *)values
                                   capacity:(NSUInteger)capacity NS_DESIGNATED_INITIALIZER;
+ (NSMapTable<KeyType, ObjectType> *)mapTableWithKeyOptions:(NSPointerFunctionsOptions)keys
                                               valueOptions:(NSPointerFunctionsOptions)values;
+ (NSMapTable<KeyType, ObjectType> *)strongToStrongObjectsMapTable;
+ (NSMapTable<KeyType, ObjectType> *)strongToWeakObjectsMapTable;
+ (NSMapTable<KeyType, ObjectType> *)weakToStrongObjectsMapTable;
+ (NSMapTable<KeyType, ObjectType> *)weakToWeakObjectsMapTable;
@property (readonly, copy) NSPointerFunctions *keyPointerFunctions;
@property (readonly, copy) NSPointerFunctions *valuePointerFunctions;

@property (readonly) NSUInteger count;
- (nullable ObjectType)objectForKey:(nullable KeyType)key;
- (void)setObject:(nullable ObjectType)object forKey:(nullable KeyType)key;
- (void)removeObjectForKey:(nullable KeyType)key;
- (void)removeAllObjects;

- (NSEnumerator<KeyType> *)keyEnumerator;
- (nullable NSEnumerator<ObjectType> *)objectEnumerator;
- (NSDictionary<KeyType, ObjectType> *)dictionaryRepresentation;

@end

/* The same as functions, for keys and values that are not objects. */
FOUNDATION_EXPORT NSUInteger NSCountMapTable(NSMapTable *table);
FOUNDATION_EXPORT void *_Nullable NSMapGet(NSMapTable *table, const void *_Nullable key);
FOUNDATION_EXPORT BOOL NSMapMember(NSMapTable *table, const void *key, void *_Nullable *_Nullable found, void *_Nullable *_Nullable value);
/* Over the value there was; only if there was none, whose value is given
 * back; or where there is none for certain. */
FOUNDATION_EXPORT void NSMapInsert(NSMapTable *table, const void *_Nullable key, const void *_Nullable value);
FOUNDATION_EXPORT void *_Nullable NSMapInsertIfAbsent(NSMapTable *table, const void *_Nullable key, const void *_Nullable value);
FOUNDATION_EXPORT void NSMapInsertKnownAbsent(NSMapTable *table, const void *_Nullable key, const void *_Nullable value);
FOUNDATION_EXPORT void NSMapRemove(NSMapTable *table, const void *_Nullable key);
FOUNDATION_EXPORT void NSResetMapTable(NSMapTable *table);
FOUNDATION_EXPORT BOOL NSCompareMapTables(NSMapTable *first, NSMapTable *second);
FOUNDATION_EXPORT NSString *NSStringFromMapTable(NSMapTable *table);

/* One pair after another. The members are the table's own. */
typedef struct {
    NSUInteger _pi;
    NSUInteger _si;
    void *_Nullable _bs;
} NSMapEnumerator;
FOUNDATION_EXPORT NSMapEnumerator NSEnumerateMapTable(NSMapTable *table);
FOUNDATION_EXPORT BOOL NSNextMapEnumeratorPair(NSMapEnumerator *enumerator, void *_Nullable *_Nullable key, void *_Nullable *_Nullable value);
FOUNDATION_EXPORT void NSEndMapTableEnumeration(NSMapEnumerator *enumerator);

NS_ASSUME_NONNULL_END

#endif
