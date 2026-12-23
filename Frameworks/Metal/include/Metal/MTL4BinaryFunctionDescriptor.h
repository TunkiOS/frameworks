#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTL4FunctionDescriptor.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTL4BinaryFunctionOptions : NSUInteger;
typedef enum MTL4BinaryFunctionOptions MTL4BinaryFunctionOptions;

/// For the newer commands: how to make a binary function.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4BinaryFunctionOptions : NSUInteger {
    /// Nothing.
    MTL4BinaryFunctionOptionNone = 0,
    /// Pipeline independent.
    MTL4BinaryFunctionOptionPipelineIndependent = 1 << 1
};

/// For the newer commands: describes a binary function.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4BinaryFunctionDescriptor : NSObject <NSCopying>
/// Its name.
@property (readwrite, copy, nonnull) NSString *name;
/// The function descriptor.
@property (readwrite, copy, nonatomic) MTL4FunctionDescriptor * _Nonnull functionDescriptor;
/// The options.
@property (nonatomic) MTL4BinaryFunctionOptions options;
@end

#ifdef __cplusplus
}
#endif
