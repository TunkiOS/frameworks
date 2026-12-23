#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFPlugInCOM.h>
#include <IOKit/IOTypes.h>
#include <IOKit/IOReturn.h>
#include <IOKit/hid/IOHIDKeys.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The type of the plug-in for input devices.
#define kIOHIDDeviceUserClientTypeID CFUUIDGetConstantUUIDWithBytes(NULL, 0xFA, 0x12, 0xFA, 0x38, 0x6F, 0x1A, 0x11, 0xD4, 0xBA, 0x0C, 0x00, 0x05, 0x02, 0x8F, 0x18, 0xD5)
/// The first interface of an input device.
#define kIOHIDDeviceInterfaceID CFUUIDGetConstantUUIDWithBytes(NULL, 0x78, 0xBD, 0x42, 0x0C, 0x6F, 0x14, 0x11, 0xD4, 0x94, 0x74, 0x00, 0x05, 0x02, 0x8F, 0x18, 0xD5)
/// The interface of an input device from version 1.2.1.
#define kIOHIDDeviceInterfaceID121 CFUUIDGetConstantUUIDWithBytes(NULL, 0x7D, 0x0B, 0x51, 0x0E, 0x16, 0xD5, 0x11, 0xD7, 0x9E, 0x9B, 0x00, 0x03, 0x93, 0x99, 0x2E, 0x38)
/// The interface of an input device from version 1.2.2, which can find elements.
#define kIOHIDDeviceInterfaceID122 CFUUIDGetConstantUUIDWithBytes(NULL, 0xB7, 0x0A, 0xBF, 0x31, 0x16, 0xD5, 0x11, 0xD7, 0xAB, 0x35, 0x00, 0x03, 0x93, 0x99, 0x2E, 0x38)
/// The interface of a queue.
#define kIOHIDQueueInterfaceID CFUUIDGetConstantUUIDWithBytes(NULL, 0x81, 0x38, 0x62, 0x9E, 0x6F, 0x14, 0x11, 0xD4, 0x97, 0x0E, 0x00, 0x05, 0x02, 0x8F, 0x18, 0xD5)
/// The interface of an output transaction.
#define kIOHIDOutputTransactionInterfaceID CFUUIDGetConstantUUIDWithBytes(NULL, 0x80, 0xCD, 0xCC, 0x00, 0x75, 0x5D, 0x11, 0xD4, 0x80, 0xEF, 0x00, 0x05, 0x02, 0x8F, 0x18, 0xD5)
struct IOHIDEventStruct {
    IOHIDElementType type;
    IOHIDElementCookie elementCookie;
    int32_t value;
    AbsoluteTime timestamp;
    uint32_t longValueSize;
    void *longValue;
};
typedef struct IOHIDEventStruct IOHIDEventStruct;
typedef void (*IOHIDCallbackFunction)(void *, IOReturn, void *, void *);
typedef void (*IOHIDElementCallbackFunction)(void *, IOReturn, void *, void *, IOHIDElementCookie);
typedef void (*IOHIDReportCallbackFunction)(void *, IOReturn, void *, void *, uint32_t);
struct IOHIDQueueInterface;
struct IOHIDOutputTransactionInterface;
typedef struct IOHIDQueueInterface IOHIDQueueInterface;
typedef struct IOHIDOutputTransactionInterface IOHIDOutputTransactionInterface;

struct IOHIDDeviceInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*createAsyncEventSource)(void *, CFRunLoopSourceRef *);
    CFRunLoopSourceRef (*getAsyncEventSource)(void *);
    IOReturn (*createAsyncPort)(void *, mach_port_t *);
    mach_port_t (*getAsyncPort)(void *);
    IOReturn (*open)(void *, IOOptionBits);
    IOReturn (*close)(void *);
    IOReturn (*setRemovalCallback)(void *, IOHIDCallbackFunction, void *, void *);
    IOReturn (*getElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *);
    IOReturn (*setElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *, uint32_t, IOHIDElementCallbackFunction, void *, void *);
    IOReturn (*queryElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *, uint32_t, IOHIDElementCallbackFunction, void *, void *);
    IOReturn (*startAllQueues)(void *);
    IOReturn (*stopAllQueues)(void *);
    IOHIDQueueInterface **(*allocQueue)(void *);
    IOHIDOutputTransactionInterface **(*allocOutputTransaction)(void *);
    IOReturn (*setReport)(void *, IOHIDReportType, uint32_t, void *, uint32_t, uint32_t, IOHIDReportCallbackFunction, void *, void *);
    IOReturn (*getReport)(void *, IOHIDReportType, uint32_t, void *, uint32_t *, uint32_t, IOHIDReportCallbackFunction, void *, void *);
};
typedef struct IOHIDDeviceInterface IOHIDDeviceInterface;

struct IOHIDDeviceInterface121 {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*createAsyncEventSource)(void *, CFRunLoopSourceRef *);
    CFRunLoopSourceRef (*getAsyncEventSource)(void *);
    IOReturn (*createAsyncPort)(void *, mach_port_t *);
    mach_port_t (*getAsyncPort)(void *);
    IOReturn (*open)(void *, IOOptionBits);
    IOReturn (*close)(void *);
    IOReturn (*setRemovalCallback)(void *, IOHIDCallbackFunction, void *, void *);
    IOReturn (*getElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *);
    IOReturn (*setElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *, uint32_t, IOHIDElementCallbackFunction, void *, void *);
    IOReturn (*queryElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *, uint32_t, IOHIDElementCallbackFunction, void *, void *);
    IOReturn (*startAllQueues)(void *);
    IOReturn (*stopAllQueues)(void *);
    IOHIDQueueInterface **(*allocQueue)(void *);
    IOHIDOutputTransactionInterface **(*allocOutputTransaction)(void *);
    IOReturn (*setReport)(void *, IOHIDReportType, uint32_t, void *, uint32_t, uint32_t, IOHIDReportCallbackFunction, void *, void *);
    IOReturn (*getReport)(void *, IOHIDReportType, uint32_t, void *, uint32_t *, uint32_t, IOHIDReportCallbackFunction, void *, void *);
};
typedef struct IOHIDDeviceInterface121 IOHIDDeviceInterface121;

struct IOHIDDeviceInterface122 {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*createAsyncEventSource)(void *, CFRunLoopSourceRef *);
    CFRunLoopSourceRef (*getAsyncEventSource)(void *);
    IOReturn (*createAsyncPort)(void *, mach_port_t *);
    mach_port_t (*getAsyncPort)(void *);
    IOReturn (*open)(void *, IOOptionBits);
    IOReturn (*close)(void *);
    IOReturn (*setRemovalCallback)(void *, IOHIDCallbackFunction, void *, void *);
    IOReturn (*getElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *);
    IOReturn (*setElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *, uint32_t, IOHIDElementCallbackFunction, void *, void *);
    IOReturn (*queryElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *, uint32_t, IOHIDElementCallbackFunction, void *, void *);
    IOReturn (*startAllQueues)(void *);
    IOReturn (*stopAllQueues)(void *);
    IOHIDQueueInterface **(*allocQueue)(void *);
    IOHIDOutputTransactionInterface **(*allocOutputTransaction)(void *);
    IOReturn (*setReport)(void *, IOHIDReportType, uint32_t, void *, uint32_t, uint32_t, IOHIDReportCallbackFunction, void *, void *);
    IOReturn (*getReport)(void *, IOHIDReportType, uint32_t, void *, uint32_t *, uint32_t, IOHIDReportCallbackFunction, void *, void *);
    IOReturn (*copyMatchingElements)(void *, CFDictionaryRef, CFArrayRef *);
    IOReturn (*setInterruptReportHandlerCallback)(void *, void *, uint32_t, IOHIDReportCallbackFunction, void *, void *);
};
typedef struct IOHIDDeviceInterface122 IOHIDDeviceInterface122;

struct IOHIDQueueInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*createAsyncEventSource)(void *, CFRunLoopSourceRef *);
    CFRunLoopSourceRef (*getAsyncEventSource)(void *);
    IOReturn (*createAsyncPort)(void *, mach_port_t *);
    mach_port_t (*getAsyncPort)(void *);
    IOReturn (*create)(void *, uint32_t, uint32_t);
    IOReturn (*dispose)(void *);
    IOReturn (*addElement)(void *, IOHIDElementCookie, uint32_t);
    IOReturn (*removeElement)(void *, IOHIDElementCookie);
    Boolean (*hasElement)(void *, IOHIDElementCookie);
    IOReturn (*start)(void *);
    IOReturn (*stop)(void *);
    IOReturn (*getNextEvent)(void *, IOHIDEventStruct *, AbsoluteTime, uint32_t);
    IOReturn (*setEventCallout)(void *, IOHIDCallbackFunction, void *, void *);
    IOReturn (*getEventCallout)(void *, IOHIDCallbackFunction *, void **, void **);
};

struct IOHIDOutputTransactionInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*createAsyncEventSource)(void *, CFRunLoopSourceRef *);
    CFRunLoopSourceRef (*getAsyncEventSource)(void *);
    IOReturn (*createAsyncPort)(void *, mach_port_t *);
    mach_port_t (*getAsyncPort)(void *);
    IOReturn (*create)(void *);
    IOReturn (*dispose)(void *);
    IOReturn (*addElement)(void *, IOHIDElementCookie);
    IOReturn (*removeElement)(void *, IOHIDElementCookie);
    Boolean (*hasElement)(void *, IOHIDElementCookie);
    IOReturn (*setElementDefault)(void *, IOHIDElementCookie, IOHIDEventStruct *);
    IOReturn (*getElementDefault)(void *, IOHIDElementCookie, IOHIDEventStruct *);
    IOReturn (*setElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *);
    IOReturn (*getElementValue)(void *, IOHIDElementCookie, IOHIDEventStruct *);
    IOReturn (*commit)(void *, uint32_t, IOHIDCallbackFunction, void *, void *);
    IOReturn (*clear)(void *);
};

#ifdef __cplusplus
}
#endif
