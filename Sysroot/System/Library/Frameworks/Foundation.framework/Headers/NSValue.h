/* A C value as an object, and a number as one. See NSValue and NSNumber in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_VALUE_H
#define _SYSROOT_NS_VALUE_H

#include <Foundation/NSObject.h>

@class NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSValue : NSObject <NSCopying, NSSecureCoding>

/* The bytes, of the type an @encode string names. */
- (instancetype)initWithBytes:(const void *)value objCType:(const char *)type NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (void)getValue:(void *)value size:(NSUInteger)size;
@property (readonly) const char *objCType NS_RETURNS_INNER_POINTER;

@end

@interface NSValue (NSValueCreation)
+ (NSValue *)valueWithBytes:(const void *)value objCType:(const char *)type;
+ (NSValue *)value:(const void *)value withObjCType:(const char *)type;
@end

@interface NSValue (NSValueExtensionMethods)

/* An object, which the value does not retain, and a pointer. */
+ (NSValue *)valueWithNonretainedObject:(nullable id)object;
@property (nullable, readonly) id nonretainedObjectValue;
+ (NSValue *)valueWithPointer:(nullable const void *)pointer;
@property (nullable, readonly) void *pointerValue;

- (BOOL)isEqualToValue:(NSValue *)value;

@end

@interface NSValue (NSDeprecated)
/* The bytes, however many the value has: the caller's room has to be enough. */
- (void)getValue:(void *)value;
@end

/* In Swift every initializer is init(value:), told apart by its type. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSNumber : NSValue

- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

- (NSNumber *)initWithBool:(BOOL)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithChar:(char)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithUnsignedChar:(unsigned char)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithShort:(short)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithUnsignedShort:(unsigned short)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithInt:(int)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithUnsignedInt:(unsigned int)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithLong:(long)value NS_DESIGNATED_INITIALIZER NS_SWIFT_UNAVAILABLE("the one for Int is the same");
- (NSNumber *)initWithUnsignedLong:(unsigned long)value NS_DESIGNATED_INITIALIZER NS_SWIFT_UNAVAILABLE("the one for Int is the same");
- (NSNumber *)initWithLongLong:(long long)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithUnsignedLongLong:(unsigned long long)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithInteger:(NSInteger)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithUnsignedInteger:(NSUInteger)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithFloat:(float)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));
- (NSNumber *)initWithDouble:(double)value NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(value:));

@property (readonly) BOOL boolValue;
@property (readonly) char charValue NS_SWIFT_NAME(int8Value);
@property (readonly) unsigned char unsignedCharValue NS_SWIFT_NAME(uint8Value);
@property (readonly) short shortValue NS_SWIFT_NAME(int16Value);
@property (readonly) unsigned short unsignedShortValue NS_SWIFT_NAME(uint16Value);
@property (readonly) int intValue NS_SWIFT_NAME(int32Value);
@property (readonly) unsigned int unsignedIntValue NS_SWIFT_NAME(uint32Value);
@property (readonly) long longValue NS_SWIFT_UNAVAILABLE("intValue is the same");
@property (readonly) unsigned long unsignedLongValue NS_SWIFT_UNAVAILABLE("uintValue is the same");
@property (readonly) long long longLongValue NS_SWIFT_NAME(int64Value);
@property (readonly) unsigned long long unsignedLongLongValue NS_SWIFT_NAME(uint64Value);
@property (readonly) NSInteger integerValue NS_SWIFT_NAME(intValue);
@property (readonly) NSUInteger unsignedIntegerValue NS_SWIFT_NAME(uintValue);
@property (readonly) float floatValue;
@property (readonly) double doubleValue;

@property (readonly, copy) NSString *stringValue;
- (NSString *)descriptionWithLocale:(nullable id)locale;
- (NSComparisonResult)compare:(NSNumber *)other;
- (BOOL)isEqualToNumber:(NSNumber *)other;

@end

/* What the compiler calls for @1, @YES and @(expression). */
@interface NSNumber (NSNumberCreation)
+ (NSNumber *)numberWithBool:(BOOL)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithChar:(char)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithUnsignedChar:(unsigned char)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithShort:(short)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithUnsignedShort:(unsigned short)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithInt:(int)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithUnsignedInt:(unsigned int)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithLong:(long)value NS_SWIFT_UNAVAILABLE("the one for Int is the same");
+ (NSNumber *)numberWithUnsignedLong:(unsigned long)value NS_SWIFT_UNAVAILABLE("the one for Int is the same");
+ (NSNumber *)numberWithLongLong:(long long)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithUnsignedLongLong:(unsigned long long)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithInteger:(NSInteger)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithUnsignedInteger:(NSUInteger)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithFloat:(float)value NS_SWIFT_NAME(init(value:));
+ (NSNumber *)numberWithDouble:(double)value NS_SWIFT_NAME(init(value:));
@end

NS_ASSUME_NONNULL_END

#endif
