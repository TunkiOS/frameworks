#pragma once
#include <os/availability.h>
#include <vecLib/BNNS/bnns_structures.h>
#include <stddef.h>
#include <stdint.h>
#include <TargetConditionals.h>
#include <Availability.h>

typedef struct {
    void * _Nullable data;
    size_t size;
} bnns_graph_t API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));

typedef struct {
    void * _Nullable data;
    size_t size;
} bnns_graph_context_t API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));

typedef struct {
    void * _Nullable data;
    size_t size;
} bnns_graph_compile_options_t API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));

typedef struct {
    size_t rank;
    uint64_t * _Nullable shape;
} bnns_graph_shape_t API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
typedef int (*bnns_graph_realloc_fn_t)(void * _Nullable, size_t, void * _Nullable * _Nonnull, size_t, size_t) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
typedef void (*bnns_graph_free_all_fn_t)(void * _Nullable, size_t) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
#ifdef __OBJC__

typedef enum : uint32_t {
    BNNSGraphMessageLevelInfo API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 1,
    BNNSGraphMessageLevelUnsupported API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 2,
    BNNSGraphMessageLevelWarning API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 4,
    BNNSGraphMessageLevelError API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 8
} BNNSGraphMessageLevel;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__

enum {
    BNNSGraphMessageLevelInfo API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 1,
    BNNSGraphMessageLevelUnsupported API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 2,
    BNNSGraphMessageLevelWarning API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 4,
    BNNSGraphMessageLevelError API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 8
};
typedef uint32_t BNNSGraphMessageLevel;
#endif

typedef struct {
    size_t size;
    void * _Nullable data;
} bnns_user_message_data_t API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
typedef void (*bnns_graph_execute_message_fn_t)(BNNSGraphMessageLevel, const char * _Nonnull, const char * _Nullable, bnns_user_message_data_t * _Nullable) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
typedef void (*bnns_graph_compile_message_fn_t)(BNNSGraphMessageLevel, const char * _Nonnull, const char * _Nullable, bnns_user_message_data_t * _Nullable) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
bnns_graph_compile_options_t BNNSGraphCompileOptionsMakeDefault(void) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
void BNNSGraphCompileOptionsDestroy(bnns_graph_compile_options_t options) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
void BNNSGraphCompileOptionsSetTargetSingleThread(bnns_graph_compile_options_t options, bool value) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
bool BNNSGraphCompileOptionsGetTargetSingleThread(const bnns_graph_compile_options_t options) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
void BNNSGraphCompileOptionsSetGenerateDebugInfo(bnns_graph_compile_options_t options, bool value) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
bool BNNSGraphCompileOptionsGetGenerateDebugInfo(const bnns_graph_compile_options_t options) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
#ifdef __OBJC__

typedef enum : uint32_t {
    BNNSGraphOptimizationPreferencePerformance API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 0,
    BNNSGraphOptimizationPreferenceIRSize API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 1
} BNNSGraphOptimizationPreference;
#else

enum {
    BNNSGraphOptimizationPreferencePerformance API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 0,
    BNNSGraphOptimizationPreferenceIRSize API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 1
};
typedef uint32_t BNNSGraphOptimizationPreference;
#endif
void BNNSGraphCompileOptionsSetOptimizationPreference(bnns_graph_compile_options_t options, BNNSGraphOptimizationPreference preference) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
BNNSGraphOptimizationPreference BNNSGraphCompileOptionsGetOptimizationPreference(bnns_graph_compile_options_t options) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
void BNNSGraphCompileOptionsSetMessageLogCallback(bnns_graph_compile_options_t options, bnns_graph_compile_message_fn_t _Nonnull log_callback, bnns_user_message_data_t * _Nullable additional_logging_arguments) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
void BNNSGraphCompileOptionsSetMessageLogMask(bnns_graph_compile_options_t options, uint32_t log_level_mask) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
void BNNSGraphCompileOptionsSetOutputPath(bnns_graph_compile_options_t options, const char * _Nullable path) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
const char * _Nullable BNNSGraphCompileOptionsGetOutputPath(bnns_graph_compile_options_t options) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
void BNNSGraphCompileOptionsSetOutputFD(bnns_graph_compile_options_t options, int fd) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphCompileOptionsGetOutputFD(bnns_graph_compile_options_t options) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
bnns_graph_t BNNSGraphCompileFromFile(const char * _Nonnull filename, const char * _Nullable function, bnns_graph_compile_options_t options) asm("_BNNSGraphCompileFromFile_v2") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
size_t BNNSGraphGetInputCount(bnns_graph_t graph, const char * _Nullable function) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
size_t BNNSGraphGetOutputCount(bnns_graph_t graph, const char * _Nullable function) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
size_t BNNSGraphGetArgumentCount(bnns_graph_t graph, const char * _Nullable function) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
size_t BNNSGraphGetFunctionCount(bnns_graph_t graph) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphGetInputNames(bnns_graph_t graph, const char * _Nullable function, size_t input_names_count, const char * _Nullable * _Nonnull input_names) asm("_BNNSGraphGetInputNames_v2") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphGetOutputNames(bnns_graph_t graph, const char * _Nullable function, size_t output_names_count, const char * _Nullable * _Nonnull output_names) asm("_BNNSGraphGetOutputNames_v2") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphGetArgumentNames(bnns_graph_t graph, const char * _Nullable function, size_t argument_names_count, const char * _Nullable * _Nonnull argument_names) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphGetFunctionNames(bnns_graph_t graph, size_t function_name_count, const char * _Nullable * _Nonnull function_names) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
#ifdef __OBJC__

typedef enum : uint32_t {
    BNNSGraphArgumentIntentIn API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 1,
    BNNSGraphArgumentIntentOut API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 2,
    BNNSGraphArgumentIntentInOut API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = BNNSGraphArgumentIntentIn | BNNSGraphArgumentIntentOut
} BNNSGraphArgumentIntent;
#else

enum {
    BNNSGraphArgumentIntentIn API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 1,
    BNNSGraphArgumentIntentOut API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 2,
    BNNSGraphArgumentIntentInOut API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = BNNSGraphArgumentIntentIn | BNNSGraphArgumentIntentOut
};
typedef uint32_t BNNSGraphArgumentIntent;
#endif
int BNNSGraphGetArgumentIntents(bnns_graph_t graph, const char * _Nullable function, size_t argument_intents_count, BNNSGraphArgumentIntent * _Nonnull argument_intents) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
size_t BNNSGraphGetArgumentPosition(const bnns_graph_t graph, const char * _Nullable function, const char * _Nonnull argument) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphGetArgumentInterleaveFactors(bnns_graph_t graph, const char * _Nullable function, size_t argument_count, const uint16_t * _Nullable * _Nonnull argument_interleave, size_t * _Nonnull argument_interleave_counts) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
#ifdef __OBJC__

typedef enum : uint32_t {
    BNNSGraphArgumentTypePointer API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 0,
    BNNSGraphArgumentTypeTensor API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 2
} BNNSGraphArgumentType;
#else

enum {
    BNNSGraphArgumentTypePointer API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 0,
    BNNSGraphArgumentTypeTensor API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 2
};
typedef uint32_t BNNSGraphArgumentType;
#endif

typedef struct {
    union {
        BNNSTensor * _Nullable tensor;
        BNNSNDArrayDescriptor * _Nullable descriptor;
        void * _Nullable data_ptr;
    };
    size_t data_ptr_size;
} bnns_graph_argument_t;
bnns_graph_context_t BNNSGraphContextMake(const bnns_graph_t graph) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
bnns_graph_context_t BNNSGraphContextMakeStreaming(bnns_graph_t graph, const char * _Nullable function, size_t initial_states_count, const BNNSTensor * _Nullable initial_states) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
void BNNSGraphContextDestroy(bnns_graph_context_t context) asm("_BNNSGraphContextDestroy_v2") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphContextSetDynamicShapes(bnns_graph_context_t context, const char * _Nullable function, size_t shapes_count, bnns_graph_shape_t * _Nonnull shapes) asm("_BNNSGraphContextSetDynamicShapes_v2") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphContextSetBatchSize(bnns_graph_context_t context, const char * _Nullable function, uint64_t batch_size) asm("_BNNSGraphContextSetBatchSize_v2") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphContextSetArgumentType(bnns_graph_context_t context, BNNSGraphArgumentType argument_type) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
void BNNSGraphContextEnableNanAndInfChecks(bnns_graph_context_t context, bool enable_check_for_nans_inf) asm("_BNNSGraphContextEnableNanAndInfChecks") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphContextSetStreamingAdvanceCount(const bnns_graph_context_t context, size_t advance_count) API_AVAILABLE(macos(15.4), ios(18.4), watchos(11.4), tvos(18.4));
int BNNSGraphContextExecute(bnns_graph_context_t context, const char * _Nullable function, size_t argument_count, bnns_graph_argument_t * _Nonnull arguments, size_t workspace_size, char * _Nullable workspace) asm("_BNNSGraphContextExecute_v2") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
size_t BNNSGraphContextGetWorkspaceSize(bnns_graph_context_t context, const char * _Nullable function) asm("_BNNSGraphContextGetWorkspaceSize_v2") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphContextGetTensor(bnns_graph_context_t context, const char * _Nullable function, const char * _Nonnull argument, bool fill_known_dynamic_shapes, BNNSTensor * _Nonnull tensor) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphTensorFillStrides(bnns_graph_t graph, const char * _Nullable function, const char * _Nonnull argument, BNNSTensor * _Nonnull tensor) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphContextSetWorkspaceAllocationCallback(bnns_graph_context_t context, bnns_graph_realloc_fn_t _Nullable realloc, bnns_graph_free_all_fn_t _Nullable free, size_t user_memory_context_size, void * _Nullable user_memory_context) asm("_BNNSGraphContextSetWorkspaceAllocationCallback_v2") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphContextSetOutputAllocationCallback(bnns_graph_context_t context, bnns_graph_realloc_fn_t _Nullable realloc, bnns_graph_free_all_fn_t _Nullable free, size_t user_memory_context_size, void * _Nullable user_memory_context) asm("_BNNSGraphContextSetOutputAllocationCallback_v2") API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphContextSetMessageLogCallback(bnns_graph_context_t context, bnns_graph_execute_message_fn_t _Nonnull log_callback_fn, bnns_user_message_data_t * _Nullable additional_logging_arguments) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
int BNNSGraphContextSetMessageLogMask(bnns_graph_context_t context, uint32_t log_level_mask) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));

#ifdef __cplusplus
}
#endif
