#pragma once
#include <os/availability.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLMutability : NSUInteger;
typedef enum MTLMutability MTLMutability;

/// Whether a buffer changes before it was used.
enum API_AVAILABLE(macos(10.13), ios(11.0)) MTLMutability : NSUInteger {
    /// As usual.
    MTLMutabilityDefault = 0,
    /// Mutable.
    MTLMutabilityMutable = 1,
    /// Immutable.
    MTLMutabilityImmutable = 2
};
enum __attribute__((enum_extensibility(open))) MTLShaderValidation : NSInteger;
typedef enum MTLShaderValidation MTLShaderValidation;

/// Whether shaders are watched.
enum API_AVAILABLE(macos(15.0), ios(18.0)) MTLShaderValidation : NSInteger {
    /// As usual.
    MTLShaderValidationDefault = 0,
    /// On.
    MTLShaderValidationEnabled = 1,
    /// Off.
    MTLShaderValidationDisabled = 2
};
enum __attribute__((enum_extensibility(open))) MTLForwardProgressUsage : NSInteger;
typedef enum MTLForwardProgressUsage MTLForwardProgressUsage;

/// Whether threads that wait for each other get on.
enum API_AVAILABLE(macos(27.0), ios(27.0)) MTLForwardProgressUsage : NSInteger {
    /// Automatic.
    MTLForwardProgressUsageAutomatic = 0,
    /// Weak.
    MTLForwardProgressUsageWeak = 1,
    /// SIMD group parallel.
    MTLForwardProgressUsageSIMDGroupParallel = 2
};

/// Describes a buffer that a pipeline uses.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLPipelineBufferDescriptor : NSObject <NSCopying>
/// The mutability.
@property (nonatomic) MTLMutability mutability;
@end

/// Descriptions of buffers, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLPipelineBufferDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLPipelineBufferDescriptor *)objectAtIndexedSubscript:(NSUInteger)bufferIndex;
/// Sets the one at an index.
- (void)setObject:(nullable MTLPipelineBufferDescriptor *)buffer atIndexedSubscript:(NSUInteger)bufferIndex;
@end

#ifdef __cplusplus
}
#endif
