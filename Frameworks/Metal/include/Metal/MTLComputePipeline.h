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

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLComputePipelineReflection : NSObject
@property (readonly, nonnull) NSArray<id<MTLBinding>> *bindings API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly) NSArray<MTLArgument *> * _Nonnull arguments API_DEPRECATED("No longer supported.", ios(8.0, 16.0), macos(10.11, 13.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface MTLComputePipelineDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *label;
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> computeFunction;
@property (readwrite, nonatomic) BOOL threadGroupSizeIsMultipleOfThreadExecutionWidth;
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerThreadgroup API_AVAILABLE(ios(12.0), macos(10.14));
@property (copy, nonatomic, nullable) MTLStageInputOutputDescriptor *stageInputDescriptor API_AVAILABLE(ios(10.0), macos(10.12));
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull buffers API_AVAILABLE(ios(11.0), macos(10.13));
@property (readwrite, nonatomic) BOOL supportIndirectCommandBuffers API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0));
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLDynamicLibrary>> *insertLibraries API_DEPRECATED("No longer supported.", ios(14.0, 15.0), macos(11.0, 12.0));
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLDynamicLibrary>> *preloadedLibraries API_AVAILABLE(ios(15.0), macos(12.0));
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(14.0), macos(11.0));
- (void)reset;
@property (copy, nonatomic, nullable) MTLLinkedFunctions *linkedFunctions API_AVAILABLE(ios(14.0), macos(11.0));
@property (readwrite, nonatomic) BOOL supportAddingBinaryFunctions API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@property (readwrite, nonatomic) NSUInteger maxCallStackDepth API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@property (readwrite, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
@property (readwrite, nonatomic) MTLSize requiredThreadsPerThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@property (readwrite, nonatomic) MTLForwardProgressUsage forwardProgressUsage API_AVAILABLE(ios(27.0), macos(27.0));
@property (readwrite, nonatomic) MTLContentionRelief contentionRelief API_AVAILABLE(ios(27.0), macos(27.0));
@property (readwrite, nonatomic) BOOL optimizeForPersistentKernel API_AVAILABLE(ios(27.0), macos(27.0));
@end

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLComputePipelineState <MTLAllocation, NSObject>
@property (readonly, nullable) NSString *label API_AVAILABLE(ios(11.0), macos(10.13));
@property (readonly, nullable) MTLComputePipelineReflection *reflection API_AVAILABLE(ios(26.0), macos(26.0));
- (nullable id<MTLFunctionHandle>)functionHandleWithName:(nonnull NSString *)name API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTLFunctionHandle>)functionHandleWithBinaryFunction:(nonnull id<MTL4BinaryFunction>)function API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithBinaryFunctions:(nonnull NSArray<id<MTL4BinaryFunction>> *)additionalBinaryFunctions error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly) NSUInteger maxTotalThreadsPerThreadgroup;
@property (readonly) NSUInteger threadExecutionWidth;
@property (readonly) NSUInteger staticThreadgroupMemoryLength API_AVAILABLE(ios(11.0), macos(10.13));
- (NSUInteger)imageblockMemoryLengthForDimensions:(MTLSize)imageblockDimensions API_AVAILABLE(ios(11.0), macos(11.0), macCatalyst(14.0), tvos(14.5));
@property (readonly) BOOL supportIndirectCommandBuffers API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0));
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
- (nullable id<MTLFunctionHandle>)functionHandleWithFunction:(nonnull id<MTLFunction>)function API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithAdditionalBinaryFunctions:(nonnull NSArray<id<MTLFunction>> *)functions error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (nullable id<MTLVisibleFunctionTable>)newVisibleFunctionTableWithDescriptor:(MTLVisibleFunctionTableDescriptor * _Nonnull)descriptor API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (nullable id<MTLIntersectionFunctionTable>)newIntersectionFunctionTableWithDescriptor:(MTLIntersectionFunctionTableDescriptor * _Nonnull)descriptor API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
@property (readonly, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
@property (readonly) MTLSize requiredThreadsPerThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
- (NSUInteger)recommendedPersistentThreadgroupsPerGridForThreadsPerThreadgroup:(MTLSize)threadsPerThreadgroup API_AVAILABLE(macos(27.0), ios(27.0));
@property (readonly) MTLForwardProgressUsage forwardProgressUsage API_AVAILABLE(ios(27.0), macos(27.0));
@end

#ifdef __cplusplus
}
#endif
