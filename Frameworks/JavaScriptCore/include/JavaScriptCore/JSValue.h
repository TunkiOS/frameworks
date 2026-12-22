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

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface JSValue : NSObject
@property (readonly, strong) JSContext * _Null_unspecified context;
+ (JSValue * _Null_unspecified)valueWithObject:(id _Null_unspecified)value inContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithBool:(BOOL)value inContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithDouble:(double)value inContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithInt32:(int32_t)value inContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithUInt32:(uint32_t)value inContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithNewObjectInContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithNewArrayInContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithNewRegularExpressionFromPattern:(NSString * _Null_unspecified)pattern flags:(NSString * _Null_unspecified)flags inContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithNewErrorFromMessage:(NSString * _Null_unspecified)message inContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithNewPromiseInContext:(JSContext * _Null_unspecified)context fromExecutor:(void (^ _Null_unspecified)(JSValue * _Null_unspecified __strong, JSValue * _Null_unspecified))callback API_AVAILABLE(macos(10.15), ios(13.0));
+ (JSValue * _Null_unspecified)valueWithNewPromiseResolvedWithResult:(id _Null_unspecified)result inContext:(JSContext * _Null_unspecified)context API_AVAILABLE(macos(10.15), ios(13.0));
+ (JSValue * _Null_unspecified)valueWithNewPromiseRejectedWithReason:(id _Null_unspecified)reason inContext:(JSContext * _Null_unspecified)context API_AVAILABLE(macos(10.15), ios(13.0));
+ (JSValue * _Null_unspecified)valueWithNewSymbolFromDescription:(NSString * _Null_unspecified)description inContext:(JSContext * _Null_unspecified)context API_AVAILABLE(macos(10.15), ios(13.0));
+ (nullable JSValue *)valueWithNewBigIntFromString:(nonnull NSString *)string inContext:(nonnull JSContext *)context API_AVAILABLE(macos(15.0), ios(18.0));
+ (nullable JSValue *)valueWithNewBigIntFromInt64:(int64_t)int64 inContext:(nonnull JSContext *)context API_AVAILABLE(macos(15.0), ios(18.0));
+ (nullable JSValue *)valueWithNewBigIntFromUInt64:(uint64_t)uint64 inContext:(nonnull JSContext *)context API_AVAILABLE(macos(15.0), ios(18.0));
+ (nullable JSValue *)valueWithNewBigIntFromDouble:(double)value inContext:(nonnull JSContext *)context API_AVAILABLE(macos(15.0), ios(18.0));
+ (JSValue * _Null_unspecified)valueWithNullInContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithUndefinedInContext:(JSContext * _Null_unspecified)context;
- (id _Null_unspecified)toObject;
- (id _Null_unspecified)toObjectOfClass:(Class _Null_unspecified)expectedClass;
- (BOOL)toBool;
- (double)toDouble;
- (int32_t)toInt32;
- (uint32_t)toUInt32;
- (int64_t)toInt64 API_AVAILABLE(macos(15.0), ios(18.0));
- (uint64_t)toUInt64 API_AVAILABLE(macos(15.0), ios(18.0));
- (NSNumber * _Null_unspecified)toNumber;
- (NSString * _Null_unspecified)toString;
- (NSDate * _Null_unspecified)toDate;
- (NSArray * _Null_unspecified)toArray;
- (NSDictionary * _Null_unspecified)toDictionary;
@property (readonly) BOOL isUndefined;
@property (readonly) BOOL isNull;
@property (readonly) BOOL isBoolean;
@property (readonly) BOOL isNumber;
@property (readonly) BOOL isString;
@property (readonly) BOOL isObject;
@property (readonly) BOOL isArray API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly) BOOL isDate API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly) BOOL isSymbol API_AVAILABLE(ios(13.0), macos(10.15));
@property (readonly) BOOL isBigInt API_AVAILABLE(ios(18.0), macos(15.0));
- (BOOL)isInstanceOf:(id _Null_unspecified)value;
- (BOOL)isEqualToObject:(id _Null_unspecified)value;
- (BOOL)isEqualWithTypeCoercionToObject:(id _Null_unspecified)value;
- (JSRelationCondition)compareJSValue:(nonnull JSValue *)other API_AVAILABLE(macos(15.0), ios(18.0));
- (JSRelationCondition)compareInt64:(int64_t)other API_AVAILABLE(macos(15.0), ios(18.0));
- (JSRelationCondition)compareUInt64:(uint64_t)other API_AVAILABLE(macos(15.0), ios(18.0));
- (JSRelationCondition)compareDouble:(double)other API_AVAILABLE(macos(15.0), ios(18.0));
- (JSValue * _Null_unspecified)callWithArguments:(NSArray * _Null_unspecified)arguments;
- (JSValue * _Null_unspecified)constructWithArguments:(NSArray * _Null_unspecified)arguments;
- (JSValue * _Null_unspecified)invokeMethod:(NSString * _Null_unspecified)method withArguments:(NSArray * _Null_unspecified)arguments;
@end

@interface JSValue(StructSupport)
+ (JSValue * _Null_unspecified)valueWithPoint:(CGPoint)point inContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithRange:(NSRange)range inContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithRect:(CGRect)rect inContext:(JSContext * _Null_unspecified)context;
+ (JSValue * _Null_unspecified)valueWithSize:(CGSize)size inContext:(JSContext * _Null_unspecified)context;
- (CGPoint)toPoint;
- (NSRange)toRange;
- (CGRect)toRect;
- (CGSize)toSize;
@end

typedef id _Null_unspecified JSValueProperty;

@interface JSValue(PropertyAccess)
- (JSValue * _Null_unspecified)valueForProperty:(JSValueProperty)property;
- (void)setValue:(id _Null_unspecified)value forProperty:(JSValueProperty)property;
- (BOOL)deleteProperty:(JSValueProperty)property;
- (BOOL)hasProperty:(JSValueProperty)property;
- (void)defineProperty:(JSValueProperty)property descriptor:(id _Null_unspecified)descriptor;
- (JSValue * _Null_unspecified)valueAtIndex:(NSUInteger)index;
- (void)setValue:(id _Null_unspecified)value atIndex:(NSUInteger)index;
@end

@interface JSValue(SubscriptSupport)
- (JSValue * _Null_unspecified)objectForKeyedSubscript:(id _Null_unspecified)key;
- (JSValue * _Null_unspecified)objectAtIndexedSubscript:(NSUInteger)index;
- (void)setObject:(id _Null_unspecified)object forKeyedSubscript:(id _Null_unspecified)key;
- (void)setObject:(id _Null_unspecified)object atIndexedSubscript:(NSUInteger)index;
@end

@interface JSValue(JSValueRefSupport)
+ (JSValue * _Null_unspecified)valueWithJSValueRef:(JSValueRef _Null_unspecified)value inContext:(JSContext * _Null_unspecified)context;
@property (readonly) JSValueRef _Null_unspecified JSValueRef;
@end

__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorWritableKey;
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorEnumerableKey;
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorConfigurableKey;
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorValueKey;
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorGetKey;
__attribute__((visibility("default"))) extern NSString *const _Null_unspecified JSPropertyDescriptorSetKey;
#endif

#ifdef __cplusplus
}
#endif
