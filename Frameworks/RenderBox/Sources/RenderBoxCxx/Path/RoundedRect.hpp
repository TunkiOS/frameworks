#pragma once

#include <RenderBox/RBTargetConditionals.h>

#if RB_TARGET_OS_DARWIN
#include <RenderBox/RBPath.h>

namespace ORB::Path {
void add_rounded_rect(CGMutablePathRef path, RBPathElement element, const CGFloat *values, const CGAffineTransform *transform);
}
#endif /* RB_TARGET_OS_DARWIN */
