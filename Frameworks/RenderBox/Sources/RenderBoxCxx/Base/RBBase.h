//
//  RBBase.h
//  RenderBox

#pragma once

#if DEBUG
#define RB_ASSERTION
#else
#undef RB_ASSERTION
#endif

#if __has_attribute(cold)
#define __cold          __attribute__((__cold__))
#else
#define __cold
#endif

#if __has_attribute(noreturn)
#define __dead2         __attribute__((__noreturn__))
#else
#define __dead2
#endif

#if defined(__cplusplus)
#define RB_NOEXCEPT noexcept
#else
#define RB_NOEXCEPT
#endif

#if defined(__GNUC__)
#define RB_INLINE __inline__ __attribute__((always_inline))
#elif defined(__cplusplus)
#define RB_INLINE inline
#else
#define RB_INLINE
#endif

#if defined(__cplusplus)
#define RB_CONSTEXPR constexpr
#else
#define RB_CONSTEXPR
#endif

#if __has_attribute(noescape)
#define RB_NOESCAPE __attribute__((noescape))
#else
#define RB_NOESCAPE
#endif

#include <CoreFoundation/CoreFoundation.h>
#include <stdint.h>
#include <stdbool.h>
#include <RenderBox/RBSwiftSupport.h>
#include <RenderBox/RBTargetConditionals.h>

// TODO: Define RB_ENUM, RB_OPTIONS, and related macros directly instead of
// forwarding to CF_* so behavior does not depend on platform CoreFoundation headers.
#define RB_ENUM CF_ENUM
#define RB_CLOSED_ENUM CF_CLOSED_ENUM
// On Darwin, ClangImporter only recognizes the C++ anonymous-enum OptionSet
// expansion when it originates from a macro literally named `CF_OPTIONS` or
// `NS_OPTIONS`, so Darwin must forward `RB_OPTIONS` to `CF_OPTIONS`.
// On non-Darwin platforms, swift-corelibs-foundation expands `CF_OPTIONS` to
// `_type _name; enum ... : _type` in C++ mode, which imports `_name` as a raw
// integer typealias under `.interoperabilityMode(.Cxx)` and breaks cross-module
// deserialization with non-C++-interop Swift targets; use the named `flag_enum`
// form there so C and C++ modes import the same OptionSet type.
#if !RB_TARGET_OS_DARWIN && (__cplusplus) && __CF_ENUM_FIXED_IS_AVAILABLE
#define RB_OPTIONS(_type, _name) int __RB_OPTIONS_ ## _name; enum __CF_OPTIONS_ATTRIBUTES _name : _type; typedef enum _name _name; enum _name : _type
#else
#define RB_OPTIONS CF_OPTIONS
#endif
#define RB_EXTERN_C_BEGIN CF_EXTERN_C_BEGIN
#define RB_EXTERN_C_END CF_EXTERN_C_END
#define RB_ASSUME_NONNULL_BEGIN CF_ASSUME_NONNULL_BEGIN
#define RB_ASSUME_NONNULL_END CF_ASSUME_NONNULL_END
#define RB_IMPLICIT_BRIDGING_ENABLED CF_IMPLICIT_BRIDGING_ENABLED
#define RB_IMPLICIT_BRIDGING_DISABLED CF_IMPLICIT_BRIDGING_DISABLED
#define RB_EXPORT CF_EXPORT
#define RB_BRIDGED_TYPE CF_BRIDGED_TYPE

#if RB_TARGET_OS_DARWIN && __OBJC__
#define RB_OBJC_FOUNDATION 1
#else
#define RB_OBJC_FOUNDATION 0
#endif /* TARGET_OS_DARWIN && __OBJC__ */
