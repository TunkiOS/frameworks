//
//  PathStorageObject.hpp
//  RenderBox

#pragma once

#include <RenderBox/RBBase.h>

#if RB_TARGET_OS_DARWIN

#include <RenderBox/RBPath.h>

namespace ORB::Path {
class Storage;
RBPath copy_storage_path(const Storage &storage);
}

#endif /* RB_TARGET_OS_DARWIN */
