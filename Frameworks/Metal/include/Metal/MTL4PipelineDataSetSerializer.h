#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTL4PipelineDataSetSerializerConfiguration : NSUInteger;
typedef enum MTL4PipelineDataSetSerializerConfiguration MTL4PipelineDataSetSerializerConfiguration;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4PipelineDataSetSerializerConfiguration : NSUInteger {
    MTL4PipelineDataSetSerializerConfigurationCaptureDescriptors = (1 << 0),
    MTL4PipelineDataSetSerializerConfigurationCaptureBinaries = (1 << 1)
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4PipelineDataSetSerializerDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) MTL4PipelineDataSetSerializerConfiguration configuration;
@end

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4PipelineDataSetSerializer <NSObject>
- (BOOL)serializeAsArchiveAndFlushToURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
- (nullable NSData *)serializeAsPipelinesScriptWithError:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
