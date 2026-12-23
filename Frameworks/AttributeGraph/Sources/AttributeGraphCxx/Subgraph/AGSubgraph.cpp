#include "AGSubgraph-Private.h"

#include <platform/once.h>

#include "Graph/Context.h"
#include "Subgraph.h"

namespace {

CFRuntimeClass &subgraph_type_id() {
    static auto finalize = [](CFTypeRef subgraph_ref) {
        AGSubgraphStorage *storage = (AGSubgraphStorage *)subgraph_ref;
        IAG::Subgraph *subgraph = storage->subgraph;
        if (subgraph) {
            subgraph->clear_object();
            subgraph->invalidate_and_delete_(false);
        }
    };
    static CFRuntimeClass klass = {
        0,             // version
        "AGSubgraph", // className
        nullptr,          // init
        nullptr,          // copy,
        finalize,
        nullptr, // equal
        nullptr, // hash
        nullptr, // copyFormattingDesc
        nullptr, // copyDebugDesc,
        nullptr, // reclaim
        nullptr, // refcount
        0     // requiredAlignment
    };
    return klass;
}

} // namespace

CFTypeID AGSubgraphGetTypeID() {
    static CFTypeID type = _CFRuntimeRegisterClass(&subgraph_type_id());
    return type;
}

#pragma mark - Current subgraph

AGSubgraphRef AGSubgraphGetCurrent() {
    auto *current = IAG::Subgraph::current_subgraph();
    if (current == nullptr) {
        return nullptr;
    }
    return current->to_cf();
}

void AGSubgraphSetCurrent(AGSubgraphRef subgraph) {
    IAG::Subgraph *old_subgraph = IAG::Subgraph::current_subgraph();
    if (subgraph != nullptr) {
        IAG::Subgraph::set_current_subgraph(IAG::Subgraph::from_cf(subgraph));
        if (IAG::Subgraph::from_cf(subgraph) != nullptr) {
            CFRetain(subgraph);
        }
    } else {
        IAG::Subgraph::set_current_subgraph(nullptr);
    }
    if (old_subgraph && old_subgraph->to_cf()) {
        CFRelease(old_subgraph->to_cf());
    }
}

#pragma mark - Graph context

AGSubgraphRef AGSubgraphCreate(AGGraphRef graph) { return AGSubgraphCreate2(graph, AGAttributeNil); };

AGSubgraphRef AGSubgraphCreate2(AGGraphRef graph, AGAttribute attribute) {
    CFIndex extra_bytes = sizeof(struct AGSubgraphStorage) - sizeof(CFRuntimeBase);
    AGSubgraphRef instance =
        (AGSubgraphRef)_CFRuntimeCreateInstance(kCFAllocatorDefault, AGSubgraphGetTypeID(), extra_bytes, nullptr);
    if (!instance) {
        IAG::precondition_failure("memory allocation failure.");
    }

    IAG::Graph::Context *context = IAG::Graph::Context::from_cf(graph);

    instance->subgraph = new IAG::Subgraph((IAG::SubgraphObject *)instance, *context, IAG::AttributeID(attribute));
    return instance;
};

AGUnownedGraphContextRef AGSubgraphGetCurrentGraphContext() {
    IAG::Subgraph *current_subgraph = IAG::Subgraph::current_subgraph();
    if (current_subgraph == nullptr) {
        return nullptr;
    }

    IAG::Graph *graph = current_subgraph->graph();
    return reinterpret_cast<AGUnownedGraphContextRef>(graph);
}

AGGraphRef AGSubgraphGetGraph(AGSubgraphRef subgraph) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        IAG::precondition_failure("accessing invalidated subgraph");
    }

    auto context_id = IAG::Subgraph::from_cf(subgraph)->context_id();
    if (context_id != 0) {
        if (IAG::Graph::Context *context = IAG::Subgraph::from_cf(subgraph)->graph()->context_with_id(context_id)) {
            return AGGraphContextGetGraph(context);
        }
    }

    IAG::precondition_failure("accessing invalidated context");
}

bool AGSubgraphIsValid(AGSubgraphRef subgraph) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        return false;
    }

    return IAG::Subgraph::from_cf(subgraph)->is_valid();
}

void AGSubgraphInvalidate(AGSubgraphRef subgraph) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        return;
    }

    IAG::Subgraph::from_cf(subgraph)->invalidate_and_delete_(false);
}

#pragma mark - Index

uint32_t AGSubgraphGetIndex(AGSubgraphRef subgraph) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        IAG::precondition_failure("accessing invalidated subgraph");
    }

    return IAG::Subgraph::from_cf(subgraph)->index();
}

void AGSubgraphSetIndex(AGSubgraphRef subgraph, uint32_t index) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        IAG::precondition_failure("accessing invalidated subgraph");
    }

    IAG::Subgraph::from_cf(subgraph)->set_index(index);
}

#pragma mark - Observers

AGUniqueID AGSubgraphAddObserver(AGSubgraphRef subgraph,
                                   void (*observer)(const void *context AG_SWIFT_CONTEXT) AG_SWIFT_CC(swift),
                                   const void *observer_context) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        IAG::precondition_failure("accessing invalidated subgraph");
    }

    auto callback = IAG::ClosureFunctionVV<void>(observer, observer_context);
    return IAG::Subgraph::from_cf(subgraph)->add_observer(callback);
}

void AGSubgraphRemoveObserver(AGSubgraphRef subgraph, AGUniqueID observer_id) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        return;
    }

    IAG::Subgraph::from_cf(subgraph)->remove_observer(observer_id);
}

#pragma mark - Children

void AGSubgraphAddChild(AGSubgraphRef subgraph, AGSubgraphRef child) { AGSubgraphAddChild2(subgraph, child, 0); }

void AGSubgraphAddChild2(AGSubgraphRef subgraph, AGSubgraphRef child, uint8_t tag) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        IAG::precondition_failure("accessing invalidated subgraph");
    }
    if (IAG::Subgraph::from_cf(child) == nullptr) {
        return;
    }

    IAG::Subgraph::from_cf(subgraph)->add_child(*IAG::Subgraph::from_cf(child), tag);
}

void AGSubgraphRemoveChild(AGSubgraphRef subgraph, AGSubgraphRef child) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        IAG::precondition_failure("accessing invalidated subgraph");
    }

    if (child->subgraph) {
        IAG::Subgraph::from_cf(subgraph)->remove_child(*IAG::Subgraph::from_cf(child), false);
    }
}

AGSubgraphRef AGSubgraphGetChild(AGSubgraphRef subgraph, uint32_t index, uint8_t *tag_out) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        IAG::precondition_failure("accessing invalidated subgraph");
    }
    if (index >= IAG::Subgraph::from_cf(subgraph)->children().size()) {
        IAG::precondition_failure("invalid child index: %u", index);
    }

    IAG::Subgraph::SubgraphChild &child = IAG::Subgraph::from_cf(subgraph)->children()[index];
    if (tag_out) {
        *tag_out = child.tag();
    }
    return child.subgraph()->to_cf();
}

uint32_t AGSubgraphGetChildCount(AGSubgraphRef subgraph) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        IAG::precondition_failure("accessing invalidated subgraph");
    }

    return IAG::Subgraph::from_cf(subgraph)->children().size();
}

AGSubgraphRef AGSubgraphGetParent(AGSubgraphRef subgraph, int64_t index) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        IAG::precondition_failure("accessing invalidated subgraph");
    }
    if (index >= IAG::Subgraph::from_cf(subgraph)->parents().size()) {
        IAG::precondition_failure("invalid parent index: %u", index);
    }

    return IAG::Subgraph::from_cf(subgraph)->parents()[index]->to_cf();
}

uint64_t AGSubgraphGetParentCount(AGSubgraphRef subgraph) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        return 0;
    }

    return IAG::Subgraph::from_cf(subgraph)->parents().size();
}

bool AGSubgraphIsAncestor(AGSubgraphRef subgraph, AGSubgraphRef other) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        return false;
    }
    if (IAG::Subgraph::from_cf(other) == nullptr) {
        return false;
    }

    return IAG::Subgraph::from_cf(subgraph)->ancestor_of(*IAG::Subgraph::from_cf(other));
}

#pragma mark - Flags

bool AGSubgraphIntersects(AGSubgraphRef subgraph, AGAttributeFlags flags) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        return false;
    }

    return IAG::Subgraph::from_cf(subgraph)->intersects(flags);
}

bool AGSubgraphIsDirty(AGSubgraphRef subgraph, AGAttributeFlags flags) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        return false;
    }

    return IAG::Subgraph::from_cf(subgraph)->is_dirty(flags);
}

#pragma mark - Graph

AGSubgraphRef AGGraphGetAttributeSubgraph(AGAttribute attribute) {
    auto *subgraph = AGGraphGetAttributeSubgraph2(attribute);
    if (subgraph == nullptr) {
        IAG::precondition_failure("no subgraph");
    }

    return subgraph;
}

AGSubgraphRef AGGraphGetAttributeSubgraph2(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (subgraph == nullptr) {
        IAG::precondition_failure("internal error");
    }

    return subgraph->to_cf();
}

void AGSubgraphApply(AGSubgraphRef subgraph, uint32_t options,
                      void (*body)(AGAttribute, const void *context AG_SWIFT_CONTEXT) AG_SWIFT_CC(swift),
                      const void *body_context) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        return;
    }

    IAG::Subgraph::from_cf(subgraph)->apply(options, IAG::ClosureFunctionAV<void, unsigned int>(body, body_context));
}

void AGSubgraphUpdate(AGSubgraphRef subgraph, AGAttributeFlags flags) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        return;
    }

    IAG::Subgraph::from_cf(subgraph)->update(flags);
}

#pragma mark - Tree

AGTreeElement AGSubgraphGetTreeRoot(AGSubgraphRef subgraph) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        return AGTreeElement();
    }

    auto tree_root = IAG::Subgraph::from_cf(subgraph)->tree_root();
    return AGTreeElement((uintptr_t)tree_root);
}

void AGSubgraphSetTreeOwner(AGSubgraphRef subgraph, AGAttribute owner) {
    if (IAG::Subgraph::from_cf(subgraph) == nullptr) {
        IAG::precondition_failure("accessing invalidated subgraph");
    }
    IAG::Subgraph::from_cf(subgraph)->set_tree_owner(IAG::AttributeID(owner));
}

void AGSubgraphAddTreeValue(AGAttribute value, AGTypeID type, const char *key, uint32_t flags) {
    IAG::Subgraph *current_subgraph = IAG::Subgraph::current_subgraph();
    if (current_subgraph == nullptr) {
        return;
    }

    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
    current_subgraph->add_tree_value(IAG::AttributeID(value), metadata, key, flags);
}

void AGSubgraphBeginTreeElement(AGAttribute value, AGTypeID type, uint32_t flags) {
    IAG::Subgraph *current_subgraph = IAG::Subgraph::current_subgraph();
    if (current_subgraph == nullptr) {
        return;
    }

    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
    current_subgraph->begin_tree(IAG::AttributeID(value), metadata, flags);
}

void AGSubgraphEndTreeElement(AGAttribute value) {
    IAG::Subgraph *current_subgraph = IAG::Subgraph::current_subgraph();
    if (current_subgraph == nullptr) {
        return;
    }

    current_subgraph->end_tree();
}

static platform_once_t should_record_tree_once = 0;
static bool should_record_tree = true;

void init_should_record_tree() {
    char *result = getenv("AG_TREE");
    if (result) {
        should_record_tree = atoi(result) != 0;
    } else {
        should_record_tree = false;
    }
}

bool AGSubgraphShouldRecordTree() {
    platform_once(&should_record_tree_once, init_should_record_tree);
    return should_record_tree;
}

void AGSubgraphSetShouldRecordTree() {
    platform_once(&should_record_tree_once, init_should_record_tree);
    should_record_tree = true;
}
