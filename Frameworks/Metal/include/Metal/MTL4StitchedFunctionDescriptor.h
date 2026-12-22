#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTL4FunctionDescriptor.h>

@class MTLFunctionStitchingGraph;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4StitchedFunctionDescriptor : MTL4FunctionDescriptor
@property (copy, nonatomic, nullable) MTLFunctionStitchingGraph *functionGraph;
@property (copy, nonatomic, nullable) NSArray<MTL4FunctionDescriptor *> *functionDescriptors;
@end

#ifdef __cplusplus
}
#endif
