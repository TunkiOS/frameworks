#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFURL.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// Where written data goes: a file, a data object or a program's own function.
typedef struct CF_BRIDGED_TYPE(id) CGDataConsumer *CGDataConsumerRef;

/// Takes bytes, and returns how many it could store.
typedef size_t (*CGDataConsumerPutBytesCallback)(void * _Nullable info, const void * _Nonnull bytes, size_t length);
/// Runs when the consumer goes away.
typedef void (*CGDataConsumerReleaseInfoCallback)(void * _Nullable info);

/// The functions of a program's own consumer.
struct CGDataConsumerCallbacks {
    CGDataConsumerPutBytesCallback _Nullable putBytes;
    CGDataConsumerReleaseInfoCallback _Nullable releaseConsumer;
};
typedef struct CGDataConsumerCallbacks CGDataConsumerCallbacks;

/// The Core Foundation type identity of a consumer.
CG_EXTERN CFTypeID CGDataConsumerGetTypeID(void)
    CF_SWIFT_NAME(getter:CGDataConsumer.typeID()) API_AVAILABLE(macos(10.2), ios(2.0));
/// Makes a consumer that calls the functions given.
CG_EXTERN CGDataConsumerRef _Nullable CGDataConsumerCreate(void * _Nullable info, const CGDataConsumerCallbacks * _Nonnull callbacks)
    CF_SWIFT_NAME(CGDataConsumer.init(info:cbks:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Makes a consumer that writes a file.
CG_EXTERN CGDataConsumerRef _Nullable CGDataConsumerCreateWithURL(CFURLRef _Nonnull file)
    CF_SWIFT_NAME(CGDataConsumer.init(url:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Makes a consumer that adds to a data object.
CG_EXTERN CGDataConsumerRef _Nullable CGDataConsumerCreateWithCFData(CFMutableDataRef _Nonnull data)
    CF_SWIFT_NAME(CGDataConsumer.init(data:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Retains a consumer; null is allowed.
CG_EXTERN CGDataConsumerRef _Nullable CGDataConsumerRetain(CGDataConsumerRef _Nullable consumer)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases a consumer; null is allowed.
CG_EXTERN void CGDataConsumerRelease(CGDataConsumerRef _Nullable consumer)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
