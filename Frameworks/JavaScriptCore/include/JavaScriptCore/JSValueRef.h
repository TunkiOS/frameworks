#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JSBase.h>
#include <JavaScriptCore/WebKitAvailability.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

/// The type of a value.
typedef enum {
    /// Undefined.
    kJSTypeUndefined,
    /// Null.
    kJSTypeNull,
    /// True or false.
    kJSTypeBoolean,
    /// A number.
    kJSTypeNumber,
    /// A string.
    kJSTypeString,
    /// An object, such as an array or a function.
    kJSTypeObject,
    /// A symbol.
    kJSTypeSymbol API_AVAILABLE(macos(10.15), ios(13.0)),
    /// A BigInt.
    kJSTypeBigInt API_AVAILABLE(macos(15.0), ios(18.0))
} JSType;

/// What a typed array is made of.
typedef enum {
    /// 8-bit numbers with a sign.
    kJSTypedArrayTypeInt8Array,
    /// 16-bit numbers with a sign.
    kJSTypedArrayTypeInt16Array,
    /// 32-bit numbers with a sign.
    kJSTypedArrayTypeInt32Array,
    /// 8-bit numbers with no sign.
    kJSTypedArrayTypeUint8Array,
    /// 8-bit numbers with no sign, where a value outside becomes the nearest one.
    kJSTypedArrayTypeUint8ClampedArray,
    /// 16-bit numbers with no sign.
    kJSTypedArrayTypeUint16Array,
    /// 32-bit numbers with no sign.
    kJSTypedArrayTypeUint32Array,
    /// 32-bit floating point numbers.
    kJSTypedArrayTypeFloat32Array,
    /// 64-bit floating point numbers.
    kJSTypedArrayTypeFloat64Array,
    /// Not an array of numbers but an array buffer.
    kJSTypedArrayTypeArrayBuffer,
    /// It is neither a typed array nor an array buffer.
    kJSTypedArrayTypeNone,
    /// 64-bit whole numbers with a sign, as BigInts.
    kJSTypedArrayTypeBigInt64Array,
    /// 64-bit whole numbers with no sign, as BigInts.
    kJSTypedArrayTypeBigUint64Array
} JSTypedArrayType API_AVAILABLE(macos(10.12), ios(10.0));

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) JSRelationCondition : uint32_t;
typedef enum JSRelationCondition JSRelationCondition;

/// How a value compares to another.
enum API_AVAILABLE(macos(15.0), ios(18.0)) JSRelationCondition : uint32_t {
    /// It can't be compared, or something was thrown.
    kJSRelationConditionUndefined,
    /// It is equal.
    kJSRelationConditionEqual,
    /// It is greater.
    kJSRelationConditionGreaterThan,
    /// It is less.
    kJSRelationConditionLessThan
};
#else

typedef enum {
    kJSRelationConditionUndefined,
    kJSRelationConditionEqual,
    kJSRelationConditionGreaterThan,
    kJSRelationConditionLessThan
} JSRelationCondition API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// The type of a value.
__attribute__((visibility("default"))) JSType JSValueGetType(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) JSType JSValueGetType(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
/// Whether a value is undefined.
__attribute__((visibility("default"))) bool JSValueIsUndefined(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsUndefined(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
/// Whether a value is null.
__attribute__((visibility("default"))) bool JSValueIsNull(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsNull(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
/// Whether a value is true or false.
__attribute__((visibility("default"))) bool JSValueIsBoolean(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsBoolean(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
/// Whether a value is a number.
__attribute__((visibility("default"))) bool JSValueIsNumber(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsNumber(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
/// Whether a value is a string.
__attribute__((visibility("default"))) bool JSValueIsString(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsString(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
/// Whether a value is a symbol.
__attribute__((visibility("default"))) bool JSValueIsSymbol(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) API_AVAILABLE(macos(10.15), ios(13.0));
#else
__attribute__((visibility("default"))) bool JSValueIsSymbol(JSContextRef ctx, JSValueRef value) API_AVAILABLE(macos(10.15), ios(13.0));
#endif
#ifdef __OBJC__
/// Whether a value is a BigInt.
__attribute__((visibility("default"))) bool JSValueIsBigInt(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) bool JSValueIsBigInt(JSContextRef ctx, JSValueRef value) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// Whether a value is an object.
__attribute__((visibility("default"))) bool JSValueIsObject(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsObject(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
/// Whether a value is an object of a class of the program's.
__attribute__((visibility("default"))) bool JSValueIsObjectOfClass(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSClassRef _Null_unspecified jsClass);
#else
__attribute__((visibility("default"))) bool JSValueIsObjectOfClass(JSContextRef ctx, JSValueRef value, JSClassRef jsClass);
#endif
#ifdef __OBJC__
/// Whether a value is an array.
__attribute__((visibility("default"))) bool JSValueIsArray(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) API_AVAILABLE(macos(10.11), ios(9.0));
#else
__attribute__((visibility("default"))) bool JSValueIsArray(JSContextRef ctx, JSValueRef value) API_AVAILABLE(macos(10.11), ios(9.0));
#endif
#ifdef __OBJC__
/// Whether a value is a date.
__attribute__((visibility("default"))) bool JSValueIsDate(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) API_AVAILABLE(macos(10.11), ios(9.0));
#else
__attribute__((visibility("default"))) bool JSValueIsDate(JSContextRef ctx, JSValueRef value) API_AVAILABLE(macos(10.11), ios(9.0));
#endif
#ifdef __OBJC__
/// What kind of typed array a value is, if any.
__attribute__((visibility("default"))) JSTypedArrayType JSValueGetTypedArrayType(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception) API_AVAILABLE(macos(10.12), ios(10.0));
#else
__attribute__((visibility("default"))) JSTypedArrayType JSValueGetTypedArrayType(JSContextRef ctx, JSValueRef value, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
#endif
#ifdef __OBJC__
/// What `==` says about two values.
__attribute__((visibility("default"))) bool JSValueIsEqual(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified a, JSValueRef _Null_unspecified b, JSValueRef _Null_unspecified * _Null_unspecified exception);
#else
__attribute__((visibility("default"))) bool JSValueIsEqual(JSContextRef ctx, JSValueRef a, JSValueRef b, JSValueRef *exception);
#endif
#ifdef __OBJC__
/// What `===` says about two values.
__attribute__((visibility("default"))) bool JSValueIsStrictEqual(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified a, JSValueRef _Null_unspecified b);
#else
__attribute__((visibility("default"))) bool JSValueIsStrictEqual(JSContextRef ctx, JSValueRef a, JSValueRef b);
#endif
#ifdef __OBJC__
/// What `instanceof` says about a value and a constructor.
__attribute__((visibility("default"))) bool JSValueIsInstanceOfConstructor(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSObjectRef _Null_unspecified constructor, JSValueRef _Null_unspecified * _Null_unspecified exception);
#else
__attribute__((visibility("default"))) bool JSValueIsInstanceOfConstructor(JSContextRef ctx, JSValueRef value, JSObjectRef constructor, JSValueRef *exception);
#endif
#ifdef __OBJC__
/// How two values compare.
__attribute__((visibility("default"))) JSRelationCondition JSValueCompare(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, JSValueRef _Nonnull right, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSRelationCondition JSValueCompare(JSContextRef ctx, JSValueRef left, JSValueRef right, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// How a value compares to a whole number with a sign.
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, int64_t right, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareInt64(JSContextRef ctx, JSValueRef left, int64_t right, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// How a value compares to a whole number with no sign.
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareUInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, uint64_t right, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareUInt64(JSContextRef ctx, JSValueRef left, uint64_t right, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// How a value compares to a number.
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareDouble(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, double right, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareDouble(JSContextRef ctx, JSValueRef left, double right, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// The value undefined.
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeUndefined(JSContextRef _Null_unspecified ctx);
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeUndefined(JSContextRef ctx);
#endif
#ifdef __OBJC__
/// The value null.
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeNull(JSContextRef _Null_unspecified ctx);
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeNull(JSContextRef ctx);
#endif
#ifdef __OBJC__
/// The value true or false.
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeBoolean(JSContextRef _Null_unspecified ctx, bool boolean);
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeBoolean(JSContextRef ctx, bool boolean);
#endif
#ifdef __OBJC__
/// Makes a number.
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeNumber(JSContextRef _Null_unspecified ctx, double number);
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeNumber(JSContextRef ctx, double number);
#endif
#ifdef __OBJC__
/// Makes a string value.
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeString(JSContextRef _Null_unspecified ctx, JSStringRef _Null_unspecified string);
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeString(JSContextRef ctx, JSStringRef string);
#endif
#ifdef __OBJC__
/// Makes a new symbol with a description.
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeSymbol(JSContextRef _Null_unspecified ctx, JSStringRef _Null_unspecified description) API_AVAILABLE(macos(10.15), ios(13.0));
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeSymbol(JSContextRef ctx, JSStringRef description) API_AVAILABLE(macos(10.15), ios(13.0));
#endif
#ifdef __OBJC__
/// Makes a BigInt from a number, which must be whole.
__attribute__((visibility("default"))) JSValueRef _Nonnull JSBigIntCreateWithDouble(JSContextRef _Nonnull ctx, double value, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSValueRef JSBigIntCreateWithDouble(JSContextRef ctx, double value, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// Makes a BigInt from a whole number with a sign.
__attribute__((visibility("default"))) JSValueRef _Nonnull JSBigIntCreateWithInt64(JSContextRef _Nonnull ctx, int64_t integer, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSValueRef JSBigIntCreateWithInt64(JSContextRef ctx, int64_t integer, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// Makes a BigInt from a whole number with no sign.
__attribute__((visibility("default"))) JSValueRef _Nonnull JSBigIntCreateWithUInt64(JSContextRef _Nonnull ctx, uint64_t integer, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSValueRef JSBigIntCreateWithUInt64(JSContextRef ctx, uint64_t integer, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// Makes a BigInt from its digits.
__attribute__((visibility("default"))) JSValueRef _Nonnull JSBigIntCreateWithString(JSContextRef _Nonnull ctx, JSStringRef _Nonnull string, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSValueRef JSBigIntCreateWithString(JSContextRef ctx, JSStringRef string, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// Makes a value from JSON, or returns NULL if it isn't valid.
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeFromJSONString(JSContextRef _Null_unspecified ctx, JSStringRef _Null_unspecified string) API_AVAILABLE(macos(10.7), ios(7.0));
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeFromJSONString(JSContextRef ctx, JSStringRef string) API_AVAILABLE(macos(10.7), ios(7.0));
#endif
#ifdef __OBJC__
/// A value as JSON, which the caller releases. The number says how far to indent.
__attribute__((visibility("default"))) JSStringRef _Null_unspecified JSValueCreateJSONString(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, unsigned int indent, JSValueRef _Null_unspecified * _Null_unspecified exception) API_AVAILABLE(macos(10.7), ios(7.0));
#else
__attribute__((visibility("default"))) JSStringRef JSValueCreateJSONString(JSContextRef ctx, JSValueRef value, unsigned int indent, JSValueRef *exception) API_AVAILABLE(macos(10.7), ios(7.0));
#endif
#ifdef __OBJC__
/// Whether a script would take a value as true.
__attribute__((visibility("default"))) bool JSValueToBoolean(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueToBoolean(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
/// A value as a number, or NaN if that throws something.
__attribute__((visibility("default"))) double JSValueToNumber(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception);
#else
__attribute__((visibility("default"))) double JSValueToNumber(JSContextRef ctx, JSValueRef value, JSValueRef *exception);
#endif
#ifdef __OBJC__
/// A value as a 32-bit whole number with a sign.
__attribute__((visibility("default"))) int32_t JSValueToInt32(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) int32_t JSValueToInt32(JSContextRef ctx, JSValueRef value, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// A value as a 32-bit whole number with no sign.
__attribute__((visibility("default"))) uint32_t JSValueToUInt32(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) uint32_t JSValueToUInt32(JSContextRef ctx, JSValueRef value, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// A value as a 64-bit whole number with a sign.
__attribute__((visibility("default"))) int64_t JSValueToInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) int64_t JSValueToInt64(JSContextRef ctx, JSValueRef value, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// A value as a 64-bit whole number with no sign.
__attribute__((visibility("default"))) uint64_t JSValueToUInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) uint64_t JSValueToUInt64(JSContextRef ctx, JSValueRef value, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
/// A value as a string, which the caller releases.
__attribute__((visibility("default"))) JSStringRef _Null_unspecified JSValueToStringCopy(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception);
#else
__attribute__((visibility("default"))) JSStringRef JSValueToStringCopy(JSContextRef ctx, JSValueRef value, JSValueRef *exception);
#endif
#ifdef __OBJC__
/// A value as an object, or NULL if that throws something.
__attribute__((visibility("default"))) JSObjectRef _Null_unspecified JSValueToObject(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception);
#else
__attribute__((visibility("default"))) JSObjectRef JSValueToObject(JSContextRef ctx, JSValueRef value, JSValueRef *exception);
#endif
#ifdef __OBJC__
/// Keeps a value that only the program refers to.
__attribute__((visibility("default"))) void JSValueProtect(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) void JSValueProtect(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
/// Lets go of a value that was kept.
__attribute__((visibility("default"))) void JSValueUnprotect(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) void JSValueUnprotect(JSContextRef ctx, JSValueRef value);
#endif

#ifdef __cplusplus
}
#endif
