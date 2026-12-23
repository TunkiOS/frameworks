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

/// For the newer commands: shader reflection.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4ShaderReflection : NSUInteger {
    /// Nothing.
    MTL4ShaderReflectionNone = 0,
    /// Binding info.
    MTL4ShaderReflectionBindingInfo = 1 << 0,
    /// Buffer type info.
    MTL4ShaderReflectionBufferTypeInfo = 1 << 1
};
enum __attribute__((enum_extensibility(open))) MTL4AlphaToOneState : NSInteger;
typedef enum MTL4AlphaToOneState MTL4AlphaToOneState;

/// For the newer commands: alpha to one state.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4AlphaToOneState : NSInteger {
    /// Off.
    MTL4AlphaToOneStateDisabled = 0,
    /// On.
    MTL4AlphaToOneStateEnabled = 1
};
enum __attribute__((enum_extensibility(open))) MTL4AlphaToCoverageState : NSInteger;
typedef enum MTL4AlphaToCoverageState MTL4AlphaToCoverageState;

/// For the newer commands: alpha to coverage state.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4AlphaToCoverageState : NSInteger {
    /// Off.
    MTL4AlphaToCoverageStateDisabled = 0,
    /// On.
    MTL4AlphaToCoverageStateEnabled = 1
};
enum __attribute__((enum_extensibility(open))) MTL4BlendState : NSInteger;
typedef enum MTL4BlendState MTL4BlendState;

/// For the newer commands: blend state.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4BlendState : NSInteger {
    /// Off.
    MTL4BlendStateDisabled = 0,
    /// On.
    MTL4BlendStateEnabled = 1,
    /// It is said later.
    MTL4BlendStateUnspecialized API_AVAILABLE(macos(26.0), ios(26.0)) = 2
};
enum __attribute__((enum_extensibility(open))) MTL4IndirectCommandBufferSupportState : NSInteger;
typedef enum MTL4IndirectCommandBufferSupportState MTL4IndirectCommandBufferSupportState;

/// For the newer commands: indirect command buffer support state.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4IndirectCommandBufferSupportState : NSInteger {
    /// Off.
    MTL4IndirectCommandBufferSupportStateDisabled = 0,
    /// On.
    MTL4IndirectCommandBufferSupportStateEnabled = 1
};

/// For the newer commands: how to make a pipeline.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4PipelineOptions : NSObject <NSCopying>
/// The shader validation.
@property (readwrite, nonatomic) MTLShaderValidation shaderValidation;
/// The shader reflection.
@property (readwrite, nonatomic) MTL4ShaderReflection shaderReflection;
@end

/// For the newer commands: describes a pipeline.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4PipelineDescriptor : NSObject <NSCopying>
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// The options.
@property (readwrite, retain, nonatomic, nullable) MTL4PipelineOptions *options;
@end

#ifdef __cplusplus
}
#endif
