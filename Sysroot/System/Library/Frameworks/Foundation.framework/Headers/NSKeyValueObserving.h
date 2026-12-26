/* Being told when another object's property changes. See
 * NSKeyValueObserving and "Key-Value Observing Programming Guide" in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_KEYVALUEOBSERVING_H
#define _SYSROOT_NS_KEYVALUEOBSERVING_H

#include <Foundation/NSArray.h>
#include <Foundation/NSDictionary.h>
#include <Foundation/NSOrderedSet.h>
#include <Foundation/NSSet.h>

@class NSIndexSet, NSString;

NS_ASSUME_NONNULL_BEGIN

/* What the observer is given, and when. */
typedef NS_OPTIONS(NSUInteger, NSKeyValueObservingOptions) {
    NSKeyValueObservingOptionNew = 1,
    NSKeyValueObservingOptionOld = 2,
    NSKeyValueObservingOptionInitial = 4,
    NSKeyValueObservingOptionPrior = 8
};

/* What happened: another value, or a change in the collection it is. */
typedef NS_ENUM(NSUInteger, NSKeyValueChange) {
    NSKeyValueChangeSetting = 1,
    NSKeyValueChangeInsertion = 2,
    NSKeyValueChangeRemoval = 3,
    NSKeyValueChangeReplacement = 4
};

typedef NS_ENUM(NSUInteger, NSKeyValueSetMutationKind) {
    NSKeyValueUnionSetMutation NS_SWIFT_NAME(union) = 1,
    NSKeyValueMinusSetMutation NS_SWIFT_NAME(minus) = 2,
    NSKeyValueIntersectSetMutation NS_SWIFT_NAME(intersect) = 3,
    NSKeyValueSetSetMutation NS_SWIFT_NAME(set) = 4
};

/* Keys of the dictionary that describes a change. */
typedef NSString *NSKeyValueChangeKey NS_TYPED_ENUM;
FOUNDATION_EXPORT const NSKeyValueChangeKey NSKeyValueChangeKindKey;
FOUNDATION_EXPORT const NSKeyValueChangeKey NSKeyValueChangeNewKey;
FOUNDATION_EXPORT const NSKeyValueChangeKey NSKeyValueChangeOldKey;
FOUNDATION_EXPORT const NSKeyValueChangeKey NSKeyValueChangeIndexesKey;
FOUNDATION_EXPORT const NSKeyValueChangeKey NSKeyValueChangeNotificationIsPriorKey;

/* Called on the observer. */
@interface NSObject (NSKeyValueObserving)
- (void)observeValueForKeyPath:(nullable NSString *)keyPath
                      ofObject:(nullable id)object
                        change:(nullable NSDictionary<NSKeyValueChangeKey, id> *)change
                       context:(nullable void *)context;
@end

/* Called on the object observed. The context tells one registration of an
 * observer from another. */
@interface NSObject (NSKeyValueObserverRegistration)
- (void)addObserver:(NSObject *)observer
         forKeyPath:(NSString *)keyPath
            options:(NSKeyValueObservingOptions)options
            context:(nullable void *)context;
- (void)removeObserver:(NSObject *)observer forKeyPath:(NSString *)keyPath context:(nullable void *)context;
- (void)removeObserver:(NSObject *)observer forKeyPath:(NSString *)keyPath;
@end

/* The objects in an array can be observed; collections themselves have no
 * properties to observe, and raise. */
@interface NSArray<ObjectType> (NSKeyValueObserverRegistration)
- (void)addObserver:(NSObject *)observer
    toObjectsAtIndexes:(NSIndexSet *)indexes
            forKeyPath:(NSString *)keyPath
               options:(NSKeyValueObservingOptions)options
               context:(nullable void *)context;
- (void)removeObserver:(NSObject *)observer
    fromObjectsAtIndexes:(NSIndexSet *)indexes
              forKeyPath:(NSString *)keyPath
                 context:(nullable void *)context;
- (void)removeObserver:(NSObject *)observer fromObjectsAtIndexes:(NSIndexSet *)indexes forKeyPath:(NSString *)keyPath;
@end

/* Called by the object itself around a change made without its setter. */
@interface NSObject (NSKeyValueObserverNotification)
- (void)willChangeValueForKey:(NSString *)key;
- (void)didChangeValueForKey:(NSString *)key;
- (void)willChange:(NSKeyValueChange)kind valuesAtIndexes:(NSIndexSet *)indexes forKey:(NSString *)key;
- (void)didChange:(NSKeyValueChange)kind valuesAtIndexes:(NSIndexSet *)indexes forKey:(NSString *)key;
- (void)willChangeValueForKey:(NSString *)key
              withSetMutation:(NSKeyValueSetMutationKind)kind
                 usingObjects:(NSSet *)objects;
- (void)didChangeValueForKey:(NSString *)key
             withSetMutation:(NSKeyValueSetMutationKind)kind
                usingObjects:(NSSet *)objects;
@end

/* What a class may say of its properties: which others they depend on, and
 * whether setters are watched. */
@interface NSObject (NSKeyValueObservingCustomization)
+ (NSSet<NSString *> *)keyPathsForValuesAffectingValueForKey:(NSString *)key;
+ (BOOL)automaticallyNotifiesObserversForKey:(NSString *)key;
@property (nullable) void *observationInfo NS_RETURNS_INNER_POINTER;
@end

NS_ASSUME_NONNULL_END

#endif
