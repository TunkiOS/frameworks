//
//  PathMapper.hpp
//  RenderBox

#pragma once

#include <RenderBox/RBBase.h>

#if RB_TARGET_OS_DARWIN

#include <RenderBox/RBPath.h>

namespace ORB {
namespace Path {
class Storage;
CGPathRef copy_cg_path(RBPath path);
bool apply_mapped_path(RBPath path, void *info, RBPathApplierCallback callback);
bool apply_mapping_element(void *context, RBPathElement element, const CGFloat *values, const void *info);
bool apply_mapped_storage(const Storage &storage, void *context, size_t depth);
void invalidate_mapped_storage(uint32_t identifier);
} /* Path */
} /* ORB */

#endif /* RB_TARGET_OS_DARWIN */
