/* Sockets that a run loop watches. Addresses are the bytes of a sockaddr, in
 * a CFData. See "CFSocket" in Apple's Core Foundation documentation, and
 * socket(2). */
#ifndef _SYSROOT_CF_SOCKET_H
#define _SYSROOT_CF_SOCKET_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDate.h>
#include <CoreFoundation/CFRunLoop.h>
#include <CoreFoundation/CFString.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(id) __CFSocket;
typedef struct __CFSocket *CFSocketRef;
typedef int CFSocketNativeHandle;

/* What socket(2) takes, with an address. */
typedef struct {
    SInt32 protocolFamily;
    SInt32 socketType;
    SInt32 protocol;
    CFDataRef address;
} CFSocketSignature;

typedef CF_ENUM(CFIndex, CFSocketError) {
    kCFSocketSuccess = 0,
    kCFSocketError = -1L,
    kCFSocketTimeout = -2L
};

/* What to call for. Of the first three (it can be read, a connection was
 * accepted, data was read) a socket has one; the others may be added. */
typedef CF_OPTIONS(CFOptionFlags, CFSocketCallBackType) {
    kCFSocketNoCallBack = 0,
    kCFSocketReadCallBack = 1,
    kCFSocketAcceptCallBack = 2,
    kCFSocketDataCallBack = 3,
    kCFSocketConnectCallBack = 4,
    kCFSocketWriteCallBack = 8
};
/* The data is the new handle, the data read, or an error, by the kind. */
typedef void (*CFSocketCallBack)(CFSocketRef socket, CFSocketCallBackType kind, CFDataRef address, const void *data,
                                 void *info);
typedef struct {
    CFIndex version;
    void *info;
    const void *(*retain)(const void *info);
    void (*release)(const void *info);
    CFStringRef (*copyDescription)(const void *info);
} CFSocketContext;

/* Flags: which callbacks are enabled again by themselves, whether the
 * socket's error is left for others to read, and whether the handle is closed
 * with the object. */
CF_ENUM(CFOptionFlags) {
    kCFSocketAutomaticallyReenableReadCallBack = 1,
    kCFSocketAutomaticallyReenableAcceptCallBack = 2,
    kCFSocketAutomaticallyReenableDataCallBack = 3,
    kCFSocketAutomaticallyReenableWriteCallBack = 8,
    kCFSocketLeaveErrors = 0x40,
    kCFSocketCloseOnInvalidate = 0x80
};
CF_EXPORT CFOptionFlags CFSocketGetSocketFlags(CFSocketRef socket);
CF_EXPORT void CFSocketSetSocketFlags(CFSocketRef socket, CFOptionFlags flags);
CF_EXPORT void CFSocketEnableCallBacks(CFSocketRef socket, CFOptionFlags kinds);
CF_EXPORT void CFSocketDisableCallBacks(CFSocketRef socket, CFOptionFlags kinds);

/* Making sockets: a new one, one of a handle, and one bound or connected to
 * a signature's address. */
CF_EXPORT CFTypeID CFSocketGetTypeID(void);
CF_EXPORT CFSocketRef CFSocketCreate(CFAllocatorRef allocator, SInt32 family, SInt32 type, SInt32 protocol,
                                     CFOptionFlags kinds, CFSocketCallBack callback, const CFSocketContext *context);
CF_EXPORT CFSocketRef CFSocketCreateWithNative(CFAllocatorRef allocator, CFSocketNativeHandle native,
                                               CFOptionFlags kinds, CFSocketCallBack callback,
                                               const CFSocketContext *context);
CF_EXPORT CFSocketRef CFSocketCreateWithSocketSignature(CFAllocatorRef allocator, const CFSocketSignature *signature,
                                                        CFOptionFlags kinds, CFSocketCallBack callback,
                                                        const CFSocketContext *context);
CF_EXPORT CFSocketRef CFSocketCreateConnectedToSocketSignature(CFAllocatorRef allocator,
                                                               const CFSocketSignature *signature,
                                                               CFOptionFlags kinds, CFSocketCallBack callback,
                                                               const CFSocketContext *context,
                                                               CFTimeInterval timeout);
CF_EXPORT CFRunLoopSourceRef CFSocketCreateRunLoopSource(CFAllocatorRef allocator, CFSocketRef socket, CFIndex order);

/* Addresses, its own and the other side's, and sending. With a negative
 * timeout, connecting goes on in the background. */
CF_EXPORT CFSocketError CFSocketSetAddress(CFSocketRef socket, CFDataRef address);
CF_EXPORT CFSocketError CFSocketConnectToAddress(CFSocketRef socket, CFDataRef address, CFTimeInterval timeout);
CF_EXPORT CFDataRef CFSocketCopyAddress(CFSocketRef socket);
CF_EXPORT CFDataRef CFSocketCopyPeerAddress(CFSocketRef socket);
CF_EXPORT CFSocketError CFSocketSendData(CFSocketRef socket, CFDataRef address, CFDataRef data,
                                         CFTimeInterval timeout);

CF_EXPORT CFSocketNativeHandle CFSocketGetNative(CFSocketRef socket);
CF_EXPORT void CFSocketGetContext(CFSocketRef socket, CFSocketContext *context);
CF_EXPORT Boolean CFSocketIsValid(CFSocketRef socket);
CF_EXPORT void CFSocketInvalidate(CFSocketRef socket);

/* A server of names, of long ago: values and signatures by name. */
CF_EXPORT CFSocketError CFSocketRegisterValue(const CFSocketSignature *server, CFTimeInterval timeout,
                                              CFStringRef name, CFPropertyListRef value);
CF_EXPORT CFSocketError CFSocketCopyRegisteredValue(const CFSocketSignature *server, CFTimeInterval timeout,
                                                    CFStringRef name, CFPropertyListRef *value,
                                                    CFDataRef *serverAddress);
CF_EXPORT CFSocketError CFSocketRegisterSocketSignature(const CFSocketSignature *server, CFTimeInterval timeout,
                                                        CFStringRef name, const CFSocketSignature *signature);
CF_EXPORT CFSocketError CFSocketCopyRegisteredSocketSignature(const CFSocketSignature *server,
                                                              CFTimeInterval timeout, CFStringRef name,
                                                              CFSocketSignature *signature,
                                                              CFDataRef *serverAddress);
CF_EXPORT CFSocketError CFSocketUnregister(const CFSocketSignature *server, CFTimeInterval timeout,
                                           CFStringRef name);
CF_EXPORT UInt16 CFSocketGetDefaultNameRegistryPortNumber(void);
CF_EXPORT void CFSocketSetDefaultNameRegistryPortNumber(UInt16 port);
/* Keys and values of what is sent to it and comes back. */
CF_EXPORT const CFStringRef kCFSocketCommandKey;
CF_EXPORT const CFStringRef kCFSocketNameKey;
CF_EXPORT const CFStringRef kCFSocketValueKey;
CF_EXPORT const CFStringRef kCFSocketResultKey;
CF_EXPORT const CFStringRef kCFSocketErrorKey;
CF_EXPORT const CFStringRef kCFSocketRegisterCommand;
CF_EXPORT const CFStringRef kCFSocketRetrieveCommand;

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
