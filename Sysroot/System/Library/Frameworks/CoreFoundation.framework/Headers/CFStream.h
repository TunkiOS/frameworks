/* Streams of bytes from and to files, memory and sockets. See "CFStream",
 * "CFReadStream" and "CFWriteStream" in Apple's Core Foundation
 * documentation; CFNetwork adds properties for sockets and HTTP.
 *
 * macOS leaves open whether a pointer here may be null, and so does this, by
 * _Null_unspecified: Swift has the values implicitly unwrapped. */
#ifndef _SYSROOT_CF_STREAM_H
#define _SYSROOT_CF_STREAM_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFError.h>
#include <CoreFoundation/CFRunLoop.h>
#include <CoreFoundation/CFSocket.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFURL.h>
#include <dispatch/dispatch.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(NSInputStream) __CFReadStream;
typedef struct __CFReadStream *CFReadStreamRef;
struct CF_BRIDGED_MUTABLE_TYPE(NSOutputStream) __CFWriteStream;
typedef struct __CFWriteStream *CFWriteStreamRef;

CF_EXPORT CFTypeID CFReadStreamGetTypeID(void);
CF_EXPORT CFTypeID CFWriteStreamGetTypeID(void);

/* Making streams: of memory (a buffer of the caller's, or blocks that the
 * stream allocates and a property gives), and of files. */
CF_EXPORT CFReadStreamRef _Null_unspecified
CFReadStreamCreateWithBytesNoCopy(CFAllocatorRef _Null_unspecified allocator, const UInt8 *_Null_unspecified bytes,
                                  CFIndex length, CFAllocatorRef _Null_unspecified deallocator);
CF_EXPORT CFWriteStreamRef _Null_unspecified
CFWriteStreamCreateWithBuffer(CFAllocatorRef _Null_unspecified allocator, UInt8 *_Null_unspecified buffer,
                              CFIndex capacity);
CF_EXPORT CFWriteStreamRef _Null_unspecified
CFWriteStreamCreateWithAllocatedBuffers(CFAllocatorRef _Null_unspecified allocator,
                                        CFAllocatorRef _Null_unspecified bufferAllocator);
CF_EXPORT CFReadStreamRef _Null_unspecified CFReadStreamCreateWithFile(CFAllocatorRef _Null_unspecified allocator,
                                                                        CFURLRef _Null_unspecified file);
CF_EXPORT CFWriteStreamRef _Null_unspecified CFWriteStreamCreateWithFile(CFAllocatorRef _Null_unspecified allocator,
                                                                          CFURLRef _Null_unspecified file);

CF_IMPLICIT_BRIDGING_DISABLED

/* Two at a time, which the caller releases: one that reads what is written
 * to the other, and the two directions of a socket. */
CF_EXPORT void CFStreamCreateBoundPair(CFAllocatorRef _Null_unspecified allocator,
                                       CFReadStreamRef _Null_unspecified *_Null_unspecified reading,
                                       CFWriteStreamRef _Null_unspecified *_Null_unspecified writing,
                                       CFIndex capacity);
CF_EXPORT void CFStreamCreatePairWithSocket(CFAllocatorRef _Null_unspecified allocator, CFSocketNativeHandle native,
                                            CFReadStreamRef _Null_unspecified *_Null_unspecified reading,
                                            CFWriteStreamRef _Null_unspecified *_Null_unspecified writing);
CF_EXPORT void CFStreamCreatePairWithSocketToHost(CFAllocatorRef _Null_unspecified allocator,
                                                  CFStringRef _Null_unspecified host, UInt32 port,
                                                  CFReadStreamRef _Null_unspecified *_Null_unspecified reading,
                                                  CFWriteStreamRef _Null_unspecified *_Null_unspecified writing);
CF_EXPORT void
CFStreamCreatePairWithPeerSocketSignature(CFAllocatorRef _Null_unspecified allocator,
                                          const CFSocketSignature *_Null_unspecified signature,
                                          CFReadStreamRef _Null_unspecified *_Null_unspecified reading,
                                          CFWriteStreamRef _Null_unspecified *_Null_unspecified writing);

CF_IMPLICIT_BRIDGING_ENABLED

/* Opening and closing, and where in that a stream is. */
typedef CF_ENUM(CFIndex, CFStreamStatus) {
    kCFStreamStatusNotOpen = 0,
    kCFStreamStatusOpening = 1,
    kCFStreamStatusOpen = 2,
    kCFStreamStatusReading = 3,
    kCFStreamStatusWriting = 4,
    kCFStreamStatusAtEnd = 5,
    kCFStreamStatusClosed = 6,
    kCFStreamStatusError = 7
};
CF_EXPORT CFStreamStatus CFReadStreamGetStatus(CFReadStreamRef _Null_unspecified stream);
CF_EXPORT CFStreamStatus CFWriteStreamGetStatus(CFWriteStreamRef _Null_unspecified stream);
CF_EXPORT Boolean CFReadStreamOpen(CFReadStreamRef _Null_unspecified stream);
CF_EXPORT Boolean CFWriteStreamOpen(CFWriteStreamRef _Null_unspecified stream);
CF_EXPORT void CFReadStreamClose(CFReadStreamRef _Null_unspecified stream);
CF_EXPORT void CFWriteStreamClose(CFWriteStreamRef _Null_unspecified stream);

/* Reading and writing. They give how many bytes, 0 at the end, and -1 for an
 * error; and they wait, unless there is something or room for it. */
CF_EXPORT Boolean CFReadStreamHasBytesAvailable(CFReadStreamRef _Null_unspecified stream);
CF_EXPORT CFIndex CFReadStreamRead(CFReadStreamRef _Null_unspecified stream, UInt8 *_Null_unspecified buffer,
                                   CFIndex length);
CF_EXPORT const UInt8 *_Null_unspecified CFReadStreamGetBuffer(CFReadStreamRef _Null_unspecified stream,
                                                                CFIndex most, CFIndex *_Null_unspecified length);
CF_EXPORT Boolean CFWriteStreamCanAcceptBytes(CFWriteStreamRef _Null_unspecified stream);
CF_EXPORT CFIndex CFWriteStreamWrite(CFWriteStreamRef _Null_unspecified stream,
                                     const UInt8 *_Null_unspecified bytes, CFIndex length);

/* What went wrong, as an object, and in an older form: a number, and a
 * domain, which is one of these or of a framework's. */
CF_EXPORT CFErrorRef _Null_unspecified CFReadStreamCopyError(CFReadStreamRef _Null_unspecified stream);
CF_EXPORT CFErrorRef _Null_unspecified CFWriteStreamCopyError(CFWriteStreamRef _Null_unspecified stream);
typedef CF_ENUM(CFIndex, CFStreamErrorDomain) {
    kCFStreamErrorDomainCustom = -1L,
    kCFStreamErrorDomainPOSIX = 1,
    kCFStreamErrorDomainMacOSStatus = 2
};
CF_EXPORT const int kCFStreamErrorDomainSOCKS;
CF_EXPORT const int kCFStreamErrorDomainSSL;
typedef struct {
    CFIndex domain;
    SInt32 error;
} CFStreamError;
CF_EXPORT CFStreamError CFReadStreamGetError(CFReadStreamRef _Null_unspecified stream);
CF_EXPORT CFStreamError CFWriteStreamGetError(CFWriteStreamRef _Null_unspecified stream);

/* Properties: what was written to memory, a file's, and a socket's. */
typedef CFStringRef CFStreamPropertyKey CF_TYPED_EXTENSIBLE_ENUM;
CF_EXPORT CFTypeRef _Null_unspecified CFReadStreamCopyProperty(CFReadStreamRef _Null_unspecified stream,
                                                                CFStreamPropertyKey _Null_unspecified key);
CF_EXPORT CFTypeRef _Null_unspecified CFWriteStreamCopyProperty(CFWriteStreamRef _Null_unspecified stream,
                                                                 CFStreamPropertyKey _Null_unspecified key);
CF_EXPORT Boolean CFReadStreamSetProperty(CFReadStreamRef _Null_unspecified stream,
                                          CFStreamPropertyKey _Null_unspecified key,
                                          CFTypeRef _Null_unspecified value);
CF_EXPORT Boolean CFWriteStreamSetProperty(CFWriteStreamRef _Null_unspecified stream,
                                           CFStreamPropertyKey _Null_unspecified key,
                                           CFTypeRef _Null_unspecified value);
CF_EXPORT const CFStreamPropertyKey _Null_unspecified kCFStreamPropertyDataWritten;
CF_EXPORT const CFStreamPropertyKey _Null_unspecified kCFStreamPropertyAppendToFile;
CF_EXPORT const CFStreamPropertyKey _Null_unspecified kCFStreamPropertyFileCurrentOffset;
CF_EXPORT const CFStreamPropertyKey _Null_unspecified kCFStreamPropertySocketNativeHandle;
CF_EXPORT const CFStreamPropertyKey _Null_unspecified kCFStreamPropertySocketRemoteHostName;
CF_EXPORT const CFStreamPropertyKey _Null_unspecified kCFStreamPropertySocketRemotePortNumber;

/* What follows are plain strings, and never null.
 *
 * A SOCKS proxy: a dictionary, its keys, and the versions. */
CF_EXPORT const CFStringRef _Nonnull kCFStreamPropertySOCKSProxy CF_AVAILABLE(10_2, 2_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamPropertySOCKSProxyHost CF_AVAILABLE(10_2, 2_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamPropertySOCKSProxyPort CF_AVAILABLE(10_2, 2_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamPropertySOCKSUser CF_AVAILABLE(10_2, 2_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamPropertySOCKSPassword CF_AVAILABLE(10_2, 2_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamPropertySOCKSVersion CF_AVAILABLE(10_2, 2_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamSocketSOCKSVersion4 CF_AVAILABLE(10_2, 2_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamSocketSOCKSVersion5 CF_AVAILABLE(10_2, 2_0);

/* Whether closing the stream closes the socket it was given. */
CF_EXPORT const CFStringRef _Nonnull kCFStreamPropertyShouldCloseNativeSocket CF_AVAILABLE(10_2, 2_0);

/* Encryption of a socket's stream: how much, and the choices. */
CF_EXPORT const CFStringRef _Nonnull kCFStreamPropertySocketSecurityLevel CF_AVAILABLE(10_2, 2_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamSocketSecurityLevelNone CF_AVAILABLE(10_2, 2_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamSocketSecurityLevelSSLv2 CF_DEPRECATED(10_2, 10_12, 2_0, 10_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamSocketSecurityLevelSSLv3 CF_DEPRECATED(10_2, 10_12, 2_0, 10_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamSocketSecurityLevelTLSv1 CF_AVAILABLE(10_2, 2_0);
CF_EXPORT const CFStringRef _Nonnull kCFStreamSocketSecurityLevelNegotiatedSSL CF_AVAILABLE(10_2, 2_0);

/* Being called instead of waiting: for which events, with what, and on which
 * run loop or queue. */
typedef CF_OPTIONS(CFOptionFlags, CFStreamEventType) {
    kCFStreamEventNone = 0,
    kCFStreamEventOpenCompleted = 1UL << 0,
    kCFStreamEventHasBytesAvailable = 1UL << 1,
    kCFStreamEventCanAcceptBytes = 1UL << 2,
    kCFStreamEventErrorOccurred = 1UL << 3,
    kCFStreamEventEndEncountered = 1UL << 4
};
typedef struct {
    CFIndex version;
    void *_Null_unspecified info;
    void *_Null_unspecified (*_Null_unspecified retain)(void *_Null_unspecified info);
    void (*_Null_unspecified release)(void *_Null_unspecified info);
    CFStringRef _Null_unspecified (*_Null_unspecified copyDescription)(void *_Null_unspecified info);
} CFStreamClientContext;
typedef void (*CFReadStreamClientCallBack)(CFReadStreamRef _Null_unspecified stream, CFStreamEventType event,
                                           void *_Null_unspecified info);
typedef void (*CFWriteStreamClientCallBack)(CFWriteStreamRef _Null_unspecified stream, CFStreamEventType event,
                                            void *_Null_unspecified info);
CF_EXPORT Boolean CFReadStreamSetClient(CFReadStreamRef _Null_unspecified stream, CFOptionFlags events,
                                        CFReadStreamClientCallBack _Null_unspecified callback,
                                        CFStreamClientContext *_Null_unspecified context);
CF_EXPORT Boolean CFWriteStreamSetClient(CFWriteStreamRef _Null_unspecified stream, CFOptionFlags events,
                                         CFWriteStreamClientCallBack _Null_unspecified callback,
                                         CFStreamClientContext *_Null_unspecified context);
CF_EXPORT void CFReadStreamScheduleWithRunLoop(CFReadStreamRef _Null_unspecified stream,
                                               CFRunLoopRef _Null_unspecified loop,
                                               CFRunLoopMode _Null_unspecified mode);
CF_EXPORT void CFWriteStreamScheduleWithRunLoop(CFWriteStreamRef _Null_unspecified stream,
                                                CFRunLoopRef _Null_unspecified loop,
                                                CFRunLoopMode _Null_unspecified mode);
CF_EXPORT void CFReadStreamUnscheduleFromRunLoop(CFReadStreamRef _Null_unspecified stream,
                                                 CFRunLoopRef _Null_unspecified loop,
                                                 CFRunLoopMode _Null_unspecified mode);
CF_EXPORT void CFWriteStreamUnscheduleFromRunLoop(CFWriteStreamRef _Null_unspecified stream,
                                                  CFRunLoopRef _Null_unspecified loop,
                                                  CFRunLoopMode _Null_unspecified mode);
CF_EXPORT void CFReadStreamSetDispatchQueue(CFReadStreamRef _Null_unspecified stream,
                                            dispatch_queue_t _Null_unspecified queue);
CF_EXPORT void CFWriteStreamSetDispatchQueue(CFWriteStreamRef _Null_unspecified stream,
                                             dispatch_queue_t _Null_unspecified queue);
CF_EXPORT dispatch_queue_t _Null_unspecified
CFReadStreamCopyDispatchQueue(CFReadStreamRef _Null_unspecified stream);
CF_EXPORT dispatch_queue_t _Null_unspecified
CFWriteStreamCopyDispatchQueue(CFWriteStreamRef _Null_unspecified stream);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
