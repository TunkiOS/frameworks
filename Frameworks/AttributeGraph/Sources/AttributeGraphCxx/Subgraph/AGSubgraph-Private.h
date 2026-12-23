#pragma once

#include "AttributeGraphCxx/AGBase.h"

#if TARGET_OS_MAC
#include "CoreFoundationPrivate/CFRuntime.h"
#else
#include <SwiftCorelibsCoreFoundation/CFRuntime.h>
#endif

#include "AttributeGraphCxx/AGSubgraph.h"

AG_ASSUME_NONNULL_BEGIN

namespace IAG {
class Subgraph;
}

struct AGSubgraphStorage {
    CFRuntimeBase base;
    IAG::Subgraph *_Nullable subgraph;
};

AG_ASSUME_NONNULL_END
