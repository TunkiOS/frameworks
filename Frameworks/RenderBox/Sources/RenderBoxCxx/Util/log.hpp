//
//  log.hpp
//  RenderBox

#pragma once

#include <RenderBox/RBBase.h>

#if RB_TARGET_OS_DARWIN

#include <os/log.h>

RB_ASSUME_NONNULL_BEGIN

namespace ORB {
os_log_t misc_log();
os_log_t error_log();
} /* ORB */

RB_ASSUME_NONNULL_END

#endif /* RB_TARGET_OS_DARWIN */
