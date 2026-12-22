#pragma once
#include <os/availability.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLMutability : NSUInteger;
typedef enum MTLMutability MTLMutability;

enum API_AVAILABLE(macos(10.13), ios(11.0)) MTLMutability : NSUInteger {
    MTLMutabilityDefault = 0,
    MTLMutabilityMutable = 1,
    MTLMutabilityImmutable = 2
};
enum __attribute__((enum_extensibility(open))) MTLShaderValidation : NSInteger;
typedef enum MTLShaderValidation MTLShaderValidation;

enum API_AVAILABLE(macos(15.0), ios(18.0)) MTLShaderValidation : NSInteger {
    MTLShaderValidationDefault = 0,
    MTLShaderValidationEnabled = 1,
    MTLShaderValidationDisabled = 2
};
enum __attribute__((enum_extensibility(open))) MTLForwardProgressUsage : NSInteger;
typedef enum MTLForwardProgressUsage MTLForwardProgressUsage;

enum API_AVAILABLE(macos(27.0), ios(27.0)) MTLForwardProgressUsage : NSInteger {
    MTLForwardProgressUsageAutomatic = 0,
    MTLForwardProgressUsageWeak = 1,
    MTLForwardProgressUsageSIMDGroupParallel = 2
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLPipelineBufferDescriptor : NSObject <NSCopying>
@property (nonatomic) MTLMutability mutability;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLPipelineBufferDescriptorArray : NSObject
- (nonnull MTLPipelineBufferDescriptor *)objectAtIndexedSubscript:(NSUInteger)bufferIndex;
- (void)setObject:(nullable MTLPipelineBufferDescriptor *)buffer atIndexedSubscript:(NSUInteger)bufferIndex;
@end

#ifdef __cplusplus
}
#endif
