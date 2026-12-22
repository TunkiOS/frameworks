#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreGraphics/CGGeometry.h>

@class JSContext;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A value of a script, and the ways to and from the program's objects.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface JSValue : NSObject
/// The context that the value belongs to.
@property (readonly, strong) JSContext * _Null_unspecified context;
/// Makes a value from an object, such as a string, number, array, dictionary, block or any other.
+ (JSValue * _Null_unspecified)valueWithObject:(id _Null_unspecified)value inContext:(JSContext * _Null_unspecified)context;
/// Makes true or false.
+ (JSValue * _Null_unspecified)valueWithBool:(BOOL)value inContext:(JSContext * _Null_unspecified)context;
/// Makes a number.
+ (JSValue * _Null_unspecified)valueWithDouble:(double)value inContext:(JSContext * _Null_unspecified)context;
/// Makes a number from one with a sign.
+ (JSValue * _Null_unspecified)valueWithInt32:(int32_t)value inContext:(JSContext * _Null_unspecified)context;
/// Makes a number from one with no sign.
+ (JSValue * _Null_unspecified)valueWithUInt32:(uint32_t)value inContext:(JSContext * _Null_unspecified)context;
/// Makes an empty object.
+ (JSValue * _Null_unspecified)valueWithNewObjectInContext:(JSContext * _Null_unspecified)context;
/// Makes an empty array.
+ (JSValue * _Null_unspecified)valueWithNewArrayInContext:(JSContext * _Null_unspecified)context;
/// Makes a regular expression.
+ (JSValue * _Null_unspecified)valueWithNewRegularExpressionFromPattern:(NSString * _Null_unspecified)pattern flags:(NSString * _Null_unspecified)flags inContext:(JSContext * _Null_unspecified)context;
/// Makes an error with a message.
+ (JSValue * _Null_unspecified)valueWithNewErrorFromMessage:(NSString * _Null_unspecified)message inContext:(JSContext * _Null_unspecified)context;
/// Makes a promise. The block gets the functions that settle it.
+ (JSValue * _Null_unspecified)valueWithNewPromiseInContext:(JSContext * _Null_unspecified)context fromExecutor:(void (^ _Null_unspecified)(JSValue * _Null_unspecified __strong, JSValue * _Null_unspecified))callback API_AVAILABLE(macos(10.15), ios(13.0));
/// Makes a promise that was kept.
+ (JSValue * _Null_unspecified)valueWithNewPromiseResolvedWithResult:(id _Null_unspecified)result inContext:(JSContext * _Null_unspecified)context API_AVAILABLE(macos(10.15), ios(13.0));
/// Makes a promise that was broken.
+ (JSValue * _Null_unspecified)valueWithNewPromiseRejectedWithReason:(id _Null_unspecified)reason inContext:(JSContext * _Null_unspecified)context API_AVAILABLE(macos(10.15), ios(13.0));
/// Makes a symbol with a description.
+ (JSValue * _Null_unspecified)valueWithNewSymbolFromDescription:(NSString * _Null_unspecified)description inContext:(JSContext * _Null_unspecified)context API_AVAILABLE(macos(10.15), ios(13.0));
/// Makes a BigInt from its digits.
+ (nullable JSValue *)valueWithNewBigIntFromString:(nonnull NSString *)string inContext:(nonnull JSContext *)context API_AVAILABLE(macos(15.0), ios(18.0));
/// Makes a BigInt from a whole number with a sign.
+ (nullable JSValue *)valueWithNewBigIntFromInt64:(int64_t)int64 inContext:(nonnull JSContext *)context API_AVAILABLE(macos(15.0), ios(18.0));
/// Makes a BigInt from a whole number with no sign.
+ (nullable JSValue *)valueWithNewBigIntFromUInt64:(uint64_t)uint64 inContext:(nonnull JSContext *)context API_AVAILABLE(macos(15.0), ios(18.0));
/// Makes a BigInt from a number, which must be whole.
+ (nullable JSValue *)valueWithNewBigIntFromDouble:(double)value inContext:(nonnull JSContext *)context API_AVAILABLE(macos(15.0), ios(18.0));
/// The value null.
+ (JSValue * _Null_unspecified)valueWithNullInContext:(JSContext * _Null_unspecified)context;
/// The value undefined.
+ (JSValue * _Null_unspecified)valueWithUndefinedInContext:(JSContext * _Null_unspecified)context;
/// The object that fits the value best.
- (id _Null_unspecified)toObject;
/// The object that fits the value best, if it is of a class, or nil.
- (id _Null_unspecified)toObjectOfClass:(Class _Null_unspecified)expectedClass;
/// Whether a script would take the value as true.
- (BOOL)toBool;
/// The value as a number.
- (double)toDouble;
/// The value as a 32-bit whole number with a sign.
- (int32_t)toInt32;
/// The value as a 32-bit whole number with no sign.
- (uint32_t)toUInt32;
/// The value as a 64-bit whole number with a sign.
- (int64_t)toInt64 API_AVAILABLE(macos(15.0), ios(18.0));
/// The value as a 64-bit whole number with no sign.
- (uint64_t)toUInt64 API_AVAILABLE(macos(15.0), ios(18.0));
/// The value as a number object.
- (NSNumber * _Null_unspecified)toNumber;
/// The value as text.
- (NSString * _Null_unspecified)toString;
/// The value as a date, from milliseconds since 1970.
- (NSDate * _Null_unspecified)toDate;
/// The value as an array, with each element made into an object.
- (NSArray * _Null_unspecified)toArray;
/// The value as a dictionary of its properties.
- (NSDictionary * _Null_unspecified)toDictionary;
/// Whether the value is undefined.
@property (readonly) BOOL isUndefined;
/// Whether the value is null.
@property (readonly) BOOL isNull;
/// Whether the value is true or false.
@property (readonly) BOOL isBoolean;
/// Whether the value is a number.
@property (readonly) BOOL isNumber;
/// Whether the value is a string.
@property (readonly) BOOL isString;
/// Whether the value is an object.
@property (readonly) BOOL isObject;
/// Whether the value is an array.
@property (readonly) BOOL isArray API_AVAILABLE(ios(9.0), macos(10.11));
/// Whether the value is a date.
@property (readonly) BOOL isDate API_AVAILABLE(ios(9.0), macos(10.11));
/// Whether the value is a symbol.
@property (readonly) BOOL isSymbol API_AVAILABLE(ios(13.0), macos(10.15));
/// Whether the value is a BigInt.
@property (readonly) BOOL isBigInt API_AVAILABLE(ios(18.0), macos(15.0));
/// What `instanceof` says about the value and a constructor.
- (BOOL)isInstanceOf:(id _Null_unspecified)value;
/// What `===` says about the value and another.
- (BOOL)isEqualToObject:(id _Null_unspecified)value;
/// What `==` says about the value and another.
- (BOOL)isEqualWithTypeCoercionToObject:(id _Null_unspecified)value;
/// How the value compares to another.
- (JSRelationCondition)compareJSValue:(nonnull JSValue *)other API_AVAILABLE(macos(15.0), ios(18.0));
/// How the value compares to a whole number with a sign.
- (JSRelationCondition)compareInt64:(int64_t)other API_AVAILABLE(macos(15.0), ios(18.0));
/// How the value compares to a whole number with no sign.
- (JSRelationCondition)compareUInt64:(uint64_t)other API_AVAILABLE(macos(15.0), ios(18.0));
/// How the value compares to a number.
- (JSRelationCondition)compareDouble:(double)other API_AVAILABLE(macos(15.0), ios(18.0));
/// Calls the value as a function.
- (JSValue * _Null_unspecified)callWithArguments:(NSArray * _Null_unspecified)arguments;
/// Makes an object with the value as its constructor.
- (JSValue * _Null_unspecified)constructWithArguments:(NSArray * _Null_unspecified)arguments;
/// Calls a method of the value.
- (JSValue * _Null_unspecified)invokeMethod:(NSString * _Null_unspecified)method withArguments:(NSArray * _Null_unspecified)arguments;
@end

/// Structures as objects with the same fields.
@interface JSValue(StructSupport)
/// An object with `x` and `y`.
+ (JSValue * _Null_unspecified)valueWithPoint:(CGPoint)point inContext:(JSContext * _Null_unspecified)context;
/// An object with `location` and `length`.
+ (JSValue * _Null_unspecified)valueWithRange:(NSRange)range inContext:(JSContext * _Null_unspecified)context;
/// An object with `x`, `y`, `width` and `height`.
+ (JSValue * _Null_unspecified)valueWithRect:(CGRect)rect inContext:(JSContext * _Null_unspecified)context;
/// An object with `width` and `height`.
+ (JSValue * _Null_unspecified)valueWithSize:(CGSize)size inContext:(JSContext * _Null_unspecified)context;
/// The point from `x` and `y`.
- (CGPoint)toPoint;
/// The range from `location` and `length`.
- (NSRange)toRange;
/// The rectangle from `x`, `y`, `width` and `height`.
- (CGRect)toRect;
/// The size from `width` and `height`.
- (CGSize)toSize;
@end

/// The name of a property: a string, or in later systems any object that can be a key.
typedef id _Null_unspecified JSValueProperty;

/// Properties of an object.
@interface JSValue(PropertyAccess)
/// A property's value, or undefined.
- (JSValue * _Null_unspecified)valueForProperty:(JSValueProperty)property;
/// Sets a property.
- (void)setValue:(id _Null_unspecified)value forProperty:(JSValueProperty)property;
/// Deletes a property, and returns whether that worked.
- (BOOL)deleteProperty:(JSValueProperty)property;
/// Whether the value or its prototypes have a property.
- (BOOL)hasProperty:(JSValueProperty)property;
/// Adds or changes a property, as `Object.defineProperty` does.
- (void)defineProperty:(JSValueProperty)property descriptor:(id _Null_unspecified)descriptor;
/// The element at an index, or undefined.
- (JSValue * _Null_unspecified)valueAtIndex:(NSUInteger)index;
/// Sets the element at an index.
- (void)setValue:(id _Null_unspecified)value atIndex:(NSUInteger)index;
@end

/// Properties as subscripts.
@interface JSValue(SubscriptSupport)
/// A property's value.
- (JSValue * _Null_unspecified)objectForKeyedSubscript:(id _Null_unspecified)key;
/// The element at an index.
- (JSValue * _Null_unspecified)objectAtIndexedSubscript:(NSUInteger)index;
/// Sets a property.
- (void)setObject:(id _Null_unspecified)object forKeyedSubscript:(id _Null_unspecified)key;
/// Sets the element at an index.
- (void)setObject:(id _Null_unspecified)object atIndexedSubscript:(NSUInteger)index;
@end

/// The way to and from the C functions.
@interface JSValue(JSValueRefSupport)
/// The object for a value of the C functions.
+ (JSValue * _Null_unspecified)valueWithJSValueRef:(JSValueRef _Null_unspecified)value inContext:(JSContext * _Null_unspecified)context;
/// The value for the C functions.
@property (readonly) JSValueRef _Null_unspecified JSValueRef;
@end

/// Whether the property can be changed.
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorWritableKey;
/// Whether the property is listed.
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorEnumerableKey;
/// Whether the property can be deleted or defined again.
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorConfigurableKey;
/// The value.
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorValueKey;
/// The function that gives the value.
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorGetKey;
/// The function that takes a new value.
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorSetKey;
#endif

#ifdef __cplusplus
}
#endif
