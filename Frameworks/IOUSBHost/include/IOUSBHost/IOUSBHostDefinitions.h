#pragma once
#include <os/availability.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/IOMessage.h>
#include <IOKit/usb/AppleUSBDefinitions.h>

typedef void (^IOUSBHostCompletionHandler)(IOReturn, NSUInteger);
typedef uint64_t IOUSBHostTime;

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((packed)) IOUSBHostIsochronousFrame {
    IOReturn status;
    uint32_t requestCount;
    uint32_t completeCount;
    uint32_t reserved;
    IOUSBHostTime timeStamp;
};
typedef struct IOUSBHostIsochronousFrame IOUSBHostIsochronousFrame API_DEPRECATED("No longer supported.", macos(10.15, 100000));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOUSBHostIsochronousTransferOptions : UInt32;
typedef enum IOUSBHostIsochronousTransferOptions IOUSBHostIsochronousTransferOptions;

enum IOUSBHostIsochronousTransferOptions : UInt32 {
    IOUSBHostIsochronousTransferOptionsNone = 0
};
#else
typedef UInt32 IOUSBHostIsochronousTransferOptions;

enum {
    IOUSBHostIsochronousTransferOptionsNone = 0
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOUSBHostIsochronousTransactionOptions : UInt32;
typedef enum IOUSBHostIsochronousTransactionOptions IOUSBHostIsochronousTransactionOptions;

enum IOUSBHostIsochronousTransactionOptions : UInt32 {
    IOUSBHostIsochronousTransactionOptionsNone = 0,
    IOUSBHostIsochronousTransactionOptionsWrap = (1 << 0)
};
#else
typedef UInt32 IOUSBHostIsochronousTransactionOptions;

enum {
    IOUSBHostIsochronousTransactionOptionsNone = 0,
    IOUSBHostIsochronousTransactionOptionsWrap = (1 << 0)
};
#endif

struct __attribute__((packed)) IOUSBHostIsochronousTransaction {
    IOReturn status;
    uint32_t requestCount;
    uint32_t offset;
    uint32_t completeCount;
    IOUSBHostTime timeStamp;
    IOUSBHostIsochronousTransactionOptions options;
};
typedef struct IOUSBHostIsochronousTransaction IOUSBHostIsochronousTransaction;
typedef void (^IOUSBHostIsochronousCompletionHandler)(IOReturn, IOUSBHostIsochronousFrame * _Nonnull);
typedef void (^IOUSBHostIsochronousTransactionCompletionHandler)(IOReturn, IOUSBHostIsochronousTransaction * _Nonnull);
extern const NSErrorDomain _Nonnull IOUSBHostErrorDomain;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOUSBHostAbortOption : NSUInteger;
typedef enum IOUSBHostAbortOption IOUSBHostAbortOption;

enum IOUSBHostAbortOption : NSUInteger {
    IOUSBHostAbortOptionAsynchronous = 0,
    IOUSBHostAbortOptionSynchronous
};
#else
typedef NSUInteger IOUSBHostAbortOption;

enum {
    IOUSBHostAbortOptionAsynchronous = 0,
    IOUSBHostAbortOptionSynchronous
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOUSBHostObjectInitOptions : NSUInteger;
typedef enum IOUSBHostObjectInitOptions IOUSBHostObjectInitOptions;

enum IOUSBHostObjectInitOptions : NSUInteger {
    IOUSBHostObjectInitOptionsNone = 0,
    IOUSBHostObjectInitOptionsDeviceCapture = (1 << 0),
    IOUSBHostObjectInitOptionsDeviceSeize = (1 << 1)
};
#else
typedef NSUInteger IOUSBHostObjectInitOptions;

enum {
    IOUSBHostObjectInitOptionsNone = 0,
    IOUSBHostObjectInitOptionsDeviceCapture = (1 << 0),
    IOUSBHostObjectInitOptionsDeviceSeize = (1 << 1)
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOUSBHostObjectDestroyOptions : NSUInteger;
typedef enum IOUSBHostObjectDestroyOptions IOUSBHostObjectDestroyOptions;

enum IOUSBHostObjectDestroyOptions : NSUInteger {
    IOUSBHostObjectDestroyOptionsNone = 0,
    IOUSBHostObjectDestroyOptionsDeviceSurrender = (1 << 0)
};
#else
typedef NSUInteger IOUSBHostObjectDestroyOptions;

enum {
    IOUSBHostObjectDestroyOptionsNone = 0,
    IOUSBHostObjectDestroyOptionsDeviceSurrender = (1 << 0)
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOUSBHostObjectDataOptions : NSUInteger;
typedef enum IOUSBHostObjectDataOptions IOUSBHostObjectDataOptions;

enum IOUSBHostObjectDataOptions : NSUInteger {
    IOUSBHostObjectDataOptionsNone = 0,
    IOUSBHostObjectDataOptionsKernelUserShared = (1 << 0)
};
#else
typedef NSUInteger IOUSBHostObjectDataOptions;

enum {
    IOUSBHostObjectDataOptionsNone = 0,
    IOUSBHostObjectDataOptionsKernelUserShared = (1 << 0)
};
#endif
#ifdef __OBJC__
typedef NSString *IOUSBHostMatchingPropertyKey __attribute__((swift_wrapper(enum)));
#else
typedef int *IOUSBHostMatchingPropertyKey __attribute__((swift_wrapper(enum)));
#endif
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyVendorID;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyProductID;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyProductIDMask;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyProductIDArray;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyInterfaceNumber;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyConfigurationValue;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyDeviceReleaseNumber;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyInterfaceClass;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyInterfaceSubClass;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyInterfaceProtocol;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyProductIDMask;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyDeviceClass;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyDeviceSubClass;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyDeviceProtocol;
extern IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeySpeed;
#ifdef __OBJC__
typedef NSString *IOUSBHostPropertyKey;
#else
typedef int *IOUSBHostPropertyKey;
#endif
extern IOUSBHostPropertyKey _Nonnull IOUSBHostPropertyKeyLocationID;
#ifdef __OBJC__
typedef NSString *IOUSBHostDevicePropertyKey __attribute__((swift_wrapper(enum)));
#else
typedef int *IOUSBHostDevicePropertyKey __attribute__((swift_wrapper(enum)));
#endif
extern IOUSBHostDevicePropertyKey _Nonnull IOUSBHostDevicePropertyKeyVendorString;
extern IOUSBHostDevicePropertyKey _Nonnull IOUSBHostDevicePropertyKeySerialNumberString;
extern IOUSBHostDevicePropertyKey _Nonnull IOUSBHostDevicePropertyKeyContainerID;
extern IOUSBHostDevicePropertyKey _Nonnull IOUSBHostDevicePropertyKeyCurrentConfiguration;
#ifdef __OBJC__
typedef NSString *IOUSBHostInterfacePropertyKey __attribute__((swift_wrapper(enum)));
#else
typedef int *IOUSBHostInterfacePropertyKey __attribute__((swift_wrapper(enum)));
#endif
extern IOUSBHostInterfacePropertyKey _Nonnull IOUSBHostInterfacePropertyKeyAlternateSetting;
extern const NSTimeInterval IOUSBHostDefaultControlCompletionTimeout;

#ifdef __cplusplus
}
#endif
