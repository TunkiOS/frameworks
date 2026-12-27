#pragma once
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFAvailability.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

/// Declares a symbol that Core Graphics exports, by its C name in C++ too.
#if defined(__cplusplus)
#define CG_EXTERN extern "C" __attribute__((__visibility__("default")))
#else
#define CG_EXTERN extern __attribute__((__visibility__("default")))
#endif

/// Declares a function whose body is in the header.
#define CG_INLINE static __inline__

/// Nullability of a pointer, and nothing for a compiler that has no such notion.
#if defined(__has_feature)
#if __has_feature(nullability)
#define cg_nullable _Nullable
#define cg_nonnull _Nonnull
#endif
#endif
#if !defined(cg_nullable)
#define cg_nullable
#define cg_nonnull
#endif

// How Swift reads these headers. A Core Foundation that doesn't say it (off
// Apple platforms) is one that no Swift reads.
#if !defined(CF_SWIFT_NAME)
#define CF_SWIFT_NAME(name)
#endif
#if !defined(CF_REFINED_FOR_SWIFT)
#define CF_REFINED_FOR_SWIFT
#endif
#if !defined(CF_SWIFT_UNAVAILABLE)
#define CF_SWIFT_UNAVAILABLE(why)
#endif
#if !defined(CF_IMPLICIT_BRIDGING_ENABLED)
#define CF_IMPLICIT_BRIDGING_ENABLED
#define CF_IMPLICIT_BRIDGING_DISABLED
#endif
#if !defined(CF_NOESCAPE)
#define CF_NOESCAPE
#endif
#if !defined(CF_BRIDGED_TYPE)
#define CF_BRIDGED_TYPE(type)
#endif
#if !defined(CF_TYPED_ENUM)
#define CF_TYPED_ENUM
#endif
#if !defined(CF_TYPED_EXTENSIBLE_ENUM)
#define CF_TYPED_EXTENSIBLE_ENUM
#endif
