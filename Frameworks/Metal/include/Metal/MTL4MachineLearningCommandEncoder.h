#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLBlitCommandEncoder.h>
#import <Metal/MTL4CommandEncoder.h>

@protocol MTL4ArgumentTable;
@protocol MTL4MachineLearningPipelineState;

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: machine learning command encoder.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4MachineLearningCommandEncoder <MTL4CommandEncoder>
/// Sets the pipeline state.
- (void)setPipelineState:(nonnull id<MTL4MachineLearningPipelineState>)pipelineState;
/// Sets the arguments.
- (void)setArgumentTable:(nullable id<MTL4ArgumentTable>)argumentTable;
/// Runs the function in many threads.
- (void)dispatchNetworkWithIntermediatesHeap:(nonnull id<MTLHeap>)heap;
@end

#ifdef __cplusplus
}
#endif
