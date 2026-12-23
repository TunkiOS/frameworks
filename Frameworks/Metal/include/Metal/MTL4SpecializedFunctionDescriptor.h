#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTL4FunctionDescriptor.h>
#import <Metal/MTLFunctionConstantValues.h>

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: describes a specialized function.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4SpecializedFunctionDescriptor : MTL4FunctionDescriptor
/// The function descriptor.
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *functionDescriptor;
/// The specialized name.
@property (copy, atomic, nullable) NSString *specializedName;
/// The constant values.
@property (copy, nonatomic, nullable) MTLFunctionConstantValues *constantValues;
@end

#ifdef __cplusplus
}
#endif
