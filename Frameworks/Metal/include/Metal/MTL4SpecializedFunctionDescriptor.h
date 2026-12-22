#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTL4FunctionDescriptor.h>
#import <Metal/MTLFunctionConstantValues.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4SpecializedFunctionDescriptor : MTL4FunctionDescriptor
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *functionDescriptor;
@property (copy, atomic, nullable) NSString *specializedName;
@property (copy, nonatomic, nullable) MTLFunctionConstantValues *constantValues;
@end

#ifdef __cplusplus
}
#endif
