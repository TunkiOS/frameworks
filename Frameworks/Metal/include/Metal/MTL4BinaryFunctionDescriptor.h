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

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4BinaryFunctionOptions : NSUInteger {
    MTL4BinaryFunctionOptionNone = 0,
    MTL4BinaryFunctionOptionPipelineIndependent = 1 << 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4BinaryFunctionDescriptor : NSObject <NSCopying>
@property (readwrite, copy, nonnull) NSString *name;
@property (readwrite, copy, nonatomic) MTL4FunctionDescriptor * _Nonnull functionDescriptor;
@property (nonatomic) MTL4BinaryFunctionOptions options;
@end

#ifdef __cplusplus
}
#endif
