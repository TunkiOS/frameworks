#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

typedef NSArray<MPSGraphTensor *> * _Nonnull (^MPSGraphControlFlowDependencyBlock)();
typedef NSArray<MPSGraphTensor *> * _Nonnull (^MPSGraphIfThenElseBlock)();
typedef MPSGraphTensor * _Nonnull (^MPSGraphWhileBeforeBlock)(NSArray<MPSGraphTensor *> * _Nonnull __strong, NSMutableArray<MPSGraphTensor *> * _Nonnull);
typedef NSArray<MPSGraphTensor *> * _Nonnull (^MPSGraphWhileAfterBlock)(NSArray<MPSGraphTensor *> * _Nonnull);
typedef NSArray<MPSGraphTensor *> * _Nonnull (^MPSGraphForLoopBodyBlock)(MPSGraphTensor * _Nonnull __strong, NSArray<MPSGraphTensor *> * _Nonnull);

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0))
@interface MPSGraph(MPSGraphControlFlowOps)
- (nonnull NSArray<MPSGraphTensor *> *)controlDependencyWithOperations:(nonnull NSArray<MPSGraphOperation *> *)operations dependentBlock:(nonnull MPSGraphControlFlowDependencyBlock)dependentBlock name:(NSString * _Nullable)name;
- (nonnull NSArray<MPSGraphTensor *> *)ifWithPredicateTensor:(nonnull MPSGraphTensor *)predicateTensor thenBlock:(nonnull MPSGraphIfThenElseBlock)thenBlock elseBlock:(MPSGraphIfThenElseBlock _Nullable)elseBlock name:(NSString * _Nullable)name __attribute__((swift_name("if(_:then:else:name:)")));
- (nonnull NSArray<MPSGraphTensor *> *)whileWithInitialInputs:(nonnull NSArray<MPSGraphTensor *> *)initialInputs before:(nonnull MPSGraphWhileBeforeBlock)before after:(nonnull MPSGraphWhileAfterBlock)after name:(NSString * _Nullable)name __attribute__((swift_name("while(initialInputs:before:after:name:)")));
- (nonnull NSArray<MPSGraphTensor *> *)forLoopWithLowerBound:(nonnull MPSGraphTensor *)lowerBound upperBound:(nonnull MPSGraphTensor *)upperBound step:(nonnull MPSGraphTensor *)step initialBodyArguments:(nonnull NSArray<MPSGraphTensor *> *)initialBodyArguments body:(nonnull MPSGraphForLoopBodyBlock)body name:(NSString * _Nullable)name __attribute__((swift_name("for(lowerBound:upperBound:step:initialBodyArguments:body:name:)")));
- (nonnull NSArray<MPSGraphTensor *> *)forLoopWithNumberOfIterations:(nonnull MPSGraphTensor *)numberOfIterations initialBodyArguments:(nonnull NSArray<MPSGraphTensor *> *)initialBodyArguments body:(nonnull MPSGraphForLoopBodyBlock)body name:(NSString * _Nullable)name __attribute__((swift_name("for(numberOfIterations:initialBodyArguments:body:name:)")));
@end

#ifdef __cplusplus
}
#endif
