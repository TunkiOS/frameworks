#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFSTREAM__ 1

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFRunLoop.h>
#include <CoreFoundation/CFSocket.h>
#include <CoreFoundation/CFError.h>
#include <dispatch/dispatch.h>

typedef struct {
    CFIndex domain;
    SInt32 error;
} CFStreamError;
typedef CFStringRef CFStreamPropertyKey __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFStreamStatus : CFIndex;
typedef enum CFStreamStatus CFStreamStatus;

enum CFStreamStatus : CFIndex {
    kCFStreamStatusNotOpen = 0,
    kCFStreamStatusOpening,
    kCFStreamStatusOpen,
    kCFStreamStatusReading,
    kCFStreamStatusWriting,
    kCFStreamStatusAtEnd,
    kCFStreamStatusClosed,
    kCFStreamStatusError
};
#else
typedef CFIndex CFStreamStatus;

enum {
    kCFStreamStatusNotOpen = 0,
    kCFStreamStatusOpening,
    kCFStreamStatusOpen,
    kCFStreamStatusReading,
    kCFStreamStatusWriting,
    kCFStreamStatusAtEnd,
    kCFStreamStatusClosed,
    kCFStreamStatusError
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CFStreamEventType : CFOptionFlags;
typedef enum CFStreamEventType CFStreamEventType;

enum CFStreamEventType : CFOptionFlags {
    kCFStreamEventNone = 0,
    kCFStreamEventOpenCompleted = 1,
    kCFStreamEventHasBytesAvailable = 2,
    kCFStreamEventCanAcceptBytes = 4,
    kCFStreamEventErrorOccurred = 8,
    kCFStreamEventEndEncountered = 16
};
#else
typedef CFOptionFlags CFStreamEventType;

enum {
    kCFStreamEventNone = 0,
    kCFStreamEventOpenCompleted = 1,
    kCFStreamEventHasBytesAvailable = 2,
    kCFStreamEventCanAcceptBytes = 4,
    kCFStreamEventErrorOccurred = 8,
    kCFStreamEventEndEncountered = 16
};
#endif

typedef struct {
    CFIndex version;
    void * _Null_unspecified info;
    void * _Null_unspecified (* _Null_unspecified retain)(void * _Null_unspecified);
    void (* _Null_unspecified release)(void * _Null_unspecified);
    CFStringRef _Null_unspecified (* _Null_unspecified copyDescription)(void * _Null_unspecified);
} CFStreamClientContext;
struct __attribute__((objc_bridge_mutable(NSInputStream))) __CFReadStream;
typedef struct __CFReadStream *CFReadStreamRef;
struct __attribute__((objc_bridge_mutable(NSOutputStream))) __CFWriteStream;
typedef struct __CFWriteStream *CFWriteStreamRef;
typedef void (*CFReadStreamClientCallBack)(CFReadStreamRef _Null_unspecified, CFStreamEventType, void * _Null_unspecified);
typedef void (*CFWriteStreamClientCallBack)(CFWriteStreamRef _Null_unspecified, CFStreamEventType, void * _Null_unspecified);
extern CFTypeID CFReadStreamGetTypeID(void);
extern CFTypeID CFWriteStreamGetTypeID(void);
extern CFStreamPropertyKey _Null_unspecified const kCFStreamPropertyDataWritten;
extern CFReadStreamRef _Null_unspecified CFReadStreamCreateWithBytesNoCopy(CFAllocatorRef _Null_unspecified alloc, const UInt8 * _Null_unspecified bytes, CFIndex length, CFAllocatorRef _Null_unspecified bytesDeallocator);
extern CFWriteStreamRef _Null_unspecified CFWriteStreamCreateWithBuffer(CFAllocatorRef _Null_unspecified alloc, UInt8 * _Null_unspecified buffer, CFIndex bufferCapacity);
extern CFWriteStreamRef _Null_unspecified CFWriteStreamCreateWithAllocatedBuffers(CFAllocatorRef _Null_unspecified alloc, CFAllocatorRef _Null_unspecified bufferAllocator);
extern CFReadStreamRef _Null_unspecified CFReadStreamCreateWithFile(CFAllocatorRef _Null_unspecified alloc, CFURLRef _Null_unspecified fileURL);
extern CFWriteStreamRef _Null_unspecified CFWriteStreamCreateWithFile(CFAllocatorRef _Null_unspecified alloc, CFURLRef _Null_unspecified fileURL);
extern void CFStreamCreateBoundPair(CFAllocatorRef _Null_unspecified alloc, CFReadStreamRef _Null_unspecified * _Null_unspecified readStream, CFWriteStreamRef _Null_unspecified * _Null_unspecified writeStream, CFIndex transferBufferSize);
extern CFStreamPropertyKey _Null_unspecified const kCFStreamPropertyAppendToFile;
extern CFStreamPropertyKey _Null_unspecified const kCFStreamPropertyFileCurrentOffset;
extern CFStreamPropertyKey _Null_unspecified const kCFStreamPropertySocketNativeHandle;
extern CFStreamPropertyKey _Null_unspecified const kCFStreamPropertySocketRemoteHostName;
extern CFStreamPropertyKey _Null_unspecified const kCFStreamPropertySocketRemotePortNumber;
extern const int kCFStreamErrorDomainSOCKS API_AVAILABLE(macos(10.0));
extern const CFStringRef kCFStreamPropertySOCKSProxy API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamPropertySOCKSProxyHost API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamPropertySOCKSProxyPort API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamPropertySOCKSVersion API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamSocketSOCKSVersion4 API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamSocketSOCKSVersion5 API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamPropertySOCKSUser API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamPropertySOCKSPassword API_AVAILABLE(macos(10.2));
extern const int kCFStreamErrorDomainSSL API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamPropertySocketSecurityLevel API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamSocketSecurityLevelNone API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamSocketSecurityLevelSSLv2 API_DEPRECATED("No longer supported.", macos(10.2, 10.12));
extern const CFStringRef kCFStreamSocketSecurityLevelSSLv3 API_DEPRECATED("No longer supported.", macos(10.2, 10.12));
extern const CFStringRef kCFStreamSocketSecurityLevelTLSv1 API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamSocketSecurityLevelNegotiatedSSL API_AVAILABLE(macos(10.2));
extern const CFStringRef kCFStreamPropertyShouldCloseNativeSocket API_AVAILABLE(macos(10.2));
extern void CFStreamCreatePairWithSocket(CFAllocatorRef _Null_unspecified alloc, CFSocketNativeHandle sock, CFReadStreamRef _Null_unspecified * _Null_unspecified readStream, CFWriteStreamRef _Null_unspecified * _Null_unspecified writeStream) API_DEPRECATED("No longer supported.", macos(10.1, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern void CFStreamCreatePairWithSocketToHost(CFAllocatorRef _Null_unspecified alloc, CFStringRef _Null_unspecified host, UInt32 port, CFReadStreamRef _Null_unspecified * _Null_unspecified readStream, CFWriteStreamRef _Null_unspecified * _Null_unspecified writeStream) API_DEPRECATED("No longer supported.", macos(10.1, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern void CFStreamCreatePairWithPeerSocketSignature(CFAllocatorRef _Null_unspecified alloc, const CFSocketSignature * _Null_unspecified signature, CFReadStreamRef _Null_unspecified * _Null_unspecified readStream, CFWriteStreamRef _Null_unspecified * _Null_unspecified writeStream) API_DEPRECATED("No longer supported.", macos(10.1, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern CFStreamStatus CFReadStreamGetStatus(CFReadStreamRef _Null_unspecified stream);
extern CFStreamStatus CFWriteStreamGetStatus(CFWriteStreamRef _Null_unspecified stream);
extern CFErrorRef _Null_unspecified CFReadStreamCopyError(CFReadStreamRef _Null_unspecified stream) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern CFErrorRef _Null_unspecified CFWriteStreamCopyError(CFWriteStreamRef _Null_unspecified stream) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern Boolean CFReadStreamOpen(CFReadStreamRef _Null_unspecified stream);
extern Boolean CFWriteStreamOpen(CFWriteStreamRef _Null_unspecified stream);
extern void CFReadStreamClose(CFReadStreamRef _Null_unspecified stream);
extern void CFWriteStreamClose(CFWriteStreamRef _Null_unspecified stream);
extern Boolean CFReadStreamHasBytesAvailable(CFReadStreamRef _Null_unspecified stream);
extern CFIndex CFReadStreamRead(CFReadStreamRef _Null_unspecified stream, UInt8 * _Null_unspecified buffer, CFIndex bufferLength);
extern const UInt8 * _Null_unspecified CFReadStreamGetBuffer(CFReadStreamRef _Null_unspecified stream, CFIndex maxBytesToRead, CFIndex * _Null_unspecified numBytesRead);
extern Boolean CFWriteStreamCanAcceptBytes(CFWriteStreamRef _Null_unspecified stream);
extern CFIndex CFWriteStreamWrite(CFWriteStreamRef _Null_unspecified stream, const UInt8 * _Null_unspecified buffer, CFIndex bufferLength);
extern CFTypeRef _Null_unspecified CFReadStreamCopyProperty(CFReadStreamRef _Null_unspecified stream, CFStreamPropertyKey _Null_unspecified propertyName);
extern CFTypeRef _Null_unspecified CFWriteStreamCopyProperty(CFWriteStreamRef _Null_unspecified stream, CFStreamPropertyKey _Null_unspecified propertyName);
extern Boolean CFReadStreamSetProperty(CFReadStreamRef _Null_unspecified stream, CFStreamPropertyKey _Null_unspecified propertyName, CFTypeRef _Null_unspecified propertyValue);
extern Boolean CFWriteStreamSetProperty(CFWriteStreamRef _Null_unspecified stream, CFStreamPropertyKey _Null_unspecified propertyName, CFTypeRef _Null_unspecified propertyValue);
extern Boolean CFReadStreamSetClient(CFReadStreamRef _Null_unspecified stream, CFOptionFlags streamEvents, CFReadStreamClientCallBack _Null_unspecified clientCB, CFStreamClientContext * _Null_unspecified clientContext);
extern Boolean CFWriteStreamSetClient(CFWriteStreamRef _Null_unspecified stream, CFOptionFlags streamEvents, CFWriteStreamClientCallBack _Null_unspecified clientCB, CFStreamClientContext * _Null_unspecified clientContext);
extern void CFReadStreamScheduleWithRunLoop(CFReadStreamRef _Null_unspecified stream, CFRunLoopRef _Null_unspecified runLoop, CFRunLoopMode _Null_unspecified runLoopMode);
extern void CFWriteStreamScheduleWithRunLoop(CFWriteStreamRef _Null_unspecified stream, CFRunLoopRef _Null_unspecified runLoop, CFRunLoopMode _Null_unspecified runLoopMode);
extern void CFReadStreamUnscheduleFromRunLoop(CFReadStreamRef _Null_unspecified stream, CFRunLoopRef _Null_unspecified runLoop, CFRunLoopMode _Null_unspecified runLoopMode);
extern void CFWriteStreamUnscheduleFromRunLoop(CFWriteStreamRef _Null_unspecified stream, CFRunLoopRef _Null_unspecified runLoop, CFRunLoopMode _Null_unspecified runLoopMode);
extern void CFReadStreamSetDispatchQueue(CFReadStreamRef _Null_unspecified stream, dispatch_queue_t _Null_unspecified q) API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern void CFWriteStreamSetDispatchQueue(CFWriteStreamRef _Null_unspecified stream, dispatch_queue_t _Null_unspecified q) API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern dispatch_queue_t _Null_unspecified CFReadStreamCopyDispatchQueue(CFReadStreamRef _Null_unspecified stream) API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern dispatch_queue_t _Null_unspecified CFWriteStreamCopyDispatchQueue(CFWriteStreamRef _Null_unspecified stream) API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFStreamErrorDomain : CFIndex;
typedef enum CFStreamErrorDomain CFStreamErrorDomain;

enum CFStreamErrorDomain : CFIndex {
    kCFStreamErrorDomainCustom = -1L,
    kCFStreamErrorDomainPOSIX = 1,
    kCFStreamErrorDomainMacOSStatus
};
#else
typedef CFIndex CFStreamErrorDomain;

enum {
    kCFStreamErrorDomainCustom = -1L,
    kCFStreamErrorDomainPOSIX = 1,
    kCFStreamErrorDomainMacOSStatus
};
#endif
extern CFStreamError CFReadStreamGetError(CFReadStreamRef _Null_unspecified stream);
extern CFStreamError CFWriteStreamGetError(CFWriteStreamRef _Null_unspecified stream);

#ifdef __cplusplus
}
#endif
