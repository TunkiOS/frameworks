#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __IOHIDServiceClient;
typedef struct __IOHIDServiceClient *IOHIDServiceClientRef;
Boolean IOHIDServiceClientSetProperty(IOHIDServiceClientRef _Nonnull service, CFStringRef _Nonnull key, CFTypeRef _Nonnull property);
CFTypeRef _Nullable IOHIDServiceClientCopyProperty(IOHIDServiceClientRef _Nonnull service, CFStringRef _Nonnull key);
CFTypeID IOHIDServiceClientGetTypeID(void);
CFTypeRef _Nonnull IOHIDServiceClientGetRegistryID(IOHIDServiceClientRef _Nonnull service);
boolean_t IOHIDServiceClientConformsTo(IOHIDServiceClientRef _Nonnull service, uint32_t usagePage, uint32_t usage);

#ifdef __cplusplus
}
#endif
