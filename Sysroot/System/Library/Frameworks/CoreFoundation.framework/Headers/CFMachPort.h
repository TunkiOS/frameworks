/* Mach ports, as objects that a run loop can receive on. See "CFMachPort" in
 * Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_MACHPORT_H
#define _SYSROOT_CF_MACHPORT_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFRunLoop.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(NSMachPort) __CFMachPort;
typedef struct __CFMachPort *CFMachPortRef;

/* What is called with a message, its size, and the context's info; and when
 * the port is no longer valid. */
typedef void (*CFMachPortCallBack)(CFMachPortRef port, void *message, CFIndex size, void *info);
typedef void (*CFMachPortInvalidationCallBack)(CFMachPortRef port, void *info);
typedef struct {
    CFIndex version;
    void *info;
    const void *(*retain)(const void *info);
    void (*release)(const void *info);
    CFStringRef (*copyDescription)(const void *info);
} CFMachPortContext;

/* A new port, or the object of one. There is one object to a port: the last
 * argument tells the caller to free its info, since the object is an older
 * one with its own. */
CF_EXPORT CFTypeID CFMachPortGetTypeID(void);
CF_EXPORT CFMachPortRef CFMachPortCreate(CFAllocatorRef allocator, CFMachPortCallBack callback,
                                         CFMachPortContext *context, Boolean *shouldFreeInfo);
CF_EXPORT CFMachPortRef CFMachPortCreateWithPort(CFAllocatorRef allocator, mach_port_t native,
                                                 CFMachPortCallBack callback, CFMachPortContext *context,
                                                 Boolean *shouldFreeInfo);

CF_EXPORT mach_port_t CFMachPortGetPort(CFMachPortRef port);
CF_EXPORT void CFMachPortGetContext(CFMachPortRef port, CFMachPortContext *context);
CF_EXPORT CFRunLoopSourceRef CFMachPortCreateRunLoopSource(CFAllocatorRef allocator, CFMachPortRef port,
                                                           CFIndex order);

CF_EXPORT Boolean CFMachPortIsValid(CFMachPortRef port);
CF_EXPORT void CFMachPortInvalidate(CFMachPortRef port);
CF_EXPORT CFMachPortInvalidationCallBack CFMachPortGetInvalidationCallBack(CFMachPortRef port);
CF_EXPORT void CFMachPortSetInvalidationCallBack(CFMachPortRef port, CFMachPortInvalidationCallBack callback);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
