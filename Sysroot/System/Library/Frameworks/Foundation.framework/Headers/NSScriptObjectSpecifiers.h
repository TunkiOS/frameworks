/* How a script says which object it means: something of a container, which
 * is itself something of another. See NSScriptObjectSpecifier in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_SCRIPTOBJECTSPECIFIERS_H
#define _SYSROOT_NS_SCRIPTOBJECTSPECIFIERS_H

#include <Foundation/NSObject.h>

@class NSAppleEventDescriptor, NSArray<ObjectType>, NSNumber, NSScriptClassDescription, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSScriptObjectSpecifier : NSObject <NSCoding>

/* What the key names in the container; no container is the app. */
- (instancetype)initWithContainerClassDescription:(NSScriptClassDescription *)description
                               containerSpecifier:(nullable NSScriptObjectSpecifier *)container
                                              key:(NSString *)key NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithContainerSpecifier:(NSScriptObjectSpecifier *)container key:(NSString *)key;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
+ (nullable NSScriptObjectSpecifier *)objectSpecifierWithDescriptor:(NSAppleEventDescriptor *)descriptor;
@property (nullable, readonly, copy) NSAppleEventDescriptor *descriptor;

@property (nullable, assign) NSScriptObjectSpecifier *childSpecifier;
@property (nullable, retain) NSScriptObjectSpecifier *containerSpecifier;
@property BOOL containerIsObjectBeingTested;
@property BOOL containerIsRangeContainerObject;
@property (copy) NSString *key;
@property (nullable, retain) NSScriptClassDescription *containerClassDescription;
@property (nullable, readonly, retain) NSScriptClassDescription *keyClassDescription;

/* Finding what is meant. A count of -1 means all of them. */
@property (nullable, readonly, retain) id objectsByEvaluatingSpecifier;
- (nullable id)objectsByEvaluatingWithContainers:(id)containers;
- (nullable NSInteger *)indicesOfObjectsByEvaluatingWithContainer:(id)container count:(NSInteger *)count NS_RETURNS_INNER_POINTER;
@property NSInteger evaluationErrorNumber;
@property (nullable, readonly, retain) NSScriptObjectSpecifier *evaluationErrorSpecifier;

@end

/* For an object that scripts can reach to say where it is, and to find what
 * is in it by itself. */
@interface NSObject (NSScriptObjectSpecifiers)
@property (nullable, readonly, retain) NSScriptObjectSpecifier *objectSpecifier;
- (nullable NSArray<NSNumber *> *)indicesOfObjectsByEvaluatingObjectSpecifier:(NSScriptObjectSpecifier *)specifier;
@end

/* By number, by name, by an identifier that no other has, */
FOUNDATION_EXPORT
@interface NSIndexSpecifier : NSScriptObjectSpecifier
- (instancetype)initWithContainerClassDescription:(NSScriptClassDescription *)description
                               containerSpecifier:(nullable NSScriptObjectSpecifier *)container
                                              key:(NSString *)key
                                            index:(NSInteger)index NS_DESIGNATED_INITIALIZER;
@property NSInteger index;
@end

FOUNDATION_EXPORT
@interface NSNameSpecifier : NSScriptObjectSpecifier
- (instancetype)initWithContainerClassDescription:(NSScriptClassDescription *)description
                               containerSpecifier:(nullable NSScriptObjectSpecifier *)container
                                              key:(NSString *)key
                                             name:(NSString *)name NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
@property (copy) NSString *name;
@end

FOUNDATION_EXPORT
@interface NSUniqueIDSpecifier : NSScriptObjectSpecifier
- (instancetype)initWithContainerClassDescription:(NSScriptClassDescription *)description
                               containerSpecifier:(nullable NSScriptObjectSpecifier *)container
                                              key:(NSString *)key
                                         uniqueID:(id)identifier NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
@property (copy) id uniqueID;
@end

/* the one property there is, the one in the middle, and any one. */
FOUNDATION_EXPORT
@interface NSPropertySpecifier : NSScriptObjectSpecifier
@end

FOUNDATION_EXPORT
@interface NSMiddleSpecifier : NSScriptObjectSpecifier
@end

FOUNDATION_EXPORT
@interface NSRandomSpecifier : NSScriptObjectSpecifier
@end

NS_ASSUME_NONNULL_END

#endif
