//
//  RBPath.cpp
//  RenderBox
//
//  Created by Kyle on 2025/3/25.
//

#include <RenderBox/RBTargetConditionals.h>

#if RB_TARGET_OS_DARWIN

#include <RenderBox/RBPath.h>
#include <RenderBox/RBPathCallbacks.h>
#include "Storage.hpp"
#include "NestedCallbacks.hpp"
#include "PathMapper.hpp"
#include <Util/assert.hpp>
#include <cstring>
#include <algorithm>
#include <vector>
#include <cmath>

// Empty path callbacks (all null) - C++ internal linkage
static const RBPathCallbacks empty_path_callbacks = {
    {},
    nullptr,
    nullptr,
    nullptr,
    nullptr,
    nullptr,
    nullptr,
    nullptr,
    nullptr,
    nullptr,
    nullptr,
};

// Empty path (storage = null)
const RBPath RBPathEmpty = {
    nullptr,
    &empty_path_callbacks,
};

// Null path (storage = 0x1)
const RBPath RBPathNull = {
    reinterpret_cast<RBPathStorage *>(0x1),
    &empty_path_callbacks,
};

RBPath RBPathRetain(RBPath path) {
    auto retain = path.callbacks->retain;
    if (retain != nullptr) {
        path.storage = reinterpret_cast<RBPathStorage *>(
            const_cast<void *>(retain(path.storage))
        );
    }
    return path;
}

void RBPathRelease(RBPath path) {
    auto release = path.callbacks->release;
    if (release != nullptr) {
        release(path.storage);
    }
}

CG_EXTERN bool CGPathIsPrimitive(CGPathRef path);
CG_EXTERN bool CGPathIsRectWithTransform(
    CGPathRef path,
    CGRect *rect,
    CGAffineTransform *transform
);
CG_EXTERN bool CGPathIsEllipseWithTransform(
    CGPathRef path,
    CGRect *rect,
    CGAffineTransform *transform
);
CG_EXTERN bool CGPathIsRoundedRectWithTransform(
    CGPathRef path,
    CGRect *rect,
    CGFloat *cornerWidth,
    CGFloat *cornerHeight,
    CGAffineTransform *transform
);
CG_EXTERN void CGPathAddContinuousRoundedRect(
    CGMutablePathRef path,
    const CGAffineTransform * _Nullable transform,
    CGRect rect,
    CGFloat cornerWidth,
    CGFloat cornerHeight
);

// MARK: - Path Creation

namespace {
static_assert(sizeof(RBPathRectShape) == 0x50);
static_assert(offsetof(RBPathRectShape, transform) == 0x00);
static_assert(offsetof(RBPathRectShape, rect) == 0x30);
static_assert(sizeof(RBPathLineShape) == 0x20);
static_assert(sizeof(RBPathFixedRoundedRectShape) == 0x68);
static_assert(offsetof(RBPathFixedRoundedRectShape, cornerSize) == 0x50);
static_assert(offsetof(RBPathFixedRoundedRectShape, style) == 0x60);
static_assert(sizeof(RBPathStrokeStyle) == 0x30);
static_assert(offsetof(RBPathStrokeStyle, dashCount) == 0x20);
static_assert(offsetof(RBPathStrokeStyle, dash) == 0x28);
static_assert(sizeof(RBPathStrokedShape) == 0x40);
static_assert(offsetof(RBPathStrokedShape, style) == 0x10);
static_assert(sizeof(RBPathShape) == 0x78);

struct RectPathArguments {
    CGRect rect;
    uint8_t element;
    uint8_t padding[7] {};
};

struct UnevenRoundedRectPathArguments {
    CGRect rect;
    CGFloat radii[4];
    bool continuous;
    uint8_t padding[7] {};
};

struct EllipsePathArguments {
    CGRect rect;
};

struct RoundedRectPathArguments {
    CGRect rect;
    CGSize cornerSize;
    bool continuous;
    uint8_t padding[7] {};
};

static_assert(sizeof(RectPathArguments) == 0x28);
static_assert(sizeof(EllipsePathArguments) == 0x20);
static_assert(sizeof(RoundedRectPathArguments) == 0x38);

template<typename Arguments>
struct SingleElementPathStorage {
    uint32_t referenceCount { 1 };
    Arguments arguments;
    bool hasTransform;
    CGAffineTransform transform;

    SingleElementPathStorage(
        const Arguments &arguments,
        const CGAffineTransform *transform
    ) : arguments(arguments),
        hasTransform(transform != nullptr && !CGAffineTransformIsIdentity(*transform)),
        transform(hasTransform ? *transform : CGAffineTransformIdentity) {}

    const CGAffineTransform *transformPointer() const {
        return hasTransform ? &transform : nullptr;
    }
};

using UnevenRoundedRectPathStorage = SingleElementPathStorage<UnevenRoundedRectPathArguments>;
using RectPathStorage = SingleElementPathStorage<RectPathArguments>;
using EllipsePathStorage = SingleElementPathStorage<EllipsePathArguments>;
using RoundedRectPathStorage = SingleElementPathStorage<RoundedRectPathArguments>;

template<typename Storage>
const void *retain_single_element_path(const void *object) {
    auto storage = const_cast<Storage *>(static_cast<const Storage *>(object));
    __atomic_fetch_add(&storage->referenceCount, 1, __ATOMIC_RELAXED);
    return object;
}

template<typename Storage>
void release_single_element_path(const void *object) {
    auto storage = const_cast<Storage *>(static_cast<const Storage *>(object));
    if (__atomic_fetch_sub(&storage->referenceCount, 1, __ATOMIC_ACQ_REL) == 1) {
        delete storage;
    }
}

template<typename Storage>
bool single_element_paths_equal(const void *object, const void *otherObject) {
    auto lhs = static_cast<const Storage *>(object);
    auto rhs = static_cast<const Storage *>(otherObject);
    if (lhs->hasTransform != rhs->hasTransform
        || std::memcmp(&lhs->arguments, &rhs->arguments, sizeof(lhs->arguments)) != 0) {
        return false;
    }
    return !lhs->hasTransform
        || CGAffineTransformEqualToTransform(lhs->transform, rhs->transform);
}

static const RBPathCallbacks rect_path_callbacks = {
    .flags = {},
    .retain = retain_single_element_path<RectPathStorage>,
    .release = release_single_element_path<RectPathStorage>,
    .apply = +[](const void *object, void *info, RBPathApplyCallback callback) -> bool {
        if (callback == nullptr) {
            return true;
        }
        auto storage = static_cast<const RectPathStorage *>(object);
        return callback(
            info,
            static_cast<RBPathElement>(storage->arguments.element),
            reinterpret_cast<const CGFloat *>(&storage->arguments.rect),
            storage->transformPointer()
        );
    },
    .isEqual = single_element_paths_equal<RectPathStorage>,
    .isEmpty = +[](const void *) -> bool { return false; },
    .isSingleElement = +[](const void *) -> bool { return true; },
    .bezierOrder = +[](const void *) -> size_t { return 1; },
    .boundingRect = nullptr,
    .cgPath = nullptr,
    .next = nullptr,
};

static const RBPathCallbacks ellipse_path_callbacks = {
    .flags = {},
    .retain = retain_single_element_path<EllipsePathStorage>,
    .release = release_single_element_path<EllipsePathStorage>,
    .apply = +[](const void *object, void *info, RBPathApplyCallback callback) -> bool {
        if (callback == nullptr) {
            return true;
        }
        auto storage = static_cast<const EllipsePathStorage *>(object);
        return callback(
            info,
            RBPathElementEllipse,
            reinterpret_cast<const CGFloat *>(&storage->arguments.rect),
            storage->transformPointer()
        );
    },
    .isEqual = single_element_paths_equal<EllipsePathStorage>,
    .isEmpty = +[](const void *) -> bool { return false; },
    .isSingleElement = +[](const void *) -> bool { return true; },
    .bezierOrder = +[](const void *) -> size_t { return 3; },
    .boundingRect = nullptr,
    .cgPath = nullptr,
    .next = nullptr,
};

static const RBPathCallbacks rounded_rect_path_callbacks = {
    .flags = {},
    .retain = retain_single_element_path<RoundedRectPathStorage>,
    .release = release_single_element_path<RoundedRectPathStorage>,
    .apply = +[](const void *object, void *info, RBPathApplyCallback callback) -> bool {
        if (callback == nullptr) {
            return true;
        }
        auto storage = static_cast<const RoundedRectPathStorage *>(object);
        return callback(
            info,
            storage->arguments.continuous
                ? RBPathElementFixedRoundedRectContinuous
                : RBPathElementFixedRoundedRectCircular,
            reinterpret_cast<const CGFloat *>(&storage->arguments.rect),
            storage->transformPointer()
        );
    },
    .isEqual = single_element_paths_equal<RoundedRectPathStorage>,
    .isEmpty = +[](const void *) -> bool { return false; },
    .isSingleElement = +[](const void *) -> bool { return true; },
    .bezierOrder = +[](const void *) -> size_t { return 3; },
    .boundingRect = nullptr,
    .cgPath = nullptr,
    .next = nullptr,
};

RBPath make_rect(CGRect rect, const CGAffineTransform *transform, RBPathElement element) {
    if (CGRectIsNull(rect)) {
        return RBPathEmpty;
    }
    RectPathArguments arguments = {};
    arguments.rect = rect;
    arguments.element = static_cast<uint8_t>(element);
    auto storage = new RectPathStorage(arguments, transform);
    return RBPath {
        reinterpret_cast<RBPathStorage *>(storage),
        &rect_path_callbacks,
    };
}
} /* anonymous namespace */

RBPath RBPathMakeWithCGPath(CGPathRef cgPath) {
    if (cgPath == nullptr) {
        return RBPathNull;
    }
    CFRetain(cgPath);
    return RBPath {
        reinterpret_cast<RBPathStorage *>(const_cast<CGPath *>(cgPath)),
        &RBPathCGPathCallbacks,
    };
}

RBPath RBPathMakeRect(CGRect rect, const CGAffineTransform *transform) {
    return make_rect(rect, transform, RBPathElementRect);
}

RBPath RBPathMakeEllipse(CGRect rect, const CGAffineTransform *transform) {
    if (CGRectIsNull(rect)) {
        return RBPathEmpty;
    }
    EllipsePathArguments arguments = { rect };
    auto storage = new EllipsePathStorage(arguments, transform);
    return RBPath {
        reinterpret_cast<RBPathStorage *>(storage),
        &ellipse_path_callbacks,
    };
}

RBPath RBPathMakeRoundedRect(CGRect rect, CGFloat cornerWidth, CGFloat cornerHeight, RBPathRoundedCornerStyle style, const CGAffineTransform *transform) {
    if (cornerWidth == 0 && cornerHeight == 0) {
        return make_rect(rect, transform, RBPathElementRoundedRect);
    }
    if (CGRectIsNull(rect)) {
        return RBPathEmpty;
    }
    RoundedRectPathArguments arguments = {};
    arguments.rect = rect;
    arguments.cornerSize = CGSizeMake(cornerWidth, cornerHeight);
    arguments.continuous = style == RBPathRoundedCornerStyleContinuous;
    auto storage = new RoundedRectPathStorage(arguments, transform);
    return RBPath {
        reinterpret_cast<RBPathStorage *>(storage),
        &rounded_rect_path_callbacks,
    };
}

RBPath RBPathMakeUnevenRoundedRect(CGRect rect, CGFloat topLeftRadius, CGFloat topRightRadius, CGFloat bottomRightRadius, CGFloat bottomLeftRadius, RBPathRoundedCornerStyle style, const CGAffineTransform *transform) {
    if (CGRectIsNull(rect)) {
        return RBPathEmpty;
    }
    if (topLeftRadius == 0 && topRightRadius == 0 && bottomRightRadius == 0 && bottomLeftRadius == 0) {
        return make_rect(rect, transform, RBPathElementRoundedRect);
    }
    static const RBPathCallbacks callbacks = {
        .flags = {},
        .retain = retain_single_element_path<UnevenRoundedRectPathStorage>,
        .release = release_single_element_path<UnevenRoundedRectPathStorage>,
        .apply = +[](const void *object, void *info, RBPathApplyCallback callback) -> bool {
            auto storage = static_cast<const UnevenRoundedRectPathStorage *>(object);
            return callback(info, storage->arguments.continuous
                ? RBPathElementUnevenRoundedRectContinuous : RBPathElementUnevenRoundedRectCircular,
                reinterpret_cast<const CGFloat *>(&storage->arguments.rect), storage->transformPointer());
        },
        .isEqual = single_element_paths_equal<UnevenRoundedRectPathStorage>,
        .isEmpty = +[](const void *) -> bool { return false; },
        .isSingleElement = +[](const void *) -> bool { return true; },
        .bezierOrder = +[](const void *) -> size_t { return 3; },
        .boundingRect = nullptr,
        .cgPath = nullptr,
        .next = nullptr,
    };
    UnevenRoundedRectPathArguments args = {rect, {topLeftRadius, topRightRadius, bottomRightRadius, bottomLeftRadius}, style == RBPathRoundedCornerStyleContinuous};
    return {reinterpret_cast<RBPathStorage *>(new UnevenRoundedRectPathStorage(args, transform)), &callbacks};
}

namespace {
struct WrappedPathStorage {
    uint32_t referenceCount = 1;
    RBPath path;
    RBPathElement element;
    CGAffineTransform transform = CGAffineTransformIdentity;
    CGFloat values[3] = {};
    int32_t cap = 0;
    int32_t join = 0;
    std::vector<CGFloat> dash;

    WrappedPathStorage(RBPath path, RBPathElement element)
        : path(RBPathRetain(path)), element(element) {}
    ~WrappedPathStorage() { RBPathRelease(path); }
};

const RBPathCallbacks wrapped_path_callbacks = {
    .flags = {},
    .retain = retain_single_element_path<WrappedPathStorage>,
    .release = release_single_element_path<WrappedPathStorage>,
    .apply = +[](const void *object, void *info, RBPathApplyCallback callback) -> bool {
        auto &storage = *static_cast<const WrappedPathStorage *>(object);
        ORB::Path::Storage::StrokeInfo stroke{storage.cap, storage.join, storage.dash.size(), storage.dash.data()};
        const void *metadata = storage.element == RBPathElementTransformed ? static_cast<const void *>(&storage.transform)
            : storage.element == RBPathElementStroked ? &stroke : nullptr;
        return callback(info, storage.element, storage.values, metadata)
            && RBPathApplyElements(storage.path, info, callback)
            && callback(info, RBPathElementEnd, storage.values, nullptr);
    },
    .isEqual = +[](const void *a, const void *b) -> bool {
        auto &lhs = *static_cast<const WrappedPathStorage *>(a);
        auto &rhs = *static_cast<const WrappedPathStorage *>(b);
        return lhs.element == rhs.element && CGAffineTransformEqualToTransform(lhs.transform, rhs.transform)
            && std::equal(lhs.values, lhs.values + 3, rhs.values) && lhs.cap == rhs.cap && lhs.join == rhs.join
            && lhs.dash == rhs.dash && RBPathEqualToPath(lhs.path, rhs.path);
    },
    .isEmpty = +[](const void *) -> bool { return false; },
    .isSingleElement = +[](const void *) -> bool { return true; },
    .bezierOrder = nullptr,
    .boundingRect = nullptr,
    .cgPath = nullptr,
    .next = +[](const void *object) -> RBPath { return static_cast<const WrappedPathStorage *>(object)->path; },
};

RBPath nested_path(RBPath path) {
    if (path.callbacks->flags.isExtended) {
        auto *extended = reinterpret_cast<const RBPathCallbacksExtended *>(path.callbacks);
        if (extended->next) { return extended->next(path.storage, extended); }
    } else if (path.callbacks->next) {
        return path.callbacks->next(path.storage);
    }
    auto *callbacks = ORB::Path::NestedCallbacks::get(path.callbacks, 1);
    return {path.storage, reinterpret_cast<const RBPathCallbacks *>(&callbacks->extended)};
}
} // namespace

RBPath RBPathCopyTransformedPath(RBPath path, const CGAffineTransform *transform) {
    if (path.callbacks == &empty_path_callbacks) { return path; }
    auto *storage = new WrappedPathStorage(path, RBPathElementTransformed);
    storage->transform = transform ? *transform : CGAffineTransformIdentity;
    return {reinterpret_cast<RBPathStorage *>(storage), &wrapped_path_callbacks};
}

RBPath RBPathCopyStrokedPath(RBPath path, CGFloat width, int32_t cap, int32_t join, CGFloat miter, CGFloat phase, const CGFloat *dash, size_t count) {
    if (path.callbacks == &empty_path_callbacks) { return RBPathEmpty; }
    auto *storage = new WrappedPathStorage(path, RBPathElementStroked);
    storage->values[0] = width;
    storage->values[1] = miter;
    storage->values[2] = phase;
    storage->cap = cap;
    storage->join = join;
    if (dash && count) { storage->dash.assign(dash, dash + count); }
    return {reinterpret_cast<RBPathStorage *>(storage), &wrapped_path_callbacks};
}

RBPath RBPathCopyTrimmedPath(RBPath path, CGFloat from, CGFloat to) {
    if (path.callbacks == &empty_path_callbacks) { return RBPathEmpty; }
    auto *storage = new WrappedPathStorage(path, RBPathElementTrimmed);
    storage->values[0] = from;
    storage->values[1] = to;
    return {reinterpret_cast<RBPathStorage *>(storage), &wrapped_path_callbacks};
}

bool RBPathIsEmpty(RBPath path) {
    if (path.callbacks == &empty_path_callbacks) {
        return true;
    }
    if (path.callbacks->flags.isExtended) {
        auto extended = reinterpret_cast<const RBPathCallbacksExtended*>(path.callbacks);
        auto isEmptyCallback = extended->isEmpty;
        if (isEmptyCallback) {
            return isEmptyCallback(path.storage, extended);
        } else {
            bool isEmpty = true;
            auto applyCallback = extended->apply;
            if (applyCallback) {
                applyCallback(path.storage, &isEmpty, +[](void * info, RBPathElement element, const CGFloat *points, const void * _Nullable userInfo) -> bool {
                    *((bool *)info) = false;
                    return false;
                }, extended);
            }
            return isEmpty;
        }
    } else {
        auto isEmptyCallback = path.callbacks->isEmpty;
        if (isEmptyCallback) {
            return isEmptyCallback(path.storage);
        } else {
            bool isEmpty = true;
            auto applyCallback = path.callbacks->apply;
            if (applyCallback) {
                applyCallback(path.storage, &isEmpty, +[](void * info, RBPathElement element, const CGFloat *points, const void * _Nullable userInfo) -> bool {
                    *((bool *)info) = false;
                    return false;
                });
            }
            return isEmpty;
        }
    }
}

bool RBPathIsSingleElement(RBPath path) {
    if (path.callbacks == &empty_path_callbacks) {
        return false;
    }
    if (path.callbacks->flags.isExtended) {
        auto extended = reinterpret_cast<const RBPathCallbacksExtended *>(path.callbacks);
        if (extended->isSingleElement != nullptr) {
            return extended->isSingleElement(path.storage, extended);
        }
    } else if (path.callbacks->isSingleElement != nullptr) {
        return path.callbacks->isSingleElement(path.storage);
    }

    ORB::Path::NestedCallbacks::SingleInfo count;
    RBPathApplyElements(path, &count, ORB::Path::NestedCallbacks::single_element_callback);
    return count.count == 1;
}

size_t RBPathGetBezierOrder(RBPath path) {
    if (path.callbacks->flags.isExtended) {
        auto *extended = reinterpret_cast<const RBPathCallbacksExtended *>(path.callbacks);
        return extended->bezierOrder ? extended->bezierOrder(path.storage, extended) : 3;
    }
    return path.callbacks->bezierOrder ? path.callbacks->bezierOrder(path.storage) : 3;
}

bool RBPathApplyElements(RBPath path, void *info, RBPathApplyCallback callback) {
    if (callback == nullptr) {
        return true;
    }
    if (path.callbacks->flags.isExtended) {
        auto extended = reinterpret_cast<const RBPathCallbacksExtended*>(path.callbacks);
        auto applyCallback = extended->apply;
        if (applyCallback) {
            return applyCallback(path.storage, info, callback, extended);
        }
        return true;
    } else {
        auto applyCallback = path.callbacks->apply;
        if (applyCallback) {
            return applyCallback(path.storage, info, callback);
        }
        return true;
    }
}

bool RBPathApplyShape(
    RBPath path,
    bool allowLine,
    void *info,
    RBPathApplyShapeCallback callback
) {
    if (callback == nullptr) {
        return false;
    }

    if (path.callbacks == &RBPathCGPathCallbacks) {
        auto cgPath = reinterpret_cast<CGPathRef>(path.storage);
        if (!CGPathIsPrimitive(cgPath)) {
            return false;
        }

        CGRect rect = CGRectZero;
        CGAffineTransform transform = CGAffineTransformIdentity;
        RBPathShape shape = {};
        if (CGPathIsRectWithTransform(cgPath, &rect, &transform)) {
            shape.rect = { transform, rect };
            callback(info, RBPathShapeTypeRect, &shape);
            return true;
        }
        if (CGPathIsEllipseWithTransform(cgPath, &rect, &transform)) {
            shape.ellipse = { transform, rect };
            callback(info, RBPathShapeTypeEllipse, &shape);
            return true;
        }

        CGFloat cornerWidth = 0;
        CGFloat cornerHeight = 0;
        if (CGPathIsRoundedRectWithTransform(
            cgPath,
            &rect,
            &cornerWidth,
            &cornerHeight,
            &transform
        )) {
            if (cornerWidth == 0 && cornerHeight == 0) {
                shape.rect = { transform, rect };
                callback(info, RBPathShapeTypeRect, &shape);
                return true;
            }
            shape.fixedRoundedRect = {
                transform,
                rect,
                CGSizeMake(cornerWidth, cornerHeight),
                RBPathRoundedCornerStyleCircular,
            };
            callback(info, RBPathShapeTypeFixedRoundedRect, &shape);
            return true;
        }
        return false;
    }

    if (RBPathIsSingleElement(path)) {
        struct ShapeInfo {
            void *info;
            RBPathApplyShapeCallback callback;
            RBPath path;
            bool matched;
        } shapeInfo = { info, callback, path, false };

        RBPathApplyElements(path, &shapeInfo, +[](
            void *rawInfo,
            RBPathElement element,
            const CGFloat *values,
            const void *userInfo
        ) -> bool {
            auto info = static_cast<ShapeInfo *>(rawInfo);
            if (element == RBPathElementTransformed || element == RBPathElementTrimmed || element == RBPathElementStroked) {
                RBPathShape shape = {};
                auto nested = nested_path(info->path);
                RBPathShapeType type;
                if (element == RBPathElementTransformed) {
                    shape.nested = {nested, userInfo ? *static_cast<const CGAffineTransform *>(userInfo) : CGAffineTransformIdentity};
                    type = RBPathShapeTypeNested;
                } else if (element == RBPathElementTrimmed) {
                    shape.trimmed = {nested, values[0], values[1]};
                    type = RBPathShapeTypeTrimmed;
                } else {
                    ORB::Path::Storage::StrokeInfo stroke = {};
                    if (userInfo) { stroke = *static_cast<const ORB::Path::Storage::StrokeInfo *>(userInfo); }
                    static const CGFloat emptyDash = 0;
                    size_t count = stroke.values ? stroke.count : 0;
                    auto *dash = count ? static_cast<const CGFloat *>(stroke.values) : &emptyDash;
                    shape.stroked = {
                        nested,
                        {
                            values[0],
                            static_cast<CGLineCap>(stroke.cap),
                            static_cast<CGLineJoin>(stroke.join),
                            values[1],
                            values[2],
                            count,
                            dash,
                        },
                    };
                    type = RBPathShapeTypeStroked;
                }
                info->callback(info->info, type, &shape);
                info->matched = true;
                return false;
            }
            switch (element) {
            case RBPathElementRect:
            case RBPathElementRoundedRect:
            case RBPathElementEllipse:
            case RBPathElementFixedRoundedRectCircular:
            case RBPathElementFixedRoundedRectContinuous:
            case RBPathElementUnevenRoundedRectCircular:
            case RBPathElementUnevenRoundedRectContinuous:
                break;
            default:
                return false;
            }
            CGAffineTransform transform = userInfo == nullptr
                ? CGAffineTransformIdentity
                : *static_cast<const CGAffineTransform *>(userInfo);
            CGRect rect = CGRectMake(values[0], values[1], values[2], values[3]);
            RBPathShape shape = {};
            RBPathShapeType type;
            switch (element) {
            case RBPathElementRect:
            case RBPathElementRoundedRect:
                shape.rect = { transform, rect };
                type = RBPathShapeTypeRect;
                break;
            case RBPathElementEllipse:
                shape.ellipse = { transform, rect };
                type = RBPathShapeTypeEllipse;
                break;
            case RBPathElementFixedRoundedRectCircular:
            case RBPathElementFixedRoundedRectContinuous:
                shape.fixedRoundedRect = {
                    transform,
                    rect,
                    CGSizeMake(values[4], values[5]),
                    element == RBPathElementFixedRoundedRectContinuous
                        ? RBPathRoundedCornerStyleContinuous
                        : RBPathRoundedCornerStyleCircular,
                };
                type = RBPathShapeTypeFixedRoundedRect;
                break;
            case RBPathElementUnevenRoundedRectCircular:
            case RBPathElementUnevenRoundedRectContinuous:
                shape.unevenRoundedRect = {
                    transform,
                    rect,
                    values[4], values[5], values[6], values[7],
                    element == RBPathElementUnevenRoundedRectContinuous
                        ? RBPathRoundedCornerStyleContinuous
                        : RBPathRoundedCornerStyleCircular,
                };
                type = RBPathShapeTypeUnevenRoundedRect;
                break;
            default:
                return false;
            }
            info->callback(info->info, type, &shape);
            info->matched = true;
            return false;
        });
        return shapeInfo.matched;
    }

    // RenderBox's 6.5.4 implementation takes this branch when the ABI
    // parameter named `allowLine` is false.
    if (!allowLine) {
        struct LineInfo {
            CGPoint points[2];
            uint64_t count;
        } lineInfo = {};

        bool applied = RBPathApplyElements(path, &lineInfo, +[](
            void *rawInfo,
            RBPathElement element,
            const CGFloat *values,
            const void *userInfo
        ) -> bool {
            auto info = static_cast<LineInfo *>(rawInfo);
            if (element == RBPathElementMoveToPoint) {
                if (info->count > 1) {
                    return false;
                }
                info->count = 0;
            } else if (element != RBPathElementAddLineToPoint) {
                return false;
            }
            if (info->count != static_cast<uint64_t>(element)) {
                return false;
            }
            CGPoint point = reinterpret_cast<const CGPoint *>(values)[0];
            if (userInfo != nullptr) {
                point = CGPointApplyAffineTransform(
                    point,
                    *static_cast<const CGAffineTransform *>(userInfo)
                );
            }
            info->points[info->count++] = point;
            return true;
        });
        if (applied && lineInfo.count == 2) {
            RBPathShape shape = {};
            shape.line = { lineInfo.points[0], lineInfo.points[1] };
            callback(info, RBPathShapeTypeLine, &shape);
            return true;
        }
    }

    return false;
}

bool RBPathEqualToPath(RBPath lhs, RBPath rhs) {
    if (lhs.callbacks == rhs.callbacks) {
        if (lhs.storage == rhs.storage) { return true; }
        if (lhs.callbacks->flags.isExtended) {
            auto *extended = reinterpret_cast<const RBPathCallbacksExtended *>(lhs.callbacks);
            if (extended->isEqual) { return extended->isEqual(lhs.storage, rhs.storage, extended); }
        } else if (lhs.callbacks->isEqual) {
            return lhs.callbacks->isEqual(lhs.storage, rhs.storage);
        }
    } else {
        if (lhs.callbacks == &empty_path_callbacks) {
            return lhs.storage == RBPathNull.storage ? false : RBPathIsEmpty(rhs);
        }
        if (rhs.callbacks == &empty_path_callbacks) {
            return rhs.storage == RBPathNull.storage ? false : RBPathIsEmpty(lhs);
        }
    }
    using Storage = ORB::Path::Storage;
    // Only the left stream is normalized by Storage, matching the callback ABI.
    Storage storage(sizeof(Storage));
    RBPathApplyElements(lhs, &storage, ORB::Path::append_element_callback);
    struct Comparison {
        const Storage &storage;
        Storage::Iterator iterator;
    } comparison{storage, {}};
    bool equal = RBPathApplyElements(rhs, &comparison, +[](void *context, RBPathElement type, const CGFloat *points, const void *info) -> bool {
        auto &comparison = *static_cast<Comparison *>(context);
        Storage::Element element;
        if (!comparison.iterator.next(comparison.storage, element) || type != element.type) { return false; }
        for (size_t index = 0; index < Storage::argument_count(type); ++index) {
            if (element.points[index] != points[index]) { return false; }
        }
        if (!info && !element.hasInfo) { return true; }
        switch (type) {
        case RBPathElementCloseSubpath:
        case RBPathElementEnd:
        case RBPathElementTrimmed:
        case RBPathElementDilateGlyph:
        case RBPathElementOffset:
            return true;
        case RBPathElementStroked:
        case RBPathElementClipStroke: {
            Storage::StrokeInfo defaults{0, type == RBPathElementClipStroke ? 1 : 0, 0, nullptr};
            auto &a = element.hasInfo ? element.metadata.stroke : defaults;
            auto &b = info ? *static_cast<const Storage::StrokeInfo *>(info) : defaults;
            if (a.cap != b.cap || a.join != b.join || a.count != b.count) { return false; }
            if (type == RBPathElementStroked) {
                auto *av = static_cast<const CGFloat *>(a.values), *bv = static_cast<const CGFloat *>(b.values);
                for (size_t index = 0; index < a.count; ++index) { if (av[index] != bv[index]) { return false; } }
            } else {
                auto *av = static_cast<const Storage::StrokeRecord *>(a.values), *bv = static_cast<const Storage::StrokeRecord *>(b.values);
                for (size_t index = 0; index < a.count; ++index) {
                    if (av[index].type != bv[index].type) { return false; }
                    float ap[3], bp[3];
                    std::memcpy(ap, av[index].values, sizeof(ap));
                    std::memcpy(bp, bv[index].values, sizeof(bp));
                    if (!std::equal(ap, ap + 3, bp)) { return false; }
                }
            }
            return true;
        }
        case RBPathElementBoolean: {
            const uint8_t defaults[2] = {};
            auto *a = element.hasInfo ? element.metadata.boolean : defaults;
            auto *b = info ? static_cast<const uint8_t *>(info) : defaults;
            return a[0] == b[0] && a[1] == b[1];
        }
        default: {
            CGAffineTransform a = CGAffineTransformIdentity;
            if (element.hasInfo) { std::memcpy(&a, element.metadata.transform, sizeof(a)); }
            auto &b = info ? *static_cast<const CGAffineTransform *>(info) : CGAffineTransformIdentity;
            return CGAffineTransformEqualToTransform(a, b);
        }
        }
    });
    return equal && comparison.iterator.offset >= storage.actual_size();
}

CGPathRef RBPathCopyCGPath(RBPath path) {
    if (path.callbacks == &empty_path_callbacks) {
        return CGPathCreateMutable();
    }

    CGPathRef result = nullptr;
    if (path.callbacks->flags.isExtended) {
        auto extended = reinterpret_cast<const RBPathCallbacksExtended *>(path.callbacks);
        if (extended->cgPath != nullptr) {
            result = extended->cgPath(path.storage, extended);
        }
    } else if (path.callbacks->cgPath != nullptr) {
        result = path.callbacks->cgPath(path.storage);
    }
    if (result != nullptr) {
        return CGPathRetain(result);
    }

    return ORB::Path::copy_cg_path(path);
}

CGRect RBPathGetBoundingRect(RBPath path) {
    if (path.callbacks->flags.isExtended) {
        auto extended = reinterpret_cast<const RBPathCallbacksExtended *>(path.callbacks);
        if (extended->boundingRect != nullptr) {
            return extended->boundingRect(path.storage, extended);
        }
    } else if (path.callbacks->boundingRect != nullptr) {
        return path.callbacks->boundingRect(path.storage);
    }

    struct PrimitiveBounds { CGRect rect; bool matched; } bounds{CGRectNull, false};
    if (RBPathIsSingleElement(path)) {
        RBPathApplyShape(path, true, &bounds, +[](void *context, RBPathShapeType type, const RBPathShape *shape) {
            auto &bounds = *static_cast<PrimitiveBounds *>(context);
            switch (type) {
            case RBPathShapeTypeRect:
            case RBPathShapeTypeEllipse:
            case RBPathShapeTypeFixedRoundedRect:
            case RBPathShapeTypeUnevenRoundedRect:
                bounds.rect = CGRectApplyAffineTransform(shape->rect.rect, shape->rect.transform);
                bounds.matched = true;
                break;
            case RBPathShapeTypeNested:
                bounds.rect = CGRectApplyAffineTransform(RBPathGetBoundingRect(shape->nested.path), shape->nested.transform);
                bounds.matched = true;
                break;
            default: break;
            }
        });
        if (bounds.matched) { return bounds.rect; }
    }

    CGPathRef cgPath = RBPathCopyCGPath(path);
    CGRect result = CGPathGetPathBoundingBox(cgPath);
    CGPathRelease(cgPath);
    return result;
}

bool RBPathContainsPoint(RBPath path, CGPoint point, bool eoFill) {
    return RBPathContainsPoints(path, 1, &point, eoFill, nullptr);
}

namespace {
using FloatPoint = float __attribute__((ext_vector_type(2)));

struct PathWinding {
    FloatPoint queries[64];
    int winding[64] = {};
    size_t count;
    FloatPoint minimum, maximum;
    FloatPoint start = {}, current = {};

    static FloatPoint narrow(CGPoint p) { return {static_cast<float>(p.x), static_cast<float>(p.y)}; }

    void line(FloatPoint end) {
        auto from = current;
        current = end;
        auto delta = end - from;
        if (std::abs(delta.y) < 0.0001f) { return; }
        for (size_t i = 0; i < count; ++i) {
            float t = (queries[i].y - from.y) / delta.y;
            if (t >= 0 && t <= 1 && std::fma(delta.x, t, from.x) > queries[i].x) {
                winding[i] += delta.y > 0 ? 1 : -1;
            }
        }
    }

    void close() {
        if (current.x != start.x || current.y != start.y) { line(start); }
    }

    void cubic(CGPoint cp1, CGPoint cp2, CGPoint endpoint) {
        auto a = current, b = narrow(cp1), c = narrow(cp2), d = narrow(endpoint);
        float minX = std::min({a.x, b.x, c.x, d.x}), minY = std::min({a.y, b.y, c.y, d.y});
        float maxX = std::max({a.x, b.x, c.x, d.x}), maxY = std::max({a.y, b.y, c.y, d.y});
        if (minY > maximum.y || maxX < minimum.x || maxY < minimum.y) { current = d; return; }
        if (minX > maximum.x) { line(d); return; }
        auto e = c - (b + b) + a, f = b - (c + c) + d;
        float x = std::max(std::abs(e.x), std::abs(f.x));
        float y = std::max(std::abs(e.y), std::abs(f.y));
        float estimate = std::ceil(std::sqrt(std::sqrt(x * x + y * y)));
        if (!std::isfinite(estimate)) { current = d; return; }
        int segments = static_cast<int>(std::min(estimate, 1024.0f));
        if (segments >= 2) {
            auto first = (b - a) * 3.0f;
            FloatPoint second, third;
            for (size_t axis = 0; axis != 2; ++axis) {
                second[axis] = std::fma(3.0f, c[axis] - b[axis], -first[axis]);
                third[axis] = d[axis] - (std::fma(3.0f, b[axis] - a[axis], a[axis]) + second[axis]);
            }
            float dt = 1.0f / segments, dt2 = dt * dt, dt3 = dt2 * dt;
            FloatPoint delta1, delta2, delta3 = (third * 6.0f) * dt3;
            second *= dt2;
            for (size_t axis = 0; axis != 2; ++axis) {
                delta2[axis] = std::fma(2.0f, second[axis], delta3[axis]);
                delta1[axis] = std::fma(third[axis], dt3, std::fma(first[axis], dt, second[axis]));
            }
            for (int step = 1; step < segments; ++step) {
                a += delta1;
                delta1 += delta2;
                delta2 += delta3;
                line(a);
            }
        }
        line(d);
    }
};
} // namespace

uint64_t RBPathContainsPoints(RBPath path, uint64_t count, const CGPoint *points, bool eoFill, const CGAffineTransform *transform) {
    if (count == 0) { return 0; }
    PathWinding state{};
    state.count = std::min<uint64_t>(count, 64);
    state.minimum = {INFINITY, INFINITY};
    state.maximum = {-INFINITY, -INFINITY};
    for (size_t i = 0; i < state.count; ++i) {
        CGPoint point = transform ? CGPointApplyAffineTransform(points[i], *transform) : points[i];
        state.queries[i] = PathWinding::narrow(point);
        for (size_t axis = 0; axis != 2; ++axis) {
            state.minimum[axis] = std::fmin(state.minimum[axis], state.queries[i][axis]);
            state.maximum[axis] = std::fmax(state.maximum[axis], state.queries[i][axis]);
        }
    }
    auto bounds = RBPathGetBoundingRect(path);
    bool pointQuery = state.minimum.x == state.maximum.x && state.minimum.y == state.maximum.y;
    CGRect queryBounds = CGRectMake(state.minimum.x, state.minimum.y, state.maximum.x - state.minimum.x, state.maximum.y - state.minimum.y);
    if (pointQuery ? !CGRectContainsPoint(bounds, CGPointMake(state.minimum.x, state.minimum.y)) : !CGRectIntersectsRect(bounds, queryBounds)) { return 0; }
    auto cgPath = RBPathCopyCGPath(path);
    CGPathApply(cgPath, &state, +[](void *info, const CGPathElement *element) {
        auto &state = *static_cast<PathWinding *>(info);
        auto *p = element->points;
        switch (element->type) {
        case kCGPathElementMoveToPoint:
            state.close();
            state.current = state.start = PathWinding::narrow(p[0]);
            break;
        case kCGPathElementAddLineToPoint: state.line(PathWinding::narrow(p[0])); break;
        case kCGPathElementAddQuadCurveToPoint: {
            CGPoint c1 = {std::fma(2.0, p[0].x, state.current.x) / 3, std::fma(2.0, p[0].y, state.current.y) / 3};
            CGPoint c2 = {std::fma(2.0, p[0].x, p[1].x) / 3, std::fma(2.0, p[0].y, p[1].y) / 3};
            state.cubic(c1, c2, p[1]);
            break;
        }
        case kCGPathElementAddCurveToPoint: state.cubic(p[0], p[1], p[2]); break;
        case kCGPathElementCloseSubpath: state.close(); break;
        }
    });
    state.close();
    CGPathRelease(cgPath);
    uint64_t result = 0;
    for (size_t i = 0; i < state.count; ++i) {
        if (eoFill ? (state.winding[i] & 1) != 0 : state.winding[i] != 0) { result |= uint64_t(1) << i; }
    }
    return result;
}

#endif /* RB_TARGET_OS_DARWIN */
