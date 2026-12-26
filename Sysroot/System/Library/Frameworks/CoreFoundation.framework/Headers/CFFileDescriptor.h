/* A run loop's watch on a file descriptor. See "CFFileDescriptor" in Apple's
 * Core Foundation documentation. */
#ifndef _SYSROOT_CF_FILEDESCRIPTOR_H
#define _SYSROOT_CF_FILEDESCRIPTOR_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFRunLoop.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(id) __CFFileDescriptor;
typedef struct __CFFileDescriptor *CFFileDescriptorRef;
typedef int CFFileDescriptorNativeDescriptor;

/* What to call when the descriptor can be read or written. Each kind is
 * called once, and then has to be enabled again. */
CF_ENUM(CFOptionFlags) {
    kCFFileDescriptorReadCallBack = 1UL << 0,
    kCFFileDescriptorWriteCallBack = 1UL << 1
};
typedef void (*CFFileDescriptorCallBack)(CFFileDescriptorRef descriptor, CFOptionFlags kinds, void *info);
typedef struct {
    CFIndex version;
    void *info;
    void *(*retain)(void *info);
    void (*release)(void *info);
    CFStringRef (*copyDescription)(void *info);
} CFFileDescriptorContext;

CF_EXPORT CFTypeID CFFileDescriptorGetTypeID(void);
CF_EXPORT CFFileDescriptorRef CFFileDescriptorCreate(CFAllocatorRef allocator,
                                                     CFFileDescriptorNativeDescriptor native,
                                                     Boolean closeOnInvalidate, CFFileDescriptorCallBack callback,
                                                     const CFFileDescriptorContext *context);
CF_EXPORT CFFileDescriptorNativeDescriptor CFFileDescriptorGetNativeDescriptor(CFFileDescriptorRef descriptor);
CF_EXPORT void CFFileDescriptorGetContext(CFFileDescriptorRef descriptor, CFFileDescriptorContext *context);
CF_EXPORT void CFFileDescriptorEnableCallBacks(CFFileDescriptorRef descriptor, CFOptionFlags kinds);
CF_EXPORT void CFFileDescriptorDisableCallBacks(CFFileDescriptorRef descriptor, CFOptionFlags kinds);
CF_EXPORT CFRunLoopSourceRef CFFileDescriptorCreateRunLoopSource(CFAllocatorRef allocator,
                                                                 CFFileDescriptorRef descriptor, CFIndex order);
CF_EXPORT Boolean CFFileDescriptorIsValid(CFFileDescriptorRef descriptor);
CF_EXPORT void CFFileDescriptorInvalidate(CFFileDescriptorRef descriptor);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
