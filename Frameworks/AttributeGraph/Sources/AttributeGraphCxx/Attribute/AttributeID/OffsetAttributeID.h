#pragma once

#include "AttributeGraphCxx/AGBase.h"

#include "AttributeID.h"

AG_ASSUME_NONNULL_BEGIN

namespace IAG {

class OffsetAttributeID {
  private:
    AttributeID _attribute;
    uint32_t _offset;

  public:
    OffsetAttributeID(AttributeID attribute, uint32_t offset = 0) : _attribute(attribute), _offset(offset) {};

    // MARK: Accessing data

    AttributeID attribute() const { return _attribute; };
    uint32_t offset() const { return _offset; };
};

} // namespace IAG

AG_ASSUME_NONNULL_END
