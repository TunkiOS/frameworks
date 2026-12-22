#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFPlugInCOM.h>
#include <IOKit/IOTypes.h>
#include <IOKit/IOReturn.h>
#include <IOKit/IOCFPlugIn.h>
#include <IOKit/hid/IOHIDBase.h>
#include <IOKit/hid/IOHIDKeys.h>
#include <IOKit/hid/IOHIDLibObsolete.h>

#ifdef __cplusplus
extern "C" {
#endif

struct IOHIDDeviceDeviceInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*open)(void *, IOOptionBits);
    IOReturn (*close)(void *, IOOptionBits);
    IOReturn (*getProperty)(void *, CFStringRef, CFTypeRef *);
    IOReturn (*setProperty)(void *, CFStringRef, CFTypeRef);
    IOReturn (*getAsyncEventSource)(void *, CFTypeRef *);
    IOReturn (*copyMatchingElements)(void *, CFDictionaryRef, CFArrayRef *, IOOptionBits);
    IOReturn (*setValue)(void *, IOHIDElementRef, IOHIDValueRef, uint32_t, IOHIDValueCallback, void *, IOOptionBits);
    IOReturn (*getValue)(void *, IOHIDElementRef, IOHIDValueRef *, uint32_t, IOHIDValueCallback, void *, IOOptionBits);
    IOReturn (*setInputReportCallback)(void *, uint8_t *, CFIndex, IOHIDReportCallback, void *, IOOptionBits);
    IOReturn (*setReport)(void *, IOHIDReportType, uint32_t, const uint8_t *, CFIndex, uint32_t, IOHIDReportCallback, void *, IOOptionBits);
    IOReturn (*getReport)(void *, IOHIDReportType, uint32_t, uint8_t *, CFIndex *, uint32_t, IOHIDReportCallback, void *, IOOptionBits);
};
typedef struct IOHIDDeviceDeviceInterface IOHIDDeviceDeviceInterface;

struct IOHIDDeviceTimeStampedDeviceInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*open)(void *, IOOptionBits);
    IOReturn (*close)(void *, IOOptionBits);
    IOReturn (*getProperty)(void *, CFStringRef, CFTypeRef *);
    IOReturn (*setProperty)(void *, CFStringRef, CFTypeRef);
    IOReturn (*getAsyncEventSource)(void *, CFTypeRef *);
    IOReturn (*copyMatchingElements)(void *, CFDictionaryRef, CFArrayRef *, IOOptionBits);
    IOReturn (*setValue)(void *, IOHIDElementRef, IOHIDValueRef, uint32_t, IOHIDValueCallback, void *, IOOptionBits);
    IOReturn (*getValue)(void *, IOHIDElementRef, IOHIDValueRef *, uint32_t, IOHIDValueCallback, void *, IOOptionBits);
    IOReturn (*setInputReportCallback)(void *, uint8_t *, CFIndex, IOHIDReportCallback, void *, IOOptionBits);
    IOReturn (*setReport)(void *, IOHIDReportType, uint32_t, const uint8_t *, CFIndex, uint32_t, IOHIDReportCallback, void *, IOOptionBits);
    IOReturn (*getReport)(void *, IOHIDReportType, uint32_t, uint8_t *, CFIndex *, uint32_t, IOHIDReportCallback, void *, IOOptionBits);
    IOReturn (*setInputReportWithTimeStampCallback)(void *, uint8_t *, CFIndex, IOHIDReportWithTimeStampCallback, void *, IOOptionBits);
};
typedef struct IOHIDDeviceTimeStampedDeviceInterface IOHIDDeviceTimeStampedDeviceInterface;

struct IOHIDDeviceQueueInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*getAsyncEventSource)(void *, CFTypeRef *);
    IOReturn (*setDepth)(void *, uint32_t, IOOptionBits);
    IOReturn (*getDepth)(void *, uint32_t *);
    IOReturn (*addElement)(void *, IOHIDElementRef, IOOptionBits);
    IOReturn (*removeElement)(void *, IOHIDElementRef, IOOptionBits);
    IOReturn (*containsElement)(void *, IOHIDElementRef, Boolean *, IOOptionBits);
    IOReturn (*start)(void *, IOOptionBits);
    IOReturn (*stop)(void *, IOOptionBits);
    IOReturn (*setValueAvailableCallback)(void *, IOHIDCallback, void *);
    IOReturn (*copyNextValue)(void *, IOHIDValueRef *, uint32_t, IOOptionBits);
};
typedef struct IOHIDDeviceQueueInterface IOHIDDeviceQueueInterface;

struct IOHIDDeviceTransactionInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*getAsyncEventSource)(void *, CFTypeRef *);
    IOReturn (*setDirection)(void *, IOHIDTransactionDirectionType, IOOptionBits);
    IOReturn (*getDirection)(void *, IOHIDTransactionDirectionType *);
    IOReturn (*addElement)(void *, IOHIDElementRef, IOOptionBits);
    IOReturn (*removeElement)(void *, IOHIDElementRef, IOOptionBits);
    IOReturn (*containsElement)(void *, IOHIDElementRef, Boolean *, IOOptionBits);
    IOReturn (*setValue)(void *, IOHIDElementRef, IOHIDValueRef, IOOptionBits);
    IOReturn (*getValue)(void *, IOHIDElementRef, IOHIDValueRef *, IOOptionBits);
    IOReturn (*commit)(void *, uint32_t, IOHIDCallback, void *, IOOptionBits);
    IOReturn (*clear)(void *, IOOptionBits);
};
typedef struct IOHIDDeviceTransactionInterface IOHIDDeviceTransactionInterface;

#ifdef __cplusplus
}
#endif
