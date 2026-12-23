//
//  NestedCallbacks.hpp
//  RenderBox

#pragma once

#include <RenderBox/RBBase.h>

#if RB_TARGET_OS_DARWIN

#include <RenderBox/RBPathCallbacks.h>
#include "Storage.hpp"

RB_ASSUME_NONNULL_BEGIN

namespace ORB {
namespace Path {

struct NestedCallbacks {
    struct ApplyInfo {
        void *context;
        RBPathApplyCallback callback;
        size_t targetDepth;
        size_t currentDepth;
        bool reachedEnd;
    };

    struct SingleInfo {
        size_t targetDepth = 0;
        size_t currentDepth = 0;
        size_t count = 0;
        bool pendingClose = false;
    };

    RBPathCallbacksExtended extended;
    const RBPathCallbacks *originalCallbacks;
    size_t nestedIndex;

    static const NestedCallbacks *get(const RBPathCallbacks *callbacks, size_t index);
    static bool is_nesting_element(RBPathElement element) RB_NOEXCEPT;
    static bool apply_elements_callback(void *info, RBPathElement element, const CGFloat *points, const void * _Nullable userInfo);
    static bool single_element_callback(void *info, RBPathElement element, const CGFloat *points, const void * _Nullable userInfo);
    static bool apply_elements_fast(const Storage &storage, void *info);
    static bool single_element_fast(const Storage &storage, void *info);
    static bool first_element(const Storage &storage, Storage::Iterator &iterator, size_t depth);

private:
    NestedCallbacks(const RBPathCallbacks *callbacks, size_t index);
};

static_assert(sizeof(NestedCallbacks) == 0x68, "NestedCallbacks size mismatch");
static_assert(offsetof(NestedCallbacks, originalCallbacks) == 0x58, "originalCallbacks offset mismatch");
static_assert(offsetof(NestedCallbacks, nestedIndex) == 0x60, "nestedIndex offset mismatch");

} /* Path */
} /* ORB */

RB_ASSUME_NONNULL_END

#endif /* RB_TARGET_OS_DARWIN */
