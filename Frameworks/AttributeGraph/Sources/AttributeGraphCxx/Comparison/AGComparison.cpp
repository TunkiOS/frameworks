#include "AGComparison-Private.h"

#include "Comparison/LayoutDescriptor.h"
#include "Swift/ContextDescriptor.h"
#include "Swift/Metadata.h"

const void *AGComparisonStateGetDestination(AGComparisonState state) { return state->destination; }

const void *AGComparisonStateGetSource(AGComparisonState state) { return state->source; }

AGFieldRange AGComparisonStateGetFieldRange(AGComparisonState state) { return state->field_range; }

AGTypeID AGComparisonStateGetFieldType(AGComparisonState state) { return state->field_type; }

bool AGCompareValues(const void *destination, const void *source, AGTypeID type_id, AGComparisonOptions options) {
    const auto *type = reinterpret_cast<const IAG::swift::metadata *>(type_id);
    const auto *layout = IAG::LayoutDescriptor::fetch(*type, options, 0);
    if (layout == IAG::ValueLayoutTrivial) {
        layout = nullptr;
    }
    return IAG::LayoutDescriptor::compare(layout, (const unsigned char *)destination, (const unsigned char *)source,
                                          type->vw_size(), options);
}

const unsigned char *AGPrefetchCompareValues(AGTypeID type_id, AGComparisonOptions options, uint32_t priority) {
    const auto *type = reinterpret_cast<const IAG::swift::metadata *>(type_id);
    return IAG::LayoutDescriptor::fetch(*type, options, priority);
}

void AGOverrideComparisonForTypeDescriptor(void *descriptor, AGComparisonMode mode) {
    IAG::LayoutDescriptor::add_type_descriptor_override(
        reinterpret_cast<const IAG::swift::context_descriptor *>(descriptor), mode);
}
