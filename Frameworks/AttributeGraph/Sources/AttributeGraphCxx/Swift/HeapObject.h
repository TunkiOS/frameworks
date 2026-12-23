#pragma once

#include "AttributeGraphCxx/AGBase.h"

namespace IAG {
namespace swift {

AG_NOINLINE
AG_OPTNONE void *_Nullable retain(const void *_Nullable object) noexcept;

AG_NOINLINE AG_OPTNONE void release(const void *_Nullable object) noexcept;

} // namespace swift
} // namespace IAG
