// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

bnns_graph_t BNNSGraphCompileFromFile(const char * _Nonnull filename, const char * _Nullable function, bnns_graph_compile_options_t options) { Stop(__func__); }
void BNNSGraphCompileOptionsDestroy(bnns_graph_compile_options_t options) { Stop(__func__); }
bool BNNSGraphCompileOptionsGetGenerateDebugInfo(const bnns_graph_compile_options_t options) { Stop(__func__); }
BNNSGraphOptimizationPreference BNNSGraphCompileOptionsGetOptimizationPreference(bnns_graph_compile_options_t options) { Stop(__func__); }
int BNNSGraphCompileOptionsGetOutputFD(bnns_graph_compile_options_t options) { Stop(__func__); }
const char * _Nullable BNNSGraphCompileOptionsGetOutputPath(bnns_graph_compile_options_t options) { Stop(__func__); }
bool BNNSGraphCompileOptionsGetTargetSingleThread(const bnns_graph_compile_options_t options) { Stop(__func__); }
bnns_graph_compile_options_t BNNSGraphCompileOptionsMakeDefault(void) { Stop(__func__); }
void BNNSGraphCompileOptionsSetGenerateDebugInfo(bnns_graph_compile_options_t options, bool value) { Stop(__func__); }
void BNNSGraphCompileOptionsSetMessageLogCallback(bnns_graph_compile_options_t options, bnns_graph_compile_message_fn_t _Nonnull log_callback, bnns_user_message_data_t * _Nullable additional_logging_arguments) { Stop(__func__); }
void BNNSGraphCompileOptionsSetMessageLogMask(bnns_graph_compile_options_t options, uint32_t log_level_mask) { Stop(__func__); }
void BNNSGraphCompileOptionsSetOptimizationPreference(bnns_graph_compile_options_t options, BNNSGraphOptimizationPreference preference) { Stop(__func__); }
void BNNSGraphCompileOptionsSetOutputFD(bnns_graph_compile_options_t options, int fd) { Stop(__func__); }
void BNNSGraphCompileOptionsSetOutputPath(bnns_graph_compile_options_t options, const char * _Nullable path) { Stop(__func__); }
void BNNSGraphCompileOptionsSetTargetSingleThread(bnns_graph_compile_options_t options, bool value) { Stop(__func__); }
void BNNSGraphContextDestroy(bnns_graph_context_t context) { Stop(__func__); }
void BNNSGraphContextEnableNanAndInfChecks(bnns_graph_context_t context, bool enable_check_for_nans_inf) { Stop(__func__); }
int BNNSGraphContextExecute(bnns_graph_context_t context, const char * _Nullable function, size_t argument_count, bnns_graph_argument_t * _Nonnull arguments, size_t workspace_size, char * _Nullable workspace) { Stop(__func__); }
int BNNSGraphContextGetTensor(bnns_graph_context_t context, const char * _Nullable function, const char * _Nonnull argument, bool fill_known_dynamic_shapes, BNNSTensor * _Nonnull tensor) { Stop(__func__); }
size_t BNNSGraphContextGetWorkspaceSize(bnns_graph_context_t context, const char * _Nullable function) { Stop(__func__); }
bnns_graph_context_t BNNSGraphContextMake(const bnns_graph_t graph) { Stop(__func__); }
bnns_graph_context_t BNNSGraphContextMakeStreaming(bnns_graph_t graph, const char * _Nullable function, size_t initial_states_count, const BNNSTensor * _Nullable initial_states) { Stop(__func__); }
int BNNSGraphContextSetArgumentType(bnns_graph_context_t context, BNNSGraphArgumentType argument_type) { Stop(__func__); }
int BNNSGraphContextSetBatchSize(bnns_graph_context_t context, const char * _Nullable function, uint64_t batch_size) { Stop(__func__); }
int BNNSGraphContextSetDynamicShapes(bnns_graph_context_t context, const char * _Nullable function, size_t shapes_count, bnns_graph_shape_t * _Nonnull shapes) { Stop(__func__); }
int BNNSGraphContextSetMessageLogCallback(bnns_graph_context_t context, bnns_graph_execute_message_fn_t _Nonnull log_callback_fn, bnns_user_message_data_t * _Nullable additional_logging_arguments) { Stop(__func__); }
int BNNSGraphContextSetMessageLogMask(bnns_graph_context_t context, uint32_t log_level_mask) { Stop(__func__); }
int BNNSGraphContextSetOutputAllocationCallback(bnns_graph_context_t context, bnns_graph_realloc_fn_t _Nullable realloc, bnns_graph_free_all_fn_t _Nullable free, size_t user_memory_context_size, void * _Nullable user_memory_context) { Stop(__func__); }
int BNNSGraphContextSetStreamingAdvanceCount(const bnns_graph_context_t context, size_t advance_count) { Stop(__func__); }
int BNNSGraphContextSetWorkspaceAllocationCallback(bnns_graph_context_t context, bnns_graph_realloc_fn_t _Nullable realloc, bnns_graph_free_all_fn_t _Nullable free, size_t user_memory_context_size, void * _Nullable user_memory_context) { Stop(__func__); }
size_t BNNSGraphGetArgumentCount(bnns_graph_t graph, const char * _Nullable function) { Stop(__func__); }
int BNNSGraphGetArgumentIntents(bnns_graph_t graph, const char * _Nullable function, size_t argument_intents_count, BNNSGraphArgumentIntent * _Nonnull argument_intents) { Stop(__func__); }
int BNNSGraphGetArgumentInterleaveFactors(bnns_graph_t graph, const char * _Nullable function, size_t argument_count, const uint16_t * _Nullable * _Nonnull argument_interleave, size_t * _Nonnull argument_interleave_counts) { Stop(__func__); }
int BNNSGraphGetArgumentNames(bnns_graph_t graph, const char * _Nullable function, size_t argument_names_count, const char * _Nullable * _Nonnull argument_names) { Stop(__func__); }
size_t BNNSGraphGetArgumentPosition(const bnns_graph_t graph, const char * _Nullable function, const char * _Nonnull argument) { Stop(__func__); }
size_t BNNSGraphGetFunctionCount(bnns_graph_t graph) { Stop(__func__); }
int BNNSGraphGetFunctionNames(bnns_graph_t graph, size_t function_name_count, const char * _Nullable * _Nonnull function_names) { Stop(__func__); }
size_t BNNSGraphGetInputCount(bnns_graph_t graph, const char * _Nullable function) { Stop(__func__); }
int BNNSGraphGetInputNames(bnns_graph_t graph, const char * _Nullable function, size_t input_names_count, const char * _Nullable * _Nonnull input_names) { Stop(__func__); }
size_t BNNSGraphGetOutputCount(bnns_graph_t graph, const char * _Nullable function) { Stop(__func__); }
int BNNSGraphGetOutputNames(bnns_graph_t graph, const char * _Nullable function, size_t output_names_count, const char * _Nullable * _Nonnull output_names) { Stop(__func__); }
int BNNSGraphTensorFillStrides(bnns_graph_t graph, const char * _Nullable function, const char * _Nonnull argument, BNNSTensor * _Nonnull tensor) { Stop(__func__); }
