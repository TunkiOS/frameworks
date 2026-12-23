//
//  assert.hpp
//  RenderBox

#pragma once

#include <RenderBox/RBBase.h>

namespace ORB {
void precondition_failure(const char *format, ...) __cold __dead2;
void non_fatal_precondition_failure(const char *format, ...);
} /* ORB */
