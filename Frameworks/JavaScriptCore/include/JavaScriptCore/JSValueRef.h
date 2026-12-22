#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JSBase.h>
#include <JavaScriptCore/WebKitAvailability.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

typedef enum {
    kJSTypeUndefined,
    kJSTypeNull,
    kJSTypeBoolean,
    kJSTypeNumber,
    kJSTypeString,
    kJSTypeObject,
    kJSTypeSymbol API_AVAILABLE(macos(10.15), ios(13.0)),
    kJSTypeBigInt API_AVAILABLE(macos(15.0), ios(18.0))
} JSType;

typedef enum {
    kJSTypedArrayTypeInt8Array,
    kJSTypedArrayTypeInt16Array,
    kJSTypedArrayTypeInt32Array,
    kJSTypedArrayTypeUint8Array,
    kJSTypedArrayTypeUint8ClampedArray,
    kJSTypedArrayTypeUint16Array,
    kJSTypedArrayTypeUint32Array,
    kJSTypedArrayTypeFloat32Array,
    kJSTypedArrayTypeFloat64Array,
    kJSTypedArrayTypeArrayBuffer,
    kJSTypedArrayTypeNone,
    kJSTypedArrayTypeBigInt64Array,
    kJSTypedArrayTypeBigUint64Array
} JSTypedArrayType API_AVAILABLE(macos(10.12), ios(10.0));

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) JSRelationCondition : uint32_t;
typedef enum JSRelationCondition JSRelationCondition;

enum API_AVAILABLE(macos(15.0), ios(18.0)) JSRelationCondition : uint32_t {
    kJSRelationConditionUndefined,
    kJSRelationConditionEqual,
    kJSRelationConditionGreaterThan,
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
__attribute__((visibility("default"))) JSType JSValueGetType(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) JSType JSValueGetType(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsUndefined(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsUndefined(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsNull(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsNull(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsBoolean(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsBoolean(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsNumber(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsNumber(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsString(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsString(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsSymbol(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) API_AVAILABLE(macos(10.15), ios(13.0));
#else
__attribute__((visibility("default"))) bool JSValueIsSymbol(JSContextRef ctx, JSValueRef value) API_AVAILABLE(macos(10.15), ios(13.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsBigInt(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) bool JSValueIsBigInt(JSContextRef ctx, JSValueRef value) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsObject(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueIsObject(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsObjectOfClass(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSClassRef _Null_unspecified jsClass);
#else
__attribute__((visibility("default"))) bool JSValueIsObjectOfClass(JSContextRef ctx, JSValueRef value, JSClassRef jsClass);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsArray(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) API_AVAILABLE(macos(10.11), ios(9.0));
#else
__attribute__((visibility("default"))) bool JSValueIsArray(JSContextRef ctx, JSValueRef value) API_AVAILABLE(macos(10.11), ios(9.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsDate(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) API_AVAILABLE(macos(10.11), ios(9.0));
#else
__attribute__((visibility("default"))) bool JSValueIsDate(JSContextRef ctx, JSValueRef value) API_AVAILABLE(macos(10.11), ios(9.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSTypedArrayType JSValueGetTypedArrayType(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception) API_AVAILABLE(macos(10.12), ios(10.0));
#else
__attribute__((visibility("default"))) JSTypedArrayType JSValueGetTypedArrayType(JSContextRef ctx, JSValueRef value, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsEqual(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified a, JSValueRef _Null_unspecified b, JSValueRef _Null_unspecified * _Null_unspecified exception);
#else
__attribute__((visibility("default"))) bool JSValueIsEqual(JSContextRef ctx, JSValueRef a, JSValueRef b, JSValueRef *exception);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsStrictEqual(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified a, JSValueRef _Null_unspecified b);
#else
__attribute__((visibility("default"))) bool JSValueIsStrictEqual(JSContextRef ctx, JSValueRef a, JSValueRef b);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueIsInstanceOfConstructor(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSObjectRef _Null_unspecified constructor, JSValueRef _Null_unspecified * _Null_unspecified exception);
#else
__attribute__((visibility("default"))) bool JSValueIsInstanceOfConstructor(JSContextRef ctx, JSValueRef value, JSObjectRef constructor, JSValueRef *exception);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSRelationCondition JSValueCompare(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, JSValueRef _Nonnull right, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSRelationCondition JSValueCompare(JSContextRef ctx, JSValueRef left, JSValueRef right, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, int64_t right, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareInt64(JSContextRef ctx, JSValueRef left, int64_t right, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareUInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, uint64_t right, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareUInt64(JSContextRef ctx, JSValueRef left, uint64_t right, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareDouble(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, double right, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSRelationCondition JSValueCompareDouble(JSContextRef ctx, JSValueRef left, double right, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeUndefined(JSContextRef _Null_unspecified ctx);
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeUndefined(JSContextRef ctx);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeNull(JSContextRef _Null_unspecified ctx);
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeNull(JSContextRef ctx);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeBoolean(JSContextRef _Null_unspecified ctx, bool boolean);
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeBoolean(JSContextRef ctx, bool boolean);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeNumber(JSContextRef _Null_unspecified ctx, double number);
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeNumber(JSContextRef ctx, double number);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeString(JSContextRef _Null_unspecified ctx, JSStringRef _Null_unspecified string);
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeString(JSContextRef ctx, JSStringRef string);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeSymbol(JSContextRef _Null_unspecified ctx, JSStringRef _Null_unspecified description) API_AVAILABLE(macos(10.15), ios(13.0));
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeSymbol(JSContextRef ctx, JSStringRef description) API_AVAILABLE(macos(10.15), ios(13.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Nonnull JSBigIntCreateWithDouble(JSContextRef _Nonnull ctx, double value, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSValueRef JSBigIntCreateWithDouble(JSContextRef ctx, double value, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Nonnull JSBigIntCreateWithInt64(JSContextRef _Nonnull ctx, int64_t integer, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSValueRef JSBigIntCreateWithInt64(JSContextRef ctx, int64_t integer, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Nonnull JSBigIntCreateWithUInt64(JSContextRef _Nonnull ctx, uint64_t integer, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSValueRef JSBigIntCreateWithUInt64(JSContextRef ctx, uint64_t integer, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Nonnull JSBigIntCreateWithString(JSContextRef _Nonnull ctx, JSStringRef _Nonnull string, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) JSValueRef JSBigIntCreateWithString(JSContextRef ctx, JSStringRef string, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSValueRef _Null_unspecified JSValueMakeFromJSONString(JSContextRef _Null_unspecified ctx, JSStringRef _Null_unspecified string) API_AVAILABLE(macos(10.7), ios(7.0));
#else
__attribute__((visibility("default"))) JSValueRef JSValueMakeFromJSONString(JSContextRef ctx, JSStringRef string) API_AVAILABLE(macos(10.7), ios(7.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSStringRef _Null_unspecified JSValueCreateJSONString(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, unsigned int indent, JSValueRef _Null_unspecified * _Null_unspecified exception) API_AVAILABLE(macos(10.7), ios(7.0));
#else
__attribute__((visibility("default"))) JSStringRef JSValueCreateJSONString(JSContextRef ctx, JSValueRef value, unsigned int indent, JSValueRef *exception) API_AVAILABLE(macos(10.7), ios(7.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) bool JSValueToBoolean(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) bool JSValueToBoolean(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) double JSValueToNumber(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception);
#else
__attribute__((visibility("default"))) double JSValueToNumber(JSContextRef ctx, JSValueRef value, JSValueRef *exception);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) int32_t JSValueToInt32(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) int32_t JSValueToInt32(JSContextRef ctx, JSValueRef value, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) uint32_t JSValueToUInt32(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) uint32_t JSValueToUInt32(JSContextRef ctx, JSValueRef value, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) int64_t JSValueToInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) int64_t JSValueToInt64(JSContextRef ctx, JSValueRef value, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) uint64_t JSValueToUInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) API_AVAILABLE(macos(15.0), ios(18.0));
#else
__attribute__((visibility("default"))) uint64_t JSValueToUInt64(JSContextRef ctx, JSValueRef value, JSValueRef *exception) API_AVAILABLE(macos(15.0), ios(18.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSStringRef _Null_unspecified JSValueToStringCopy(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception);
#else
__attribute__((visibility("default"))) JSStringRef JSValueToStringCopy(JSContextRef ctx, JSValueRef value, JSValueRef *exception);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) JSObjectRef _Null_unspecified JSValueToObject(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception);
#else
__attribute__((visibility("default"))) JSObjectRef JSValueToObject(JSContextRef ctx, JSValueRef value, JSValueRef *exception);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) void JSValueProtect(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) void JSValueProtect(JSContextRef ctx, JSValueRef value);
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) void JSValueUnprotect(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value);
#else
__attribute__((visibility("default"))) void JSValueUnprotect(JSContextRef ctx, JSValueRef value);
#endif

#ifdef __cplusplus
}
#endif
