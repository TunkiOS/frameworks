#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <os/object.h>
#include <TargetConditionals.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__

/// Keeps an object, for programs in C.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void *nw_retain(void *obj);
/// Lets go of an object, for programs in C.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_release(void *obj);
#else

@protocol OS_nw_object <NSObject>
@end

/// Any object of this framework.
typedef NSObject<OS_nw_object> *nw_object_t __attribute__((objc_independent_class));

#if !__has_feature(objc_arc)
/// Keeps an object.
#define nw_retain(object) [(object) retain]
/// Lets go of an object.
#define nw_release(object) [(object) release]
#endif
#endif
#ifndef __OBJC__
struct nw_object;
/// Any object of this framework.
typedef struct nw_object *nw_object_t;
#endif

#ifdef __cplusplus
}
#endif
