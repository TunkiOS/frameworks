#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

@interface MPSGraph(CallOp)
- (nonnull NSArray<MPSGraphTensor *> *)callSymbolName:(nonnull NSString *)symbolName inputTensors:(nonnull NSArray<MPSGraphTensor *> *)inputTensors outputTypes:(nonnull NSArray<MPSGraphType *> *)outputTypes name:(NSString * _Nullable)name __attribute__((swift_name("call(symbolName:inputTensors:outputTypes:name:)"))) API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0));
@end
