#pragma once
#include <os/availability.h>
#include <IOKit/hid/IOHIDKeys.h>
#include <IOKit/IOTypes.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __IOHIDDevice;
typedef struct __IOHIDDevice *IOHIDDeviceRef;
struct __attribute__((objc_bridge(id))) __IOHIDElement;
typedef struct __IOHIDElement *IOHIDElementRef;
struct __attribute__((objc_bridge(id))) __IOHIDValue;
typedef struct __IOHIDValue *IOHIDValueRef;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOHIDTransactionDirectionType : uint32_t;
typedef enum IOHIDTransactionDirectionType IOHIDTransactionDirectionType;

enum IOHIDTransactionDirectionType : uint32_t {
    kIOHIDTransactionDirectionTypeInput,
    kIOHIDTransactionDirectionTypeOutput
};
#else
typedef uint32_t IOHIDTransactionDirectionType;

enum {
    kIOHIDTransactionDirectionTypeInput,
    kIOHIDTransactionDirectionTypeOutput
};
#endif
static const IOOptionBits kIOHIDTransactionOptionDefaultOutputValue = 1;
typedef void (*IOHIDCallback)(void * _Nullable, IOReturn, void * _Nullable);
typedef void (*IOHIDReportCallback)(void * _Nullable, IOReturn, void * _Nullable, IOHIDReportType, uint32_t, uint8_t * _Nonnull, CFIndex);
typedef void (*IOHIDReportWithTimeStampCallback)(void * _Nullable, IOReturn, void * _Nullable, IOHIDReportType, uint32_t, uint8_t * _Nonnull, CFIndex, uint64_t);
typedef void (*IOHIDValueCallback)(void * _Nullable, IOReturn, void * _Nullable, IOHIDValueRef _Nonnull);
typedef void (*IOHIDValueMultipleCallback)(void * _Nullable, IOReturn, void * _Nullable, CFDictionaryRef _Nonnull);
typedef void (*IOHIDDeviceCallback)(void * _Nullable, IOReturn, void * _Nullable, IOHIDDeviceRef _Nonnull);

#ifdef __cplusplus
}
#endif
