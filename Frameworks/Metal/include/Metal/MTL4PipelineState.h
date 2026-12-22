#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLPipeline.h>
#import <Metal/MTLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTL4ShaderReflection : NSUInteger;
typedef enum MTL4ShaderReflection MTL4ShaderReflection;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4ShaderReflection : NSUInteger {
    MTL4ShaderReflectionNone = 0,
    MTL4ShaderReflectionBindingInfo = 1 << 0,
    MTL4ShaderReflectionBufferTypeInfo = 1 << 1
};
enum __attribute__((enum_extensibility(open))) MTL4AlphaToOneState : NSInteger;
typedef enum MTL4AlphaToOneState MTL4AlphaToOneState;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4AlphaToOneState : NSInteger {
    MTL4AlphaToOneStateDisabled = 0,
    MTL4AlphaToOneStateEnabled = 1
};
enum __attribute__((enum_extensibility(open))) MTL4AlphaToCoverageState : NSInteger;
typedef enum MTL4AlphaToCoverageState MTL4AlphaToCoverageState;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4AlphaToCoverageState : NSInteger {
    MTL4AlphaToCoverageStateDisabled = 0,
    MTL4AlphaToCoverageStateEnabled = 1
};
enum __attribute__((enum_extensibility(open))) MTL4BlendState : NSInteger;
typedef enum MTL4BlendState MTL4BlendState;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4BlendState : NSInteger {
    MTL4BlendStateDisabled = 0,
    MTL4BlendStateEnabled = 1,
    MTL4BlendStateUnspecialized API_AVAILABLE(macos(26.0), ios(26.0)) = 2
};
enum __attribute__((enum_extensibility(open))) MTL4IndirectCommandBufferSupportState : NSInteger;
typedef enum MTL4IndirectCommandBufferSupportState MTL4IndirectCommandBufferSupportState;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4IndirectCommandBufferSupportState : NSInteger {
    MTL4IndirectCommandBufferSupportStateDisabled = 0,
    MTL4IndirectCommandBufferSupportStateEnabled = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4PipelineOptions : NSObject <NSCopying>
@property (readwrite, nonatomic) MTLShaderValidation shaderValidation;
@property (readwrite, nonatomic) MTL4ShaderReflection shaderReflection;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4PipelineDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *label;
@property (readwrite, retain, nonatomic, nullable) MTL4PipelineOptions *options;
@end

#ifdef __cplusplus
}
#endif
