/* Message ports: a number and data to another thread or program of the same
 * machine, by a name, and data back. See "CFMessagePort" in Apple's Core
 * Foundation documentation. */
#ifndef _SYSROOT_CF_MESSAGEPORT_H
#define _SYSROOT_CF_MESSAGEPORT_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDate.h>
#include <CoreFoundation/CFRunLoop.h>
#include <CoreFoundation/CFString.h>
#include <dispatch/dispatch.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(NSMessagePort) __CFMessagePort;
typedef struct __CFMessagePort *CFMessagePortRef;

/* What is called with a message, giving the answer's data; and when the port
 * is no longer valid. */
typedef CFDataRef (*CFMessagePortCallBack)(CFMessagePortRef port, SInt32 message, CFDataRef data, void *info);
typedef void (*CFMessagePortInvalidationCallBack)(CFMessagePortRef port, void *info);
typedef struct {
    CFIndex version;
    void *info;
    const void *(*retain)(const void *info);
    void (*release)(const void *info);
    CFStringRef (*copyDescription)(const void *info);
} CFMessagePortContext;

/* A local port receives, and a remote one sends to it. */
CF_EXPORT CFTypeID CFMessagePortGetTypeID(void);
CF_EXPORT CFMessagePortRef CFMessagePortCreateLocal(CFAllocatorRef allocator, CFStringRef name,
                                                    CFMessagePortCallBack callback, CFMessagePortContext *context,
                                                    Boolean *shouldFreeInfo);
CF_EXPORT CFMessagePortRef CFMessagePortCreateRemote(CFAllocatorRef allocator, CFStringRef name);
CF_EXPORT Boolean CFMessagePortIsRemote(CFMessagePortRef port);
CF_EXPORT CFStringRef CFMessagePortGetName(CFMessagePortRef port);
CF_EXPORT Boolean CFMessagePortSetName(CFMessagePortRef port, CFStringRef name);
CF_EXPORT void CFMessagePortGetContext(CFMessagePortRef port, CFMessagePortContext *context);

/* Sending, and what became of it. With a mode, it waits for the answer. */
CF_ENUM(SInt32) {
    kCFMessagePortSuccess = 0,
    kCFMessagePortSendTimeout = -1,
    kCFMessagePortReceiveTimeout = -2,
    kCFMessagePortIsInvalid = -3,
    kCFMessagePortTransportError = -4,
    kCFMessagePortBecameInvalidError = -5
};
CF_EXPORT SInt32 CFMessagePortSendRequest(CFMessagePortRef remote, SInt32 message, CFDataRef data,
                                          CFTimeInterval sendTimeout, CFTimeInterval receiveTimeout,
                                          CFStringRef replyMode, CFDataRef *reply);

/* Receiving, on a run loop or on a queue. */
CF_EXPORT CFRunLoopSourceRef CFMessagePortCreateRunLoopSource(CFAllocatorRef allocator, CFMessagePortRef local,
                                                              CFIndex order);
CF_EXPORT void CFMessagePortSetDispatchQueue(CFMessagePortRef local, dispatch_queue_t queue);

CF_EXPORT Boolean CFMessagePortIsValid(CFMessagePortRef port);
CF_EXPORT void CFMessagePortInvalidate(CFMessagePortRef port);
CF_EXPORT CFMessagePortInvalidationCallBack CFMessagePortGetInvalidationCallBack(CFMessagePortRef port);
CF_EXPORT void CFMessagePortSetInvalidationCallBack(CFMessagePortRef port,
                                                    CFMessagePortInvalidationCallBack callback);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
