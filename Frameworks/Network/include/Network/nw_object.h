#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <os/object.h>
#include <TargetConditionals.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__

API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void *nw_retain(void *obj);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_release(void *obj);
#else

@protocol OS_nw_object <NSObject>
@end

typedef NSObject<OS_nw_object> *nw_object_t __attribute__((objc_independent_class));
#endif
#ifndef __OBJC__
struct nw_object;
typedef struct nw_object *nw_object_t;
#endif

#ifdef __cplusplus
}
#endif
