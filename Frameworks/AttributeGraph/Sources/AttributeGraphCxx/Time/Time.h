#include <stdint.h>

#include "AttributeGraphCxx/AGBase.h"

AG_ASSUME_NONNULL_BEGIN

namespace IAG {

double current_time();
double absolute_time_to_seconds(uint64_t ticks);

} // namespace IAG

AG_ASSUME_NONNULL_END
