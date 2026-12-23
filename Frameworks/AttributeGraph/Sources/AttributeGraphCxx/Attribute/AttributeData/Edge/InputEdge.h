#pragma once

#include "Attribute/AttributeID/AttributeID.h"
#include "AttributeGraphCxx/AGInputOptions.h"

namespace IAG {

struct InputEdge {
    AttributeID attribute = AttributeID(nullptr);
    AGInputOptions options = AGInputOptions(0);

    struct Comparator {
        AttributeID attribute;
        AGInputOptions options_mask;
        AGInputOptions options;
        bool match(const InputEdge &input_edge) const {
            return input_edge.attribute == attribute && (input_edge.options & options_mask) == options;
        }
    };

    bool operator<(const InputEdge &other) const noexcept {
        return attribute != other.attribute ? attribute < other.attribute : options < other.options;
    }
};

} // namespace IAG
