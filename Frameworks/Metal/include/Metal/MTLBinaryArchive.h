#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

@class MTLComputePipelineDescriptor;
@class MTLRenderPipelineDescriptor;
@class MTLTileRenderPipelineDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLBinaryArchiveDomain API_AVAILABLE(macos(11.0), ios(14.0));
enum __attribute__((enum_extensibility(open))) MTLBinaryArchiveError : NSUInteger;
typedef enum MTLBinaryArchiveError MTLBinaryArchiveError;

enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLBinaryArchiveError : NSUInteger {
    MTLBinaryArchiveErrorNone = 0,
    MTLBinaryArchiveErrorInvalidFile = 1,
    MTLBinaryArchiveErrorUnexpectedElement = 2,
    MTLBinaryArchiveErrorCompilationFailure = 3,
    MTLBinaryArchiveErrorInternalError API_AVAILABLE(macos(13.0), ios(16.0)) = 4
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLBinaryArchiveDescriptor : NSObject <NSCopying>
@property (readwrite, copy, nonatomic, nullable) NSURL *url;
@end

API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLBinaryArchive <NSObject>
@property (copy, atomic, nullable) NSString *label;
@property (readonly) id<MTLDevice> _Nonnull device;
- (BOOL)addComputePipelineFunctionsWithDescriptor:(nonnull MTLComputePipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
- (BOOL)addRenderPipelineFunctionsWithDescriptor:(nonnull MTLRenderPipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
- (BOOL)addTileRenderPipelineFunctionsWithDescriptor:(nonnull MTLTileRenderPipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(tvos(14.5));
- (BOOL)addMeshRenderPipelineFunctionsWithDescriptor:(nonnull MTLMeshRenderPipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0));
- (BOOL)addLibraryWithDescriptor:(nonnull MTLStitchedLibraryDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0));
- (BOOL)serializeToURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
- (BOOL)addFunctionWithDescriptor:(nonnull MTLFunctionDescriptor *)descriptor library:(nonnull id<MTLLibrary>)library error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0));
@end

#ifdef __cplusplus
}
#endif
