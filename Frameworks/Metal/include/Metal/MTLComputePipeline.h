#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTLArgument.h>
#import <Metal/MTLStageInputOutputDescriptor.h>
#import <Metal/MTLPipeline.h>
#import <Metal/MTLAllocation.h>
#import <Metal/MTLLinkedFunctions.h>

@protocol MTLFunctionHandle;
@protocol MTLDynamicLibrary;

#ifdef __cplusplus
extern "C" {
#endif

/// The arguments of a function that computes.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLComputePipelineReflection : NSObject
/// The bindings.
@property (readonly, nonnull) NSArray<id<MTLBinding>> *bindings API_AVAILABLE(ios(16.0), macos(13.0));
/// The arguments.
@property (readonly) NSArray<MTLArgument *> * _Nonnull arguments API_DEPRECATED("No longer supported.", ios(8.0, 16.0), macos(10.11, 13.0));
@end

/// Describes a pipeline that computes.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface MTLComputePipelineDescriptor : NSObject <NSCopying>
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// The compute function.
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> computeFunction;
/// Whether this is so: thread group size is multiple of thread execution width.
@property (readwrite, nonatomic) BOOL threadGroupSizeIsMultipleOfThreadExecutionWidth;
/// The most there can be: total threads per threadgroup.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerThreadgroup API_AVAILABLE(ios(12.0), macos(10.14));
/// The stage input descriptor.
@property (copy, nonatomic, nullable) MTLStageInputOutputDescriptor *stageInputDescriptor API_AVAILABLE(ios(10.0), macos(10.12));
/// The buffers.
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull buffers API_AVAILABLE(ios(11.0), macos(10.13));
/// Whether it can do this: indirect command buffers.
@property (readwrite, nonatomic) BOOL supportIndirectCommandBuffers API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0));
/// The insert libraries.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLDynamicLibrary>> *insertLibraries API_DEPRECATED("No longer supported.", ios(14.0, 15.0), macos(11.0, 12.0));
/// The preloaded libraries.
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLDynamicLibrary>> *preloadedLibraries API_AVAILABLE(ios(15.0), macos(12.0));
/// The binary archives.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(14.0), macos(11.0));
/// Makes everything as it was at first.
- (void)reset;
/// The linked functions.
@property (copy, nonatomic, nullable) MTLLinkedFunctions *linkedFunctions API_AVAILABLE(ios(14.0), macos(11.0));
/// Whether it can do this: adding binary functions.
@property (readwrite, nonatomic) BOOL supportAddingBinaryFunctions API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
/// The most there can be: call stack depth.
@property (readwrite, nonatomic) NSUInteger maxCallStackDepth API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
/// The shader validation.
@property (readwrite, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
/// How many it has to be: threads per threadgroup.
@property (readwrite, nonatomic) MTLSize requiredThreadsPerThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
/// The forward progress usage.
@property (readwrite, nonatomic) MTLForwardProgressUsage forwardProgressUsage API_AVAILABLE(ios(27.0), macos(27.0));
/// The contention relief.
@property (readwrite, nonatomic) MTLContentionRelief contentionRelief API_AVAILABLE(ios(27.0), macos(27.0));
/// Whether this is so: optimize for persistent kernel.
@property (readwrite, nonatomic) BOOL optimizeForPersistentKernel API_AVAILABLE(ios(27.0), macos(27.0));
@end

/// A function that computes, ready to run.
API_AVAILABLE(ios(8.0), macos(10.11))
NS_SWIFT_SENDABLE
@protocol MTLComputePipelineState <MTLAllocation, NSObject>
/// A name for looking at later.
@property (readonly, nullable) NSString *label API_AVAILABLE(ios(11.0), macos(10.13));
/// The reflection.
@property (readonly, nullable) MTLComputePipelineReflection *reflection API_AVAILABLE(ios(26.0), macos(26.0));
/// A function that others can call.
- (nullable id<MTLFunctionHandle>)functionHandleWithName:(nonnull NSString *)name API_AVAILABLE(macos(26.0), ios(26.0));
/// A function that others can call.
- (nullable id<MTLFunctionHandle>)functionHandleWithBinaryFunction:(nonnull id<MTL4BinaryFunction>)function API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a compute pipeline state.
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithBinaryFunctions:(nonnull NSArray<id<MTL4BinaryFunction>> *)additionalBinaryFunctions error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// The most there can be: total threads per threadgroup.
@property (readonly) NSUInteger maxTotalThreadsPerThreadgroup;
/// The thread execution width.
@property (readonly) NSUInteger threadExecutionWidth;
/// The static threadgroup memory length.
@property (readonly) NSUInteger staticThreadgroupMemoryLength API_AVAILABLE(ios(11.0), macos(10.13));
/// How much memory or space that needs.
- (NSUInteger)imageblockMemoryLengthForDimensions:(MTLSize)imageblockDimensions API_AVAILABLE(ios(11.0), macos(11.0), macCatalyst(14.0), tvos(14.5));
/// Whether it can do this: indirect command buffers.
@property (readonly) BOOL supportIndirectCommandBuffers API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0));
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
/// A function that others can call.
- (nullable id<MTLFunctionHandle>)functionHandleWithFunction:(nonnull id<MTLFunction>)function API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Makes a compute pipeline state.
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithAdditionalBinaryFunctions:(nonnull NSArray<id<MTLFunction>> *)functions error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Makes a visible function table.
- (nullable id<MTLVisibleFunctionTable>)newVisibleFunctionTableWithDescriptor:(MTLVisibleFunctionTableDescriptor * _Nonnull)descriptor API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Makes an intersection function table.
- (nullable id<MTLIntersectionFunctionTable>)newIntersectionFunctionTableWithDescriptor:(MTLIntersectionFunctionTableDescriptor * _Nonnull)descriptor API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// The shader validation.
@property (readonly, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
/// How many it has to be: threads per threadgroup.
@property (readonly) MTLSize requiredThreadsPerThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
/// How many threadgroups to run when they never end.
- (NSUInteger)recommendedPersistentThreadgroupsPerGridForThreadsPerThreadgroup:(MTLSize)threadsPerThreadgroup API_AVAILABLE(macos(27.0), ios(27.0));
/// The forward progress usage.
@property (readonly) MTLForwardProgressUsage forwardProgressUsage API_AVAILABLE(ios(27.0), macos(27.0));
@end

#ifdef __cplusplus
}
#endif
