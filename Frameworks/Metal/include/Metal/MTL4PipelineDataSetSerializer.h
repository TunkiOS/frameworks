#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTL4PipelineDataSetSerializerConfiguration : NSUInteger;
typedef enum MTL4PipelineDataSetSerializerConfiguration MTL4PipelineDataSetSerializerConfiguration;

/// For the newer commands: pipeline data set serializer configuration.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4PipelineDataSetSerializerConfiguration : NSUInteger {
    /// Capture descriptors.
    MTL4PipelineDataSetSerializerConfigurationCaptureDescriptors = (1 << 0),
    /// Capture binaries.
    MTL4PipelineDataSetSerializerConfigurationCaptureBinaries = (1 << 1)
};

/// For the newer commands: describes a pipeline data set serializer.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4PipelineDataSetSerializerDescriptor : NSObject <NSCopying>
/// The configuration.
@property (readwrite, nonatomic) MTL4PipelineDataSetSerializerConfiguration configuration;
@end

/// For the newer commands: pipeline data set serializer.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4PipelineDataSetSerializer <NSObject>
/// Writes it to a file.
- (BOOL)serializeAsArchiveAndFlushToURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
/// Writes it to a file.
- (nullable NSData *)serializeAsPipelinesScriptWithError:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
