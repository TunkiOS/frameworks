#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __IOHIDEventSystemClient;
typedef struct __IOHIDEventSystemClient *IOHIDEventSystemClientRef;
IOHIDEventSystemClientRef _Nonnull IOHIDEventSystemClientCreateSimpleClient(CFAllocatorRef _Nullable allocator);
Boolean IOHIDEventSystemClientSetProperty(IOHIDEventSystemClientRef _Nonnull client, CFStringRef _Nonnull key, CFTypeRef _Nonnull property);
CFTypeRef _Nullable IOHIDEventSystemClientCopyProperty(IOHIDEventSystemClientRef _Nonnull client, CFStringRef _Nonnull key);
CFTypeID IOHIDEventSystemClientGetTypeID(void);
CFArrayRef _Nullable IOHIDEventSystemClientCopyServices(IOHIDEventSystemClientRef _Nonnull client);

#ifdef __cplusplus
}
#endif
