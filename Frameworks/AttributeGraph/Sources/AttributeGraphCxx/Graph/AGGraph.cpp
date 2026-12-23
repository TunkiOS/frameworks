#include "AGGraph-Private.h"

#if TARGET_OS_MAC
#include "CoreFoundationPrivate/CFRuntime.h"
#include <CoreFoundation/CFString.h>
#else
#include <SwiftCorelibsCoreFoundation/CFRuntime.h>
#include <SwiftCorelibsCoreFoundation/CFString.h>
#endif

#include <Utilities/FreeDeleter.h>
#include <platform/lock.h>

#include "Attribute/AttributeData/Node/IndirectNode.h"
#include "Attribute/AttributeID/OffsetAttributeID.h"
#include "Context.h"
#include "Graph.h"
#include "Trace/ExternalTrace.h"
#include "UpdateStack.h"

namespace {

CFRuntimeClass &graph_type_id() {
    static auto finalize = [](CFTypeRef graph_ref) {
        AGGraphStorage *storage = (AGGraphRef)graph_ref;
        if (!storage->context.invalidated()) {
            storage->context.IAG::Graph::Context::~Context();
        }
    };
    static CFRuntimeClass klass = {
        0,                 // version
        "AGGraphStorage", // className
        nullptr,              // init
        nullptr,              // copy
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

CFTypeID AGGraphGetTypeID() {
    static CFTypeID type = _CFRuntimeRegisterClass(&graph_type_id());
    return type;
}

AGGraphRef AGGraphCreate() { return AGGraphCreateShared(nullptr); };

AGGraphRef AGGraphCreateShared(AGGraphRef original) {
    CFIndex extra_bytes = sizeof(struct AGGraphStorage) - sizeof(CFRuntimeBase);
    AGGraphRef instance =
        (AGGraphRef)_CFRuntimeCreateInstance(kCFAllocatorDefault, AGGraphGetTypeID(), extra_bytes, nullptr);
    if (!instance) {
        IAG::precondition_failure("memory allocation failure.");
    }

    IAG::Graph *graph;
    if (original) {
        if (original->context.invalidated()) {
            IAG::precondition_failure("invalidated graph");
        }
        graph = &original->context.graph();
        IAG::Graph::retain(graph);
    } else {
        graph = new IAG::Graph();
    }

    new (&instance->context) IAG::Graph::Context(graph); // performs a retain
    IAG::Graph::release(graph);

    instance->context.set_invalidated(false);

    return instance;
};

AGUnownedGraphContextRef AGGraphGetGraphContext(AGGraphRef graph) {
    IAG::Graph::Context *graph_context = IAG::Graph::Context::from_cf(graph);
    IAG::Graph *unowned_graph = &graph_context->graph();
    return reinterpret_cast<AGUnownedGraphContextRef>(unowned_graph);
}

AGGraphRef AGGraphContextGetGraph(void *storage) {
    auto *graph_context = reinterpret_cast<IAG::Graph::Context *>(storage);
    return graph_context->to_cf();
}

void AGGraphInvalidate(AGGraphRef graph) {
    if (graph->context.invalidated()) {
        return;
    }
    graph->context.~Context();
    graph->context.set_invalidated(true);
}

#pragma mark - User context

const void *AGGraphGetContext(AGGraphRef graph) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    return graph_context->context();
}

void AGGraphSetContext(AGGraphRef graph, const void *context) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->set_context(context);
}

#pragma mark - Counter

uint64_t AGGraphGetCounter(AGGraphRef graph, AGGraphCounterQueryType query) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    switch (query) {
    case AGGraphCounterQueryTypeNodes:
        return graph_context->graph().num_nodes();
    case AGGraphCounterQueryTypeTransactions:
        return graph_context->graph().transaction_count();
    case AGGraphCounterQueryTypeUpdates:
        return graph_context->graph().update_count();
    case AGGraphCounterQueryTypeChanges:
        return graph_context->graph().change_count();
    case AGGraphCounterQueryTypeContextID:
        return graph_context->id();
    case AGGraphCounterQueryTypeGraphID:
        return graph_context->graph().id();
    case AGGraphCounterQueryTypeContextThreadUpdating:
        return graph_context->thread_is_updating();
    case AGGraphCounterQueryTypeThreadUpdating:
        return graph_context->graph().thread_is_updating();
    case AGGraphCounterQueryTypeContextNeedsUpdate:
        return graph_context->needs_update();
    case AGGraphCounterQueryTypeNeedsUpdate:
        return graph_context->graph().needs_update();
    case AGGraphCounterQueryTypeMainThreadUpdates:
        return graph_context->graph().main_thread_update_count();
    case AGGraphCounterQueryTypeCreatedNodes:
        return graph_context->graph().num_nodes_total();
    case AGGraphCounterQueryTypeSubgraphs:
        return graph_context->graph().num_subgraphs();
    case AGGraphCounterQueryTypeCreatedSubgraphs:
        return graph_context->graph().num_subgraphs_total();
    default:
        return 0;
    }
}

#pragma mark - Main handler

void AGGraphWithMainThreadHandler(AGGraphRef graph,
                                   void (*body)(const void *context AG_SWIFT_CONTEXT) AG_SWIFT_CC(swift),
                                   const void *body_context, AGGraphMainThreadHandler main_thread_handler,
                                   const void *main_thread_handler_context) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().with_main_handler(IAG::ClosureFunctionVV<void>(body, body_context), main_thread_handler,
                                             main_thread_handler_context);
}

#pragma mark - Subgraph

bool AGGraphBeginDeferringSubgraphInvalidation(AGGraphRef graph) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    return graph_context->graph().begin_deferring_subgraph_invalidation();
}

void AGGraphEndDeferringSubgraphInvalidation(AGGraphRef graph, bool was_deferring) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().end_deferring_subgraph_invalidation(was_deferring);
}

#pragma mark - Attribute types

AGAttributeTypeIndex AGGraphInternAttributeType(
    AGUnownedGraphContextRef unowned_graph, AGTypeID type,
    const AGAttributeType *(*make_attribute_type)(const void *context AG_SWIFT_CONTEXT)AG_SWIFT_CC(swift),
    const void *make_attribute_type_context) {
    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
    IAG::Graph *graph = reinterpret_cast<IAG::Graph *>(unowned_graph);
    return graph->intern_type(
        metadata, IAG::ClosureFunctionVP<const AGAttributeType *>(make_attribute_type, make_attribute_type_context));
}

void AGGraphVerifyType(AGAttribute attribute, AGTypeID type) {
    auto attribute_id = IAG::AttributeID(attribute);
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    if (auto node = attribute_id.get_node()) {
        const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
        auto attribute_type = subgraph->graph()->attribute_type(node->type_id());
        if (&attribute_type.value_metadata() != metadata) {
            IAG::precondition_failure("type check failed: %u, expected %s, got %s", attribute, metadata->name(false),
                                      attribute_type.value_metadata().name(false));
        }
    }
}

#pragma mark - Attributes

AGAttribute AGGraphCreateAttribute(AGAttributeTypeIndex type_index, const void *body, const void *_Nullable value) {
    auto *subgraph = IAG::Subgraph::current_subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no subgraph active while adding attribute");
    }
    auto node = subgraph->graph()->add_attribute(*subgraph, type_index, body, value);
    return AGAttribute(IAG::AttributeID(node));
}

AGGraphRef AGGraphGetAttributeGraph(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    attribute_id.validate_data_offset();

    if (auto *subgraph = attribute_id.subgraph()) {
        if (auto context_id = subgraph->context_id()) {
            if (auto *context = subgraph->graph()->context_with_id(context_id)) {
                return context->to_cf();
            }
        }
    }
    IAG::precondition_failure("no graph: %u", attribute);
}

AGAttributeInfo AGGraphGetAttributeInfo(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }

    node.assert_valid();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    const void *body = nullptr;
    const IAG::AttributeType &type = subgraph->graph()->attribute_ref(node, &body);
    return AGAttributeInfo(reinterpret_cast<const AGAttributeType *>(&type), body);
}

AGAttributeFlags AGGraphGetFlags(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }

    return node->subgraph_flags();
}

void AGGraphSetFlags(AGAttribute attribute, AGAttributeFlags flags) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }

    attribute_id.subgraph()->set_flags(node, flags);
}

uint32_t AGGraphAddInput(AGAttribute attribute, AGAttribute input, AGInputOptions options) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }
    node.assert_valid();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    auto input_attribute_id = IAG::AttributeID(input);
    input_attribute_id.validate_data_offset();

    if (input_attribute_id.subgraph() != nullptr && input_attribute_id.subgraph()->graph() != subgraph->graph()) {
        IAG::precondition_failure("accessing attribute in a different namespace: %u", input);
    }

    return subgraph->graph()->add_input(node, input_attribute_id, false, options);
}

#pragma mark - Offset attributes

namespace {

IAG::AttributeID create_offset_attribute(IAG::AttributeID attribute_id, uint32_t offset, std::optional<uint32_t> size) {
    if (offset == 0) {
        if (size.has_value() && attribute_id.is_indirect_node()) {
            auto calculated_size = attribute_id.size();
            if (calculated_size.has_value() && calculated_size.value() == size.value()) {
                return attribute_id;
            }
        }
    } else if (offset > IAG::IndirectNode::MaximumOffset) {
        IAG::precondition_failure("invalid offset: %u, %lu", offset, size.value());
    }

    auto *current_subgraph = IAG::Subgraph::current_subgraph();
    if (!current_subgraph) {
        IAG::precondition_failure("no subgraph active while adding attribute");
    }

    IAG::data::ptr<IAG::IndirectNode> indirect_node =
        current_subgraph->graph()->add_indirect_attribute(*current_subgraph, attribute_id, offset, size, false);
    return IAG::AttributeID(indirect_node);
}

} // namespace

AGAttribute AGGraphCreateOffsetAttribute(AGAttribute attribute, uint32_t offset) {
    auto attribute_id = IAG::AttributeID(attribute);
    return create_offset_attribute(attribute_id, offset, std::optional<size_t>());
}

AGAttribute AGGraphCreateOffsetAttribute2(AGAttribute attribute, uint32_t offset, size_t size) {
    auto attribute_id = IAG::AttributeID(attribute);
    return create_offset_attribute(attribute_id, offset, std::optional<size_t>(size));
}

#pragma mark - Indirect attributes

namespace {

IAG::AttributeID create_indirect_attribute(IAG::AttributeID attribute_id, std::optional<uint32_t> size) {
    auto *current_subgraph = IAG::Subgraph::current_subgraph();
    if (!current_subgraph) {
        IAG::precondition_failure("no subgraph active while making indirection");
    }

    IAG::data::ptr<IAG::IndirectNode> indirect_node =
        current_subgraph->graph()->add_indirect_attribute(*current_subgraph, attribute_id, 0, size, true);
    return IAG::AttributeID(indirect_node);
}

} // namespace

AGAttribute AGGraphCreateIndirectAttribute(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    return create_indirect_attribute(attribute_id, std::optional<size_t>());
}

AGAttribute AGGraphCreateIndirectAttribute2(AGAttribute attribute, size_t size) {
    auto attribute_id = IAG::AttributeID(attribute);
    return create_indirect_attribute(attribute_id, std::optional<size_t>(size));
}

AGAttribute AGGraphGetIndirectAttribute(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    if (auto indirect_node = attribute_id.get_indirect_node()) {
        return indirect_node->source().identifier();
    }
    return attribute_id;
}

void AGGraphSetIndirectAttribute(AGAttribute attribute, AGAttribute source) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto indirect_node = attribute_id.get_indirect_node();
    if (!indirect_node || !attribute_id.subgraph()) {
        IAG::precondition_failure("invalid indirect attribute: %u", attribute);
    }

    auto source_id = IAG::AttributeID(source);
    if (source_id.is_nil()) {
        attribute_id.subgraph()->graph()->indirect_attribute_reset(indirect_node, false);
    } else {
        attribute_id.subgraph()->graph()->indirect_attribute_set(indirect_node, source_id);
    }
}

void AGGraphResetIndirectAttribute(AGAttribute attribute, bool non_nil) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto indirect_node = attribute_id.get_indirect_node();
    if (!indirect_node || !attribute_id.subgraph()) {
        IAG::precondition_failure("invalid indirect attribute: %u", attribute);
    }

    attribute_id.subgraph()->graph()->indirect_attribute_reset(indirect_node, non_nil);
}

AGAttribute AGGraphGetIndirectDependency(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto indirect_node = attribute_id.get_indirect_node();
    if (!indirect_node || !attribute_id.subgraph()) {
        IAG::precondition_failure("invalid indirect attribute: %u", attribute);
    }

    return attribute_id.subgraph()->graph()->indirect_attribute_dependency(indirect_node);
}

void AGGraphSetIndirectDependency(AGAttribute attribute, AGAttribute dependency) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto indirect_node = attribute_id.get_indirect_node();
    if (!indirect_node || !attribute_id.subgraph()) {
        IAG::precondition_failure("invalid indirect attribute: %u", attribute);
    }

    attribute_id.subgraph()->graph()->indirect_attribute_set_dependency(indirect_node,
                                                                        IAG::AttributeID(dependency));
}

#pragma mark - Search

bool AGGraphSearch(AGAttribute attribute, AGSearchOptions options,
                    bool (*predicate)(AGAttribute attribute, const void *context AG_SWIFT_CONTEXT)
                        AG_SWIFT_CC(swift),
                    const void *predicate_context) {
    auto attribute_id = IAG::AttributeID(attribute);
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    return subgraph->graph()->breadth_first_search(
        attribute_id, options, IAG::ClosureFunctionAB<bool, AGAttribute>(predicate, predicate_context));
}

#pragma mark - Body

void AGGraphMutateAttribute(AGAttribute attribute, AGTypeID type, bool invalidating,
                             void (*modify)(void *body, const void *context AG_SWIFT_CONTEXT) AG_SWIFT_CC(swift),
                             const void *modify_context) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    subgraph->graph()->attribute_modify(node, *reinterpret_cast<const IAG::swift::metadata *>(type),
                                        IAG::ClosureFunctionPV<void, void *>(modify, modify_context), invalidating);
}

#pragma mark - Value

namespace {

inline AGChangedValue get_value(IAG::AttributeID attribute_id, uint32_t seed, AGValueOptions options,
                                 const IAG::swift::metadata &metadata) {
    if (!(options & AGValueOptionsIncrementGraphVersion)) {
        auto update_ptr = IAG::Graph::current_update();
        if (update_ptr.tag() == 0 && update_ptr.get() != nullptr) {
            auto &update = *update_ptr.get();

            auto *graph = update.graph();
            auto &frame = update.frames().back();

            AGChangedValueFlags flags = 0;
            void *value = graph->input_value_ref(frame.attribute, attribute_id, seed,
                                                 options & AGValueOptionsInputOptionsMask, metadata, &flags);
            return {value, flags};
        }
    }

    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute_id);
    }

    AGChangedValueFlags flags = 0;
    void *value = subgraph->graph()->value_ref(attribute_id, seed, metadata, &flags);
    return {value, flags};
}

} // namespace

AGChangedValue AGGraphGetValue(AGAttribute attribute, AGValueOptions options, AGTypeID type) {
    auto attribute_id = IAG::AttributeID(attribute);
    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
    return get_value(attribute_id, 0, options, *metadata);
}

AGWeakChangedValue AGGraphGetWeakValue(AGWeakAttribute attribute, AGValueOptions options, AGTypeID type) {
    auto weak_attribute_id = IAG::WeakAttributeID(attribute);
    auto attribute_id = weak_attribute_id.evaluate();
    if (attribute_id.is_nil()) {
        return {nullptr, false};
    }

    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
    auto value = get_value(attribute_id, weak_attribute_id.seed(), options, *metadata);
    return *reinterpret_cast<AGWeakChangedValue *>(&value);
}

AGChangedValue AGGraphGetInputValue(AGAttribute attribute, AGAttribute input, AGValueOptions options,
                                      AGTypeID type) {
    auto attribute_id = IAG::AttributeID(attribute);
    if (options & AGValueOptionsIncrementGraphVersion || attribute_id.is_nil()) {
        return AGGraphGetValue(input, options, type);
    }

    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    auto input_id = IAG::AttributeID(input);
    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);

    AGChangedValueFlags flags = 0;
    void *value = subgraph->graph()->input_value_ref(attribute, input_id, 0, options & AGValueOptionsInputOptionsMask,
                                                     *metadata, &flags);
    return {value, flags};
}

bool AGGraphSetValue(AGAttribute attribute, const void *value, AGTypeID type) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
    return subgraph->graph()->value_set(attribute_id.get_node(), *metadata, value);
}

bool AGGraphHasValue(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    return subgraph->graph()->value_exists(attribute_id.get_node());
}

AGValueState AGGraphGetValueState(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    return subgraph->graph()->value_state(attribute_id);
}

void AGGraphUpdateValue(AGAttribute attribute, AGGraphUpdateOptions options) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }

    node.assert_valid();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    subgraph->graph()->update_attribute(node, options);
}

uint32_t AGGraphPrefetchValue(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    if (subgraph->graph()->passed_deadline()) {
        return AGGraphUpdateStatusChanged;
    }

    auto resolved = attribute_id.resolve(IAG::TraversalOptions::AssertNotNil);
    return (uint32_t)subgraph->graph()->update_attribute(
        resolved.attribute().get_node(),
        AGGraphUpdateOptions(AGGraphUpdateOptionsAbortIfCancelled | AGGraphUpdateOptionsCancelIfPassedDeadline));
}

void AGGraphInvalidateValue(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    subgraph->graph()->value_mark(node);
}

void AGGraphInvalidateAllValues(AGGraphRef graph) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().value_mark_all();
}

void AGGraphSetInvalidationCallback(AGGraphRef graph,
                                     void (*callback)(AGAttribute, const void *context AG_SWIFT_CONTEXT)
                                         AG_SWIFT_CC(swift),
                                     const void *callback_context) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->set_invalidation_callback(IAG::ClosureFunctionAV<void, AGAttribute>(callback, callback_context));
}

#pragma mark - Cached value

namespace {

void *read_cached_attribute(size_t hash, const IAG::swift::metadata &metadata, const void *body,
                            const IAG::swift::metadata &value_metadata, AGCachedValueOptions options,
                            IAG::AttributeID owner_id, AGChangedValueFlags *flags_out,
                            IAG::ClosureFunctionCI<uint32_t, AGUnownedGraphContextRef> get_attribute_type_id) {
    auto update = IAG::Graph::current_update();
    auto *update_stack = update.tag() == 0 ? update.get() : nullptr;

    IAG::Subgraph *subgraph = nullptr;
    if (owner_id && !owner_id.is_nil()) {
        owner_id.validate_data_offset();
        subgraph = owner_id.subgraph();
    } else {
        if (update_stack != nullptr) {
            subgraph = IAG::AttributeID(update_stack->frames().back().attribute).subgraph();
        } else {
            subgraph = IAG::Subgraph::current_subgraph();
        }
    }
    if (subgraph == nullptr) {
        IAG::precondition_failure("no subgraph");
    }

    IAG::data::ptr<IAG::Node> cached_node = subgraph->cache_fetch(hash, metadata, body, get_attribute_type_id);
    if (cached_node == nullptr) {
        return nullptr;
    }

    if (update_stack == nullptr) {
        void *value = subgraph->graph()->value_ref(IAG::AttributeID(cached_node), 0, value_metadata, flags_out);
        subgraph->cache_insert(cached_node); // TODO: when this becomes an
                                             // input, is it removed from cache?
        return value;
    }

    AGInputOptions input_options =
        options & AGCachedValueOptionsUnprefetched ? AGInputOptionsUnprefetched : AGInputOptionsNone;
    return subgraph->graph()->input_value_ref(update_stack->frames().back().attribute, IAG::AttributeID(cached_node), 0,
                                              input_options, value_metadata, flags_out);
}

} // namespace

void *AGGraphReadCachedAttribute(size_t hash, AGTypeID type, const void *body, AGTypeID value_type,
                                  AGCachedValueOptions options, AGAttribute owner, bool *_Nullable changed_out,
                                  uint32_t (*closure)(AGUnownedGraphContextRef graph_context,
                                                      const void *context AG_SWIFT_CONTEXT) AG_SWIFT_CC(swift),
                                  const void *closure_context) {
    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
    const auto *value_metadata = reinterpret_cast<const IAG::swift::metadata *>(value_type);
    auto owner_id = IAG::AttributeID(owner);

    AGChangedValueFlags flags = 0;
    void *value =
        read_cached_attribute(hash, *metadata, body, *value_metadata, options, owner_id, &flags,
                              IAG::ClosureFunctionCI<uint32_t, AGUnownedGraphContextRef>(closure, closure_context));
    if (changed_out) {
        *changed_out = (flags & AGChangedValueFlagsChanged) != 0;
    }
    return value;
}

void *AGGraphReadCachedAttributeIfExists(size_t hash, AGTypeID type, const void *body, AGTypeID value_type,
                                          AGCachedValueOptions options, AGAttribute owner,
                                          bool *_Nullable changed_out) {

    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
    const auto *value_metadata = reinterpret_cast<const IAG::swift::metadata *>(value_type);
    auto owner_id = IAG::AttributeID(owner);

    AGChangedValueFlags flags = 0;
    void *value = read_cached_attribute(hash, *metadata, body, *value_metadata, options, owner_id, &flags, nullptr);
    if (changed_out) {
        *changed_out = (flags & AGChangedValueFlagsChanged) != 0;
    }
    return value;
}

#pragma mark - Update

void AGGraphSetUpdate(const void *update) {
    IAG::Graph::set_current_update(util::tagged_ptr<IAG::Graph::UpdateStack>((IAG::Graph::UpdateStack *)update));
}

const void *AGGraphClearUpdate() {
    auto update = IAG::Graph::current_update();
    if (update != nullptr && update.tag() == 0) {
        IAG::Graph::set_current_update(update.with_tag(true));
    }
    return (const void *)update.value();
}

void AGGraphCancelUpdate() {
    auto *update = IAG::Graph::current_update().get();
    if (update == nullptr) {
        IAG::precondition_failure("no attribute updating");
    }

    IAG::Graph::UpdateStack::cancel();
}

bool AGGraphCancelUpdateIfNeeded() {
    auto *update = IAG::Graph::current_update().get();
    if (update == nullptr) {
        IAG::precondition_failure("no attribute updating");
    }

    if (update->cancelled()) {
        return true;
    }

    if (update->graph()->passed_deadline()) {
        update->cancel();
        return true;
    }

    return false;
}

bool AGGraphUpdateWasCancelled() {
    auto update = IAG::Graph::current_update();
    if (update.tag() != 0 || update.get() == nullptr) {
        IAG::precondition_failure("no attribute updating");
    }

    return update.get()->cancelled();
}

uint64_t AGGraphGetDeadline(AGGraphRef graph) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    return graph_context->deadline();
}

void AGGraphSetDeadline(AGGraphRef graph, uint64_t deadline) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->set_deadline(deadline);
}

bool AGGraphHasDeadlinePassed() {
    auto *update = IAG::Graph::current_update().get();
    if (update != nullptr) {
        return update->graph()->passed_deadline();
    }
    return false;
}

void AGGraphSetNeedsUpdate(AGGraphRef graph) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->set_needs_update();
}

void AGGraphWithUpdate(AGAttribute attribute, void (*body)(const void *context AG_SWIFT_CONTEXT) AG_SWIFT_CC(swift),
                        const void *body_context) {
    auto attribute_id = IAG::AttributeID(attribute);
    if (!attribute_id || attribute_id.is_nil()) {
        // TODO: check
        AGGraphWithoutUpdate(body, body_context);
        return;
    }

    auto node = attribute_id.get_node();
    if (!node) {
        IAG::precondition_failure("non-direct attribute id: %u", attribute);
    }
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    subgraph->graph()->with_update(node, IAG::ClosureFunctionVV<void>(body, body_context));
}

void AGGraphWithoutUpdate(void (*body)(const void *context AG_SWIFT_CONTEXT) AG_SWIFT_CC(swift),
                           const void *body_context) {
    IAG::Graph::without_update(IAG::ClosureFunctionVV<void>(body, body_context));
}

void AGGraphSetUpdateCallback(AGGraphRef graph,
                               void (*callback)(const void *context AG_SWIFT_CONTEXT) AG_SWIFT_CC(swift),
                               const void *callback_context) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->set_update_callback(IAG::ClosureFunctionVV<void>(callback, callback_context));
}

AGAttribute AGGraphGetCurrentAttribute() {
    auto update_ptr = IAG::Graph::current_update();
    if (update_ptr.tag() != 0 || update_ptr.get() == nullptr) {
        return AGAttributeNil;
    }

    auto &update = *update_ptr.get();
    if (update.frames().empty()) {
        return AGAttributeNil;
    }
    auto &frame = update.frames().back();
    if (!frame.attribute) {
        return AGAttributeNil;
    }

    return AGAttribute(IAG::AttributeID(frame.attribute));
}

bool AGGraphCurrentAttributeWasModified() {
    auto update_ptr = IAG::Graph::current_update();
    if (update_ptr.tag() != 0 || update_ptr.get() == nullptr) {
        return false;
    }

    auto &update = *update_ptr.get();
    auto &frame = update.frames().back();
    if (!frame.attribute) {
        return false;
    }

    return frame.attribute->is_self_modified();
}

bool AGGraphAnyInputsChanged(const AGAttribute *exclude_attributes, size_t exclude_attributes_count) {
    auto update = IAG::Graph::current_update();
    if (update.tag() != 0 || update.get() == nullptr) {
        IAG::precondition_failure("no attribute updating");
    }

    auto &frame = update.get()->frames().back();
    return update.get()->graph()->any_inputs_changed(
        frame.attribute, reinterpret_cast<const IAG::AttributeID *>(exclude_attributes), exclude_attributes_count);
}

void *AGGraphGetOutputValue(AGTypeID type) {
    auto update_ptr = IAG::Graph::current_update();
    if (update_ptr.tag() != 0 || update_ptr.get() == nullptr) {
        IAG::precondition_failure("no attribute updating");
    }

    auto &update = *update_ptr.get();
    auto &frame = update.frames().back();
    auto *graph = update.graph();
    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
    return graph->output_value_ref(frame.attribute, *metadata);
}

void AGGraphSetOutputValue(const void *value, AGTypeID type) {
    auto update_ptr = IAG::Graph::current_update();
    if (update_ptr.tag() != 0 || update_ptr.get() == nullptr) {
        IAG::precondition_failure("no attribute updating");
    }

    auto &update = *update_ptr.get();
    auto &frame = update.frames().back();
    if (!frame.attribute->is_updating()) {
        IAG::precondition_failure("writing attribute that is not evaluating: %", frame.attribute);
    }

    auto *graph = update.graph();
    const auto *metadata = reinterpret_cast<const IAG::swift::metadata *>(type);
    graph->value_set_internal(frame.attribute, *frame.attribute.get(), value, *metadata);
}

#pragma mark - Profiler

void AGGraphStartProfiling(AGGraphRef graph) {
    if (graph == nullptr) {
        IAG::Graph::all_start_profiling(1);
        return;
    }

    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().start_profiling(1);
}

void AGGraphStopProfiling(AGGraphRef graph) {
    if (graph == nullptr) {
        IAG::Graph::all_stop_profiling();
        return;
    }

    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().stop_profiling();
}

void AGGraphResetProfile(AGGraphRef graph) {
    if (graph == nullptr) {
        IAG::Graph::all_reset_profile();
        return;
    }

    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().reset_profile();
}

bool AGGraphIsProfilingEnabled(AGAttribute attribute) {
    auto attribute_id = IAG::AttributeID(attribute);
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    return subgraph->graph()->is_profiling_enabled();
}

void AGGraphMarkProfile(AGGraphRef graph, const char *name) {
    if (graph == nullptr) {
        IAG::Graph::all_mark_profile(name);
        return;
    }

    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    uint32_t event_id = graph_context->graph().intern_key(name);
    graph_context->graph().mark_profile(event_id, 0);
}

uint64_t AGGraphBeginProfileEvent(AGAttribute attribute, const char *event_name) {
    auto attribute_id = IAG::AttributeID(attribute);
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    auto resolved = attribute_id.resolve(IAG::TraversalOptions::AssertNotNil);
    return subgraph->graph()->begin_profile_event(resolved.attribute().get_node(), event_name);
}

void AGGraphEndProfileEvent(AGAttribute attribute, const char *event_name, uint64_t start_timestamp, bool changed) {
    auto attribute_id = IAG::AttributeID(attribute);
    attribute_id.validate_data_offset();

    auto *subgraph = attribute_id.subgraph();
    if (!subgraph) {
        IAG::precondition_failure("no graph: %u", attribute);
    }

    auto resolved = attribute_id.resolve(IAG::TraversalOptions::AssertNotNil);
    subgraph->graph()->end_profile_event(resolved.attribute().get_node(), event_name, start_timestamp, changed);
}

#pragma mark - Trace

void AGGraphStartTracing(AGGraphRef graph, AGGraphTraceFlags trace_flags) {
    AGGraphStartTracing2(graph, trace_flags, nullptr);
}

void AGGraphStartTracing2(AGGraphRef graph, AGGraphTraceFlags trace_flags, CFArrayRef subsystems) {
    auto subsystems_vector = IAG::vector<std::unique_ptr<const char, util::free_deleter>, 0, uint64_t>();
    if (subsystems) {
        auto subsystems_count = CFArrayGetCount(subsystems);
        for (CFIndex index = 0; index < subsystems_count; ++index) {
            CFTypeRef value = CFArrayGetValueAtIndex(subsystems, index);
            if (CFGetTypeID(value) != CFStringGetTypeID()) {
                continue;
            }

            CFIndex length = CFStringGetLength((CFStringRef)value);
            CFIndex bufferSize = CFStringGetMaximumSizeForEncoding(length, kCFStringEncodingUTF8) + 1;
            char *subsystem = (char *)malloc(bufferSize);
            if (CFStringGetCString((CFStringRef)value, subsystem, bufferSize, kCFStringEncodingUTF8)) {
                subsystems_vector.push_back(std::unique_ptr<const char, util::free_deleter>(subsystem));
            } else {
                free(subsystem);
            }
        }
    }

    std::span<const char *> subsystems_span =
        std::span<const char *>((const char **)subsystems_vector.data(), subsystems_vector.size());

    if (graph == nullptr) {
        IAG::Graph::all_start_tracing(trace_flags, subsystems_span);
        return;
    }

    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().start_tracing(trace_flags, subsystems_span);
}

void AGGraphStopTracing(AGGraphRef graph) {
    if (graph == nullptr) {
        IAG::Graph::all_stop_tracing();
        return;
    }

    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().stop_tracing();
}

void AGGraphSyncTracing(AGGraphRef graph) {
    if (graph == nullptr) {
        IAG::Graph::all_sync_tracing();
        return;
    }

    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().sync_tracing();
}

CFStringRef AGGraphCopyTracePath(AGGraphRef graph) {
    if (graph == nullptr) {
        return IAG::Graph::all_copy_trace_path();
    }

    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    return graph_context->graph().copy_trace_path();
}

void AGGraphSetTrace(AGGraphRef graph, const AGTraceTypeRef trace, void *context) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().remove_trace(0);

    auto *external_trace = new ExternalTrace(0, trace, context);
    graph_context->graph().add_trace(external_trace);
}

void AGGraphResetTrace(AGGraphRef graph) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().remove_trace(0);
}

AGUniqueID AGGraphAddTrace(AGGraphRef graph, const AGTraceTypeRef trace, void *context) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    auto *external_trace = new ExternalTrace(trace, context);
    graph_context->graph().add_trace(external_trace);
    return external_trace->id();
}

void AGGraphRemoveTrace(AGGraphRef graph, AGUniqueID trace_id) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().remove_trace(trace_id);
}

bool AGGraphIsTracingActive(AGGraphRef graph) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    return graph_context->graph().traces().size() > 0;
}

void AGGraphPrepareTrace(AGGraphRef graph, const AGTraceTypeRef trace, void *context) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    auto *external_trace = new ExternalTrace(trace, context);
    graph_context->graph().prepare_trace(*external_trace);
}

void AGGraphAddTraceEvent(AGGraphRef graph, const char *event_name, const void *value, AGTypeID type) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().foreach_trace([&graph_context, &event_name, &value, &type](IAG::Trace &trace) {
        trace.custom_event(*graph_context, event_name, value, *reinterpret_cast<const IAG::swift::metadata *>(type));
    });
}

bool AGGraphTraceEventEnabled(AGGraphRef graph, uint32_t event_id) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    for (auto *trace : graph_context->graph().traces()) {
        if (trace->named_event_enabled(event_id)) {
            return true;
        }
    }
    return false;
}

namespace NamedEvents {

static platform_lock lock = PLATFORM_LOCK_INIT;
static IAG::vector<std::pair<const char *, const char *>, 0, uint32_t> *names;

} // namespace NamedEvents

AGNamedTraceEventID AGGraphRegisterNamedTraceEvent(const char *event_name, const char *event_subsystem) {
    platform_lock_lock(&NamedEvents::lock);

    if (!NamedEvents::names) {
        NamedEvents::names = new IAG::vector<std::pair<const char *, const char *>, 0, uint32_t>();
        NamedEvents::names->push_back({0, 0}); // Disallow 0 as event ID
    }

    uint32_t event_id = NamedEvents::names->size();
    if (event_subsystem != nullptr) {
        event_subsystem = strdup(event_subsystem);
    }
    event_name = strdup(event_name);
    NamedEvents::names->push_back({event_subsystem, event_name});

    platform_lock_unlock(&NamedEvents::lock);

    return event_id;
}

const char *AGGraphGetTraceEventName(AGNamedTraceEventID event_id) {
    const char *event_name = nullptr;

    platform_lock_lock(&NamedEvents::lock);
    if (NamedEvents::names != nullptr && event_id < NamedEvents::names->size()) {
        event_name = (*NamedEvents::names)[event_id].second;
    }
    platform_lock_unlock(&NamedEvents::lock);

    return event_name;
}

const char *AGGraphGetTraceEventSubsystem(AGNamedTraceEventID event_id) {
    const char *event_subsystem = nullptr;

    platform_lock_lock(&NamedEvents::lock);
    if (NamedEvents::names != nullptr && event_id < NamedEvents::names->size()) {
        event_subsystem = (*NamedEvents::names)[event_id].first;
    }
    platform_lock_unlock(&NamedEvents::lock);

    return event_subsystem;
}

void AGGraphAddNamedTraceEvent(AGGraphRef graph, AGNamedTraceEventID event_id, size_t event_arg_count,
                                const uint32_t *event_args, CFDataRef data, AGNamedTraceEventFlags flags) {
    auto *graph_context = IAG::Graph::Context::from_cf(graph);
    graph_context->graph().foreach_trace(
        [&graph_context, &event_id, &event_arg_count, &event_args, &data, &flags](IAG::Trace &trace) {
            trace.named_event(*graph_context, event_id, event_arg_count, event_args, data, flags);
        });
}

// MARK: Description

#if TARGET_OS_MAC
void AGGraphArchiveJSON(const char *filename) { IAG::Graph::write_to_file(nullptr, filename, false); }

void AGGraphArchiveJSON2(const char *filename, bool exclude_values) {
    IAG::Graph::write_to_file(nullptr, filename, exclude_values);
}
#endif
