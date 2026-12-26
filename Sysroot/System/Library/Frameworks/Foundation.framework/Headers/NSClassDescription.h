/* What a class's objects have, by the names of the keys. See
 * NSClassDescription in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_CLASSDESCRIPTION_H
#define _SYSROOT_NS_CLASSDESCRIPTION_H

#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSClassDescription : NSObject

/* Asking for one that is not registered posts the notification below. */
+ (void)registerClassDescription:(NSClassDescription *)description forClass:(Class)type;
+ (nullable NSClassDescription *)classDescriptionForClass:(Class)type;
+ (void)invalidateClassDescriptionCache;

/* Values, an object, or many. */
@property (readonly, copy) NSArray<NSString *> *attributeKeys;
@property (readonly, copy) NSArray<NSString *> *toOneRelationshipKeys;
@property (readonly, copy) NSArray<NSString *> *toManyRelationshipKeys;
/* The key of the other object that leads back. */
- (nullable NSString *)inverseForRelationshipKey:(NSString *)key;

@end

/* The same asked of an object, which asks its class's description. */
@interface NSObject (NSClassDescriptionPrimitives)
@property (readonly, copy) NSClassDescription *classDescription;
@property (readonly, copy) NSArray<NSString *> *attributeKeys;
@property (readonly, copy) NSArray<NSString *> *toOneRelationshipKeys;
@property (readonly, copy) NSArray<NSString *> *toManyRelationshipKeys;
- (nullable NSString *)inverseForRelationshipKey:(NSString *)key;
@end

FOUNDATION_EXPORT const NSNotificationName NSClassDescriptionNeededForClassNotification;

NS_ASSUME_NONNULL_END

#endif
