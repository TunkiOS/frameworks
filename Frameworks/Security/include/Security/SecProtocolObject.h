#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <os/object.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__

/// Retains an object for TLS, and gives it back.
__attribute__((visibility("default"))) void *sec_retain(void *obj);
/// Releases an object for TLS.
__attribute__((visibility("default"))) void sec_release(void *obj);
#else

@protocol OS_sec_object <NSObject>
@end

typedef NSObject<OS_sec_object> *sec_object_t __attribute__((objc_independent_class));
#endif
#ifndef __OBJC__
struct sec_object;
typedef struct sec_object *sec_object_t;
#endif

#ifdef __cplusplus
}
#endif
