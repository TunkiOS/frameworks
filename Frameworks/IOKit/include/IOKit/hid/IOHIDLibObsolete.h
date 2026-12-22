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
