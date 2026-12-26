/* Turning one value into another, and maybe back, by a name. See
 * NSValueTransformer in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_VALUETRANSFORMER_H
#define _SYSROOT_NS_VALUETRANSFORMER_H

#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

typedef NSString *NSValueTransformerName NS_TYPED_EXTENSIBLE_ENUM;

/* Those that are always there: of truth values, and of archives. */
FOUNDATION_EXPORT const NSValueTransformerName NSNegateBooleanTransformerName;
FOUNDATION_EXPORT const NSValueTransformerName NSIsNilTransformerName;
FOUNDATION_EXPORT const NSValueTransformerName NSIsNotNilTransformerName;
FOUNDATION_EXPORT const NSValueTransformerName NSUnarchiveFromDataTransformerName;
FOUNDATION_EXPORT const NSValueTransformerName NSKeyedUnarchiveFromDataTransformerName;
FOUNDATION_EXPORT const NSValueTransformerName NSSecureUnarchiveFromDataTransformerName;

FOUNDATION_EXPORT NS_SWIFT_NAME(ValueTransformer)
@interface NSValueTransformer : NSObject

/* By name; a class's own name finds a transformer of that class. */
+ (nullable NSValueTransformer *)valueTransformerForName:(NSValueTransformerName)name;
+ (void)setValueTransformer:(nullable NSValueTransformer *)transformer forName:(NSValueTransformerName)name;
+ (NSArray<NSValueTransformerName> *)valueTransformerNames;

/* For a subclass to give. */
+ (Class)transformedValueClass;
+ (BOOL)allowsReverseTransformation;
- (nullable id)transformedValue:(nullable id)value;
- (nullable id)reverseTransformedValue:(nullable id)value;

@end

/* Archives of objects of the classes a subclass names, and no others. */
FOUNDATION_EXPORT NS_SWIFT_NAME(NSSecureUnarchiveFromDataTransformer)
@interface NSSecureUnarchiveFromDataTransformer : NSValueTransformer
@property (class, readonly, copy) NSArray<Class> *allowedTopLevelClasses;
@end

NS_ASSUME_NONNULL_END

#endif
