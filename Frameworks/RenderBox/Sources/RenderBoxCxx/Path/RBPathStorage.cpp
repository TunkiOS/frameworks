//
//  RBPathStorage.cpp
//  RenderBox

#include <RenderBox/RBTargetConditionals.h>

#if RB_TARGET_OS_DARWIN

#include <RenderBox/RBPathStorage.h>
#include "Storage.hpp"
#include <Util/assert.hpp>
#include <new>

using namespace ORB;

namespace ORB {
namespace Path {
bool append_element_callback(void * info, RBPathElement element, const CGFloat *points, const void * _Nullable userInfo) {
    reinterpret_cast<Storage *>(info)->append_element(element, points, userInfo);
    return true;
}
} /* Path */
} /* ORB */

void RBPathStorageInit(RBPathStorageRef dst, size_t capacity, RBPathStorageRef source) {
    if (source != nullptr) {
        new (dst) RBPathStorage{ORB::Path::Storage(capacity, source->storage)};
    } else {
        new (dst) RBPathStorage{ORB::Path::Storage(capacity)};
    }
}

void RBPathStorageDestroy(RBPathStorageRef storage) {
    storage->storage.~Storage();
}

void RBPathStorageClear(RBPathStorageRef storage) {
    storage->storage.clear();
}

void RBPathStorageAppendElement(RBPathStorageRef storage, RBPathElement element, const CGFloat * points, const void * userInfo) {
    storage->storage.append_element(element, points, userInfo);
}

bool RBPathStorageAppendPath(RBPathStorageRef storage, RBPath path) {
    if (path.storage == storage) {
        ORB::Path::Storage snapshot(sizeof(ORB::Path::Storage));
        if (!RBPathApplyElements(path, &snapshot, ORB::Path::append_element_callback)) {
            return false;
        }
        storage->storage.append_storage(snapshot);
        return true;
    }
    return RBPathApplyElements(path, storage, ORB::Path::append_element_callback);
}

bool RBPathStorageApplyElements(RBPathStorageRef storage, void *info, RBPathApplyCallback callback) {
    return storage->storage.apply_elements(info, callback);
}

bool RBPathStorageIsEmpty(RBPathStorageRef storage) {
    return storage->storage.isEmpty();
}

bool RBPathStorageEqualToStorage(RBPathStorageRef lhs, RBPathStorageRef rhs) {
    return lhs->storage == rhs->storage;
}

bool RBPathStorageIsSingleElement(RBPathStorageRef storage) {
    return storage->storage.flags().isSingleElement();
}

size_t RBPathStorageGetBezierOrder(RBPathStorageRef storage) {
    return storage->storage.flags().bezierOrder();
}

CGRect RBPathStorageGetBoundingRect(RBPathStorageRef storage) {
    return storage->storage.bounding_rect();
}

CGPathRef RBPathStorageGetCGPath(RBPathStorageRef storage) {
    return storage->storage.cgpath();
}

#endif /* RB_TARGET_OS_DARWIN */
