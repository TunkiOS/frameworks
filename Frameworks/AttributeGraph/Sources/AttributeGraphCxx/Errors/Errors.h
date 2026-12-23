#pragma once

#include "AttributeGraphCxx/AGBase.h"

AG_ASSUME_NONNULL_BEGIN

namespace IAG {

[[noreturn]] void precondition_failure(const char *format, ...);
void non_fatal_precondition_failure(const char *format, ...);

} // namespace IAG

AG_ASSUME_NONNULL_END
