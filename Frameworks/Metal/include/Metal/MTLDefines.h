#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>

// What the headers of frameworks above this one, and programs, declare things with.
#define MTL_EXPORT __attribute__((visibility("default")))
#define MTL_INTERN __attribute__((visibility("hidden")))
#ifdef __cplusplus
#define MTL_EXTERN extern "C" MTL_EXPORT
#define MTL_EXTERN_NO_EXPORT extern "C" MTL_INTERN
#else
#define MTL_EXTERN extern MTL_EXPORT
#define MTL_EXTERN_NO_EXPORT extern MTL_INTERN
#endif
#define MTL_INLINE static inline
