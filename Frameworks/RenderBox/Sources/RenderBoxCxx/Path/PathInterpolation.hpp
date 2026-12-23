//
//  PathInterpolation.hpp
//  RenderBox

#pragma once

#include <RenderBox/RBBase.h>

#if RB_TARGET_OS_DARWIN

#include <RenderBox/RBPath.h>

namespace ORB::Path {
bool can_interpolate(RBPath from, RBPath to);
RBPath copy_interpolated_path(RBPath from, RBPath to, float amount);
}

#endif /* RB_TARGET_OS_DARWIN */
