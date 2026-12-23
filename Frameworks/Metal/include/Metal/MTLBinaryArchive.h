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

/// The domain of errors: binary archive.
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLBinaryArchiveDomain API_AVAILABLE(macos(11.0), ios(14.0));
enum __attribute__((enum_extensibility(open))) MTLBinaryArchiveError : NSUInteger;
typedef enum MTLBinaryArchiveError MTLBinaryArchiveError;

/// What can go wrong with such a file.
enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLBinaryArchiveError : NSUInteger {
    /// Nothing.
    MTLBinaryArchiveErrorNone = 0,
    /// The file can't be read.
    MTLBinaryArchiveErrorInvalidFile = 1,
    /// Unexpected element.
    MTLBinaryArchiveErrorUnexpectedElement = 2,
    /// It can't be compiled.
    MTLBinaryArchiveErrorCompilationFailure = 3,
    /// Something went wrong inside.
    MTLBinaryArchiveErrorInternalError API_AVAILABLE(macos(13.0), ios(16.0)) = 4
};

/// Describes a file of compiled pipelines.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLBinaryArchiveDescriptor : NSObject <NSCopying>
/// The url.
@property (readwrite, copy, nonatomic, nullable) NSURL *url;
@end

/// Keeps compiled pipelines.
API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLBinaryArchive <NSObject>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// Compiles something and keeps it: compute pipeline.
- (BOOL)addComputePipelineFunctionsWithDescriptor:(nonnull MTLComputePipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
/// Compiles something and keeps it: render pipeline.
- (BOOL)addRenderPipelineFunctionsWithDescriptor:(nonnull MTLRenderPipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
/// Compiles something and keeps it: tile render pipeline.
- (BOOL)addTileRenderPipelineFunctionsWithDescriptor:(nonnull MTLTileRenderPipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(tvos(14.5));
/// Compiles something and keeps it: mesh render pipeline.
- (BOOL)addMeshRenderPipelineFunctionsWithDescriptor:(nonnull MTLMeshRenderPipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0));
/// Compiles a library and keeps it.
- (BOOL)addLibraryWithDescriptor:(nonnull MTLStitchedLibraryDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0));
/// Writes it to a file.
- (BOOL)serializeToURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
/// Compiles a function and keeps it.
- (BOOL)addFunctionWithDescriptor:(nonnull MTLFunctionDescriptor *)descriptor library:(nonnull id<MTLLibrary>)library error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0));
@end

#ifdef __cplusplus
}
#endif
