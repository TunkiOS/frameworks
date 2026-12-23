//
//  RBPathCallbacks.h
//  RenderBox
//
//  Audited for 6.5.1
//  Status: Complete

#pragma once

#include <RenderBox/RBBase.h>

#if RB_TARGET_OS_DARWIN

#include <RenderBox/RBPath.h>
#include <stddef.h>
#include <CoreGraphics/CoreGraphics.h>

RB_ASSUME_NONNULL_BEGIN

RB_IMPLICIT_BRIDGING_ENABLED

RB_EXTERN_C_BEGIN

/// Flags for path callbacks
typedef struct RB_SWIFT_NAME(RBPath.CallbacksFlags) RBPathCallbacksFlags {
    uint8_t unknown0;
    uint8_t unknown1;
    bool isExtended;
    uint8_t padding[5];
} RBPathCallbacksFlags;

/// Callbacks structure for path operations
/// This allows different path storage types (CGPath, custom storage, etc.) to provide their own implementations
typedef struct RB_SWIFT_NAME(RBPath.Callbacks) RBPathCallbacks {
    RBPathCallbacksFlags flags;
    const void * _Nonnull (* _Nullable retain)(const void *object);
    void (* _Nullable release)(const void *object);
    bool (* _Nullable apply)(const void *object, void * info, RBPathApplyCallback _Nullable callback);
    bool (* _Nullable isEqual)(const void *object, const void *otherObject);
    bool (* _Nullable isEmpty)(const void *object);
    bool (* _Nullable isSingleElement)(const void *object);
    size_t (* _Nullable bezierOrder)(const void *object);
    CGRect (* _Nullable boundingRect)(const void *object);
    CGPathRef _Nullable (* _Nullable cgPath)(const void *object);
    RBPath (* _Nullable next)(const void *object);
} RBPathCallbacks;

// static_assert without message requires C23 or C++17
#if defined(__cplusplus) || (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 202311L)
static_assert(sizeof(struct RBPathCallbacks) == 0x58);
static_assert(offsetof(struct RBPathCallbacks, flags) == 0x00);
static_assert(offsetof(struct RBPathCallbacks, retain) == 0x08);
static_assert(offsetof(struct RBPathCallbacks, release) == 0x10);
static_assert(offsetof(struct RBPathCallbacks, apply) == 0x18);
static_assert(offsetof(struct RBPathCallbacks, isEqual) == 0x20);
static_assert(offsetof(struct RBPathCallbacks, isEmpty) == 0x28);
static_assert(offsetof(struct RBPathCallbacks, isSingleElement) == 0x30);
static_assert(offsetof(struct RBPathCallbacks, bezierOrder) == 0x38);
static_assert(offsetof(struct RBPathCallbacks, boundingRect) == 0x40);
static_assert(offsetof(struct RBPathCallbacks, cgPath) == 0x48);
static_assert(offsetof(struct RBPathCallbacks, next) == 0x50);
#endif

/// Extended callbacks structure with additional extended callbacks argument
typedef struct RB_SWIFT_NAME(RBPath.CallbacksExtended) RBPathCallbacksExtended {
    RBPathCallbacksFlags flags;
    const void * _Nonnull (* _Nullable retain)(const void *object);
    void (* _Nullable release)(const void *object);
    bool (* _Nullable apply)(const void *object, void * info, RBPathApplyCallback _Nullable callback, const struct RBPathCallbacksExtended *extended);
    bool (* _Nullable isEqual)(const void *object, const void *otherObject, const struct RBPathCallbacksExtended *extended);
    bool (* _Nullable isEmpty)(const void *object, const struct RBPathCallbacksExtended *extended);
    bool (* _Nullable isSingleElement)(const void *object, const struct RBPathCallbacksExtended *extended);
    size_t (* _Nullable bezierOrder)(const void *object, const struct RBPathCallbacksExtended *extended);
    CGRect (* _Nullable boundingRect)(const void *object, const struct RBPathCallbacksExtended *extended);
    CGPathRef _Nullable (* _Nullable cgPath)(const void *object, const struct RBPathCallbacksExtended *extended);
    RBPath (* _Nullable next)(const void *object, const struct RBPathCallbacksExtended *extended);
} RBPathCallbacksExtended;

// static_assert without message requires C23 or C++17
#if defined(__cplusplus) || (defined(__STDC_VERSION__) && __STDC_VERSION__ >= 202311L)
static_assert(sizeof(struct RBPathCallbacksExtended) == 0x58);
static_assert(offsetof(struct RBPathCallbacksExtended, flags) == 0x00);
static_assert(offsetof(struct RBPathCallbacksExtended, retain) == 0x08);
static_assert(offsetof(struct RBPathCallbacksExtended, release) == 0x10);
static_assert(offsetof(struct RBPathCallbacksExtended, apply) == 0x18);
static_assert(offsetof(struct RBPathCallbacksExtended, isEqual) == 0x20);
static_assert(offsetof(struct RBPathCallbacksExtended, isEmpty) == 0x28);
static_assert(offsetof(struct RBPathCallbacksExtended, isSingleElement) == 0x30);
static_assert(offsetof(struct RBPathCallbacksExtended, bezierOrder) == 0x38);
static_assert(offsetof(struct RBPathCallbacksExtended, boundingRect) == 0x40);
static_assert(offsetof(struct RBPathCallbacksExtended, cgPath) == 0x48);
static_assert(offsetof(struct RBPathCallbacksExtended, next) == 0x50);
#endif

/// Global callbacks for CGPath-backed paths
RB_EXPORT
const RBPathCallbacks RBPathCGPathCallbacks RB_REFINED_FOR_SWIFT;

static RB_INLINE const RBPathCallbacks *_RBPathCallbacksGetCGPath(void)
    RB_SWIFT_NAME(getter:RBPathCallbacks.cgPath()) {
    return &RBPathCGPathCallbacks;
}

RB_EXTERN_C_END

RB_IMPLICIT_BRIDGING_DISABLED

RB_ASSUME_NONNULL_END

#endif /* RB_TARGET_OS_DARWIN */
