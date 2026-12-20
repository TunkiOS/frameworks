#pragma once
#import <Foundation/NSObject.h>
#import <Foundation/NSObjCRuntime.h>

#ifdef __OBJC__
@class NSString;
#pragma clang assume_nonnull begin
@interface NSValue : NSObject <NSCopying, NSSecureCoding>
- (void)getValue:(void *)value size:(NSUInteger)size API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
@property (readonly) const char *objCType __attribute__((objc_returns_inner_pointer));
- (instancetype)initWithBytes:(const void *)value objCType:(const char *)type __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder *)coder __attribute__((objc_designated_initializer));
@end

@interface NSValue (NSValueCreation)
+ (NSValue *)valueWithBytes:(const void *)value objCType:(const char *)type __attribute__((swift_name("value(bytes:objCType:)")));
+ (NSValue *)value:(const void *)value withObjCType:(const char *)type __attribute__((swift_name("value(_:withObjCType:)")));
@end

@interface NSValue (NSValueExtensionMethods)
+ (NSValue *)valueWithNonretainedObject:(nullable id)anObject __attribute__((swift_name("value(nonretainedObject:)")));
@property (nullable, readonly) id nonretainedObjectValue;
+ (NSValue *)valueWithPointer:(nullable const void *)pointer __attribute__((swift_name("value(pointer:)")));
@property (nullable, readonly) void *pointerValue;
- (BOOL)isEqualToValue:(NSValue *)value;
@end

@interface NSValue (NSDeprecated)
- (void)getValue:(void *)value API_DEPRECATED_WITH_REPLACEMENT("getValue:size:", macos(10.0, API_TO_BE_DEPRECATED), ios(2.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED));
@end
/// An immutable numeric value.
@interface NSNumber : NSValue
- (nullable instancetype)initWithCoder:(NSCoder *)coder __attribute__((objc_designated_initializer));
/// Initializes a number from a char value.
- (NSNumber *)initWithChar:(char)value __attribute__((objc_designated_initializer));
/// Initializes a number from a unsigned char value.
- (NSNumber *)initWithUnsignedChar:(unsigned char)value __attribute__((objc_designated_initializer));
/// Initializes a number from a short value.
- (NSNumber *)initWithShort:(short)value __attribute__((objc_designated_initializer));
/// Initializes a number from a unsigned short value.
- (NSNumber *)initWithUnsignedShort:(unsigned short)value __attribute__((objc_designated_initializer));
/// Initializes a number from a int value.
- (NSNumber *)initWithInt:(int)value __attribute__((objc_designated_initializer));
/// Initializes a number from a unsigned int value.
- (NSNumber *)initWithUnsignedInt:(unsigned int)value __attribute__((objc_designated_initializer));
/// Initializes a number from a long value.
- (NSNumber *)initWithLong:(long)value __attribute__((objc_designated_initializer));
/// Initializes a number from a unsigned long value.
- (NSNumber *)initWithUnsignedLong:(unsigned long)value __attribute__((objc_designated_initializer));
/// Initializes a number from a long long value.
- (NSNumber *)initWithLongLong:(long long)value __attribute__((objc_designated_initializer));
/// Initializes a number from a unsigned long long value.
- (NSNumber *)initWithUnsignedLongLong:(unsigned long long)value __attribute__((objc_designated_initializer));
/// Initializes a number from a float value.
- (NSNumber *)initWithFloat:(float)value __attribute__((objc_designated_initializer));
/// Initializes a number from a double value.
- (NSNumber *)initWithDouble:(double)value __attribute__((objc_designated_initializer));
/// Initializes a number from a BOOL value.
- (NSNumber *)initWithBool:(BOOL)value __attribute__((objc_designated_initializer));
/// Initializes a number from a NSInteger value.
- (NSNumber *)initWithInteger:(NSInteger)value API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0)) __attribute__((objc_designated_initializer));
/// Initializes a number from a NSUInteger value.
- (NSNumber *)initWithUnsignedInteger:(NSUInteger)value API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0)) __attribute__((objc_designated_initializer));

/// Returns the number converted to char.
@property (readonly) char charValue;
/// Returns the number converted to unsigned char.
@property (readonly) unsigned char unsignedCharValue;
/// Returns the number converted to short.
@property (readonly) short shortValue;
/// Returns the number converted to unsigned short.
@property (readonly) unsigned short unsignedShortValue;
/// Returns the number converted to int.
@property (readonly) int intValue;
/// Returns the number converted to unsigned int.
@property (readonly) unsigned int unsignedIntValue;
/// Returns the number converted to long.
@property (readonly) long longValue;
/// Returns the number converted to unsigned long.
@property (readonly) unsigned long unsignedLongValue;
/// Returns the number converted to long long.
@property (readonly) long long longLongValue;
/// Returns the number converted to unsigned long long.
@property (readonly) unsigned long long unsignedLongLongValue;
/// Returns the number converted to float.
@property (readonly) float floatValue;
/// Returns the number converted to double.
@property (readonly) double doubleValue;
/// Returns the number converted to BOOL.
@property (readonly) BOOL boolValue;
/// Returns the number converted to NSInteger.
@property (readonly) NSInteger integerValue API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Returns the number converted to NSUInteger.
@property (readonly) NSUInteger unsignedIntegerValue API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Returns the textual form of the number.
@property (readonly, copy) NSString *stringValue;
/// Compares two numeric values.
- (NSComparisonResult)compare:(NSNumber *)otherNumber;
/// Tests numeric equality.
- (BOOL)isEqualToNumber:(NSNumber *)number;
/// Formats the value for the supplied locale.
- (NSString *)descriptionWithLocale:(nullable id)locale;
@end

@interface NSNumber (NSNumberCreation)
/// Creates a number from a char value.
+ (NSNumber *)numberWithChar:(char)value;
/// Creates a number from a unsigned char value.
+ (NSNumber *)numberWithUnsignedChar:(unsigned char)value;
/// Creates a number from a short value.
+ (NSNumber *)numberWithShort:(short)value;
/// Creates a number from a unsigned short value.
+ (NSNumber *)numberWithUnsignedShort:(unsigned short)value;
/// Creates a number from a int value.
+ (NSNumber *)numberWithInt:(int)value;
/// Creates a number from a unsigned int value.
+ (NSNumber *)numberWithUnsignedInt:(unsigned int)value;
/// Creates a number from a long value.
+ (NSNumber *)numberWithLong:(long)value;
/// Creates a number from a unsigned long value.
+ (NSNumber *)numberWithUnsignedLong:(unsigned long)value;
/// Creates a number from a long long value.
+ (NSNumber *)numberWithLongLong:(long long)value;
/// Creates a number from a unsigned long long value.
+ (NSNumber *)numberWithUnsignedLongLong:(unsigned long long)value;
/// Creates a number from a float value.
+ (NSNumber *)numberWithFloat:(float)value;
/// Creates a number from a double value.
+ (NSNumber *)numberWithDouble:(double)value;
/// Creates a number from a BOOL value.
+ (NSNumber *)numberWithBool:(BOOL)value;
/// Creates a number from a NSInteger value.
+ (NSNumber *)numberWithInteger:(NSInteger)value API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Creates a number from a NSUInteger value.
+ (NSNumber *)numberWithUnsignedInteger:(NSUInteger)value API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
@end

#pragma clang assume_nonnull end
#endif
