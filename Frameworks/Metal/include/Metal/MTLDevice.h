#pragma once
#include <os/availability.h>
#import <Availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLGPUAddress.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLPixelFormat.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLTensor.h>
#import <Metal/MTLLibrary.h>
#import <IOSurface/IOSurface.h>
#import <Metal/MTLCounters.h>
#import <Metal/MTL4Compiler.h>
#import <Metal/MTL4Counters.h>

@protocol MTL4BinaryFunction;
@protocol MTLCommandQueue;
@protocol MTLDevice;
@protocol MTLBuffer;
@protocol MTLDepthStencilState;
@protocol MTLFunction;
@protocol MTLLibrary;
@protocol MTLTexture;
@protocol MTLSamplerState;
@protocol MTLRenderPipelineState;
@protocol MTLComputePipelineState;
@protocol MTLHeap;
@protocol MTLFence;
@protocol MTLArgumentEncoder;
@protocol MTLRasterizationRateMap;
@class MTLRasterizationRateLayerDescriptor;
@class MTLRasterizationRateMapDescriptor;
@class MTLTileRenderPipelineDescriptor;
@class MTLTilePipelineColorAttachmentDescriptor;
@class MTLMeshRenderPipelineDescriptor;
@class MTLSamplerDescriptor;
@class MTLRenderPipelineColorAttachmentDescriptor;
@class MTLDepthStencilDescriptor;
@class MTLTextureDescriptor;
@class MTLCompileOptions;
@class MTLRenderPipelineDescriptor;
@class MTLRenderPassDescriptor;
@class MTLComputePassDescriptor;
@class MTLBlitPassDescriptor;
@class MTLRenderPipelineReflection;
@class MTLComputePipelineDescriptor;
@class MTLComputePipelineReflection;
@class MTLCommandQueueDescriptor;
@class MTLHeapDescriptor;
@class MTLIndirectCommandBufferDescriptor;
@protocol MTLIndirectRenderCommandEncoder;
@protocol MTLIndirectComputeCommandEncoder;
@protocol MTLIndirectCommandBuffer;
@class MTLSharedTextureHandle;
@protocol MTLEvent;
@protocol MTLSharedEvent;
@class MTLSharedEventHandle;
@protocol MTLDynamicLibrary;
@protocol MTLBinaryArchive;
@class MTLBinaryArchiveDescriptor;
@class MTLAccelerationStructureDescriptor;
@protocol MTLAccelerationStructure;
@protocol MTLFunctionHandle;
@protocol MTLVisibleFunctionTable;
@class MTLVisibleFunctionTableDescriptor;
@protocol MTLIntersectionFunctionTable;
@class MTLIntersectionFunctionTableDescriptor;
@class MTLStitchedLibraryDescriptor;
@protocol MTLLogState;
@class MTLLogStateDescriptor;
@class MTLResidencySetDescriptor;
@protocol MTLResidencySet;
@class MTL4CommandQueueDescriptor;
@protocol MTL4CommandQueue;
@protocol MTL4CommandBuffer;
@class MTL4CommandAllocatorDescriptor;
@protocol MTL4CommandAllocator;
@class MTL4ArgumentTableDescriptor;
@protocol MTL4ArgumentTable;
@class MTLResourceViewPoolDescriptor;
@protocol MTLTextureViewPool;
@class MTL4CompilerDescriptor;
@protocol MTL4Compiler;
@protocol MTL4Archive;
@protocol MTL4PipelineDataSetSerializer;
@class MTL4PipelineDataSetSerializerDescriptor;
@class MTL4CounterHeapDescriptor;
@protocol MTL4CounterHeap;
@protocol MTLIOFileHandle;
@protocol MTLIOCommandQueue;
@class MTLIOCommandQueueDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLIOCompressionMethod : NSInteger;
typedef enum MTLIOCompressionMethod MTLIOCompressionMethod;

enum MTLIOCompressionMethod : NSInteger {
    MTLIOCompressionMethodZlib = 0,
    MTLIOCompressionMethodLZFSE = 1,
    MTLIOCompressionMethodLZ4 = 2,
    MTLIOCompressionMethodLZMA = 3,
    MTLIOCompressionMethodLZBitmap = 4
};
__attribute__((visibility("default"))) extern id<MTLDevice> _Nullable MTLCreateSystemDefaultDevice(void) NS_RETURNS_RETAINED API_AVAILABLE(macos(10.11), ios(8.0));
__attribute__((visibility("default"))) extern NSArray<id<MTLDevice>> * _Nonnull MTLCopyAllDevices(void) NS_RETURNS_RETAINED API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(18.0));
typedef NSString *MTLDeviceNotificationName __attribute__((swift_wrapper(enum))) API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern const MTLDeviceNotificationName MTLDeviceWasAddedNotification API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern const MTLDeviceNotificationName MTLDeviceRemovalRequestedNotification API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern const MTLDeviceNotificationName MTLDeviceWasRemovedNotification API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
typedef void (^MTLDeviceNotificationHandler)(id<MTLDevice> _Nonnull __strong, MTLDeviceNotificationName _Nonnull) API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSArray<id<MTLDevice>> * _Nonnull MTLCopyAllDevicesWithObserver(id<NSObject> _Nullable * _Nonnull observer, MTLDeviceNotificationHandler _Nonnull handler) NS_RETURNS_RETAINED API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern void MTLRemoveDeviceObserver(id<NSObject> _Nonnull observer) API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
enum __attribute__((enum_extensibility(open))) MTLFeatureSet : NSUInteger;
typedef enum MTLFeatureSet MTLFeatureSet;

enum API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0), tvos(9.0, 16.0)) MTLFeatureSet : NSUInteger {
    MTLFeatureSet_iOS_GPUFamily1_v1 API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 0,
    MTLFeatureSet_iOS_GPUFamily2_v1 API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 1,
    MTLFeatureSet_iOS_GPUFamily1_v2 API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 2,
    MTLFeatureSet_iOS_GPUFamily2_v2 API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 3,
    MTLFeatureSet_iOS_GPUFamily3_v1 API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 4,
    MTLFeatureSet_iOS_GPUFamily1_v3 API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 5,
    MTLFeatureSet_iOS_GPUFamily2_v3 API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 6,
    MTLFeatureSet_iOS_GPUFamily3_v2 API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 7,
    MTLFeatureSet_iOS_GPUFamily1_v4 API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 8,
    MTLFeatureSet_iOS_GPUFamily2_v4 API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 9,
    MTLFeatureSet_iOS_GPUFamily3_v3 API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 10,
    MTLFeatureSet_iOS_GPUFamily4_v1 API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 11,
    MTLFeatureSet_iOS_GPUFamily1_v5 API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 12,
    MTLFeatureSet_iOS_GPUFamily2_v5 API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 13,
    MTLFeatureSet_iOS_GPUFamily3_v4 API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 14,
    MTLFeatureSet_iOS_GPUFamily4_v2 API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 15,
    MTLFeatureSet_iOS_GPUFamily5_v1 API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 16,
    MTLFeatureSet_macOS_GPUFamily1_v1 API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, macCatalyst) = 10000,
    MTLFeatureSet_OSX_GPUFamily1_v1 API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios) = MTLFeatureSet_macOS_GPUFamily1_v1,
    MTLFeatureSet_macOS_GPUFamily1_v2 API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios, macCatalyst) = 10001,
    MTLFeatureSet_OSX_GPUFamily1_v2 API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios) = MTLFeatureSet_macOS_GPUFamily1_v2,
    MTLFeatureSet_macOS_ReadWriteTextureTier2 API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios) = 10002,
    MTLFeatureSet_OSX_ReadWriteTextureTier2 API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios) = MTLFeatureSet_macOS_ReadWriteTextureTier2,
    MTLFeatureSet_macOS_GPUFamily1_v3 API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, macCatalyst) = 10003,
    MTLFeatureSet_macOS_GPUFamily1_v4 API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst) = 10004,
    MTLFeatureSet_macOS_GPUFamily2_v1 API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst) = 10005,
    MTLFeatureSet_tvOS_GPUFamily1_v1 API_AVAILABLE(tvos(9.0)) API_UNAVAILABLE(macos, ios) = 30000,
    MTLFeatureSet_TVOS_GPUFamily1_v1 API_AVAILABLE(tvos(9.0)) API_UNAVAILABLE(macos, ios) = MTLFeatureSet_tvOS_GPUFamily1_v1,
    MTLFeatureSet_tvOS_GPUFamily1_v2 API_AVAILABLE(tvos(10.0)) API_UNAVAILABLE(macos, ios) = 30001,
    MTLFeatureSet_tvOS_GPUFamily1_v3 API_AVAILABLE(tvos(11.0)) API_UNAVAILABLE(macos, ios) = 30002,
    MTLFeatureSet_tvOS_GPUFamily2_v1 API_AVAILABLE(tvos(11.0)) API_UNAVAILABLE(macos, ios) = 30003,
    MTLFeatureSet_tvOS_GPUFamily1_v4 API_AVAILABLE(tvos(12.0)) API_UNAVAILABLE(macos, ios) = 30004,
    MTLFeatureSet_tvOS_GPUFamily2_v2 API_AVAILABLE(tvos(12.0)) API_UNAVAILABLE(macos, ios) = 30005
};
enum __attribute__((enum_extensibility(open))) MTLGPUFamily : NSInteger;
typedef enum MTLGPUFamily MTLGPUFamily;

enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLGPUFamily : NSInteger {
    MTLGPUFamilyApple1 = 1001,
    MTLGPUFamilyApple2 = 1002,
    MTLGPUFamilyApple3 = 1003,
    MTLGPUFamilyApple4 = 1004,
    MTLGPUFamilyApple5 = 1005,
    MTLGPUFamilyApple6 = 1006,
    MTLGPUFamilyApple7 = 1007,
    MTLGPUFamilyApple8 = 1008,
    MTLGPUFamilyApple9 = 1009,
    MTLGPUFamilyApple10 = 1010,
    MTLGPUFamilyApple11 = 1011,
    MTLGPUFamilyMac1 API_DEPRECATED("No longer supported.", macos(10.15, 13.0), ios(13.0, 16.0)) = 2001,
    MTLGPUFamilyMac2 API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(13.0, 27.0)) = 2002,
    MTLGPUFamilyCommon1 API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(13.0, 27.0)) = 3001,
    MTLGPUFamilyCommon2 API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(13.0, 27.0)) = 3002,
    MTLGPUFamilyCommon3 API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(13.0, 27.0)) = 3003,
    MTLGPUFamilyMacCatalyst1 API_DEPRECATED("No longer supported.", macos(10.15, 13.0), ios(13.0, 16.0)) = 4001,
    MTLGPUFamilyMacCatalyst2 API_DEPRECATED("No longer supported.", macos(10.15, 13.0), ios(13.0, 16.0)) = 4002,
    MTLGPUFamilyMetal3 API_AVAILABLE(macos(13.0), ios(16.0)) = 5001,
    MTLGPUFamilyMetal4 API_AVAILABLE(macos(26.0), ios(26.0)) = 5002
};
enum __attribute__((enum_extensibility(open))) MTLDeviceLocation : NSUInteger;
typedef enum MTLDeviceLocation MTLDeviceLocation;

enum API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios) MTLDeviceLocation : NSUInteger {
    MTLDeviceLocationBuiltIn = 0,
    MTLDeviceLocationSlot = 1,
    MTLDeviceLocationExternal = 2,
    MTLDeviceLocationUnspecified = (9223372036854775807L * 2UL + 1UL)
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLPipelineOption : NSUInteger;
typedef enum MTLPipelineOption MTLPipelineOption;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLPipelineOption : NSUInteger {
    MTLPipelineOptionNone = 0,
    MTLPipelineOptionArgumentInfo API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0)) = 1 << 0,
    MTLPipelineOptionBindingInfo = 1 << 0,
    MTLPipelineOptionBufferTypeInfo = 1 << 1,
    MTLPipelineOptionFailOnBinaryArchiveMiss API_AVAILABLE(macos(11.0), ios(14.0)) = 1 << 2
};
enum __attribute__((enum_extensibility(open))) MTLReadWriteTextureTier : NSUInteger;
typedef enum MTLReadWriteTextureTier MTLReadWriteTextureTier;

enum API_AVAILABLE(macos(10.13), ios(11.0)) MTLReadWriteTextureTier : NSUInteger {
    MTLReadWriteTextureTierNone = 0,
    MTLReadWriteTextureTier1 = 1,
    MTLReadWriteTextureTier2 = 2
};
enum __attribute__((enum_extensibility(open))) MTLArgumentBuffersTier : NSUInteger;
typedef enum MTLArgumentBuffersTier MTLArgumentBuffersTier;

enum API_AVAILABLE(macos(10.13), ios(11.0)) MTLArgumentBuffersTier : NSUInteger {
    MTLArgumentBuffersTier1 = 0,
    MTLArgumentBuffersTier2 = 1
};
enum __attribute__((enum_extensibility(open))) MTLSparseTextureRegionAlignmentMode : NSUInteger;
typedef enum MTLSparseTextureRegionAlignmentMode MTLSparseTextureRegionAlignmentMode;

enum API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) MTLSparseTextureRegionAlignmentMode : NSUInteger {
    MTLSparseTextureRegionAlignmentModeOutward = 0,
    MTLSparseTextureRegionAlignmentModeInward = 1
};

typedef struct {
    NSUInteger accelerationStructureSize;
    NSUInteger buildScratchBufferSize;
    NSUInteger refitScratchBufferSize;
} MTLAccelerationStructureSizes;
enum __attribute__((enum_extensibility(open))) MTLCounterSamplingPoint : NSUInteger;
typedef enum MTLCounterSamplingPoint MTLCounterSamplingPoint;

enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLCounterSamplingPoint : NSUInteger {
    MTLCounterSamplingPointAtStageBoundary,
    MTLCounterSamplingPointAtDrawBoundary,
    MTLCounterSamplingPointAtDispatchBoundary,
    MTLCounterSamplingPointAtTileDispatchBoundary,
    MTLCounterSamplingPointAtBlitBoundary
};
enum __attribute__((enum_extensibility(open))) MTLDeviceError : NSInteger;
typedef enum MTLDeviceError MTLDeviceError;

enum API_AVAILABLE(macos(26.4), ios(26.4)) MTLDeviceError : NSInteger {
    MTLDeviceErrorNone = 0,
    MTLDeviceErrorNotSupported = 1
};
API_AVAILABLE(macos(26.4), ios(26.4)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLDeviceErrorDomain;

typedef struct {
    NSUInteger size;
    NSUInteger align;
} MTLSizeAndAlign;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLArgumentDescriptor : NSObject <NSCopying>
+ (nonnull MTLArgumentDescriptor *)argumentDescriptor;
@property (nonatomic) MTLDataType dataType;
@property (nonatomic) NSUInteger index;
@property (nonatomic) NSUInteger arrayLength;
@property (nonatomic) MTLBindingAccess access;
@property (nonatomic) MTLTextureType textureType;
@property (nonatomic) NSUInteger constantBlockAlignment;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0))
@interface MTLArchitecture : NSObject <NSCopying>
@property (readonly, nonnull) NSString *name;
@end

typedef uint64_t MTLTimestamp;

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLDevice <NSObject>
@property (readonly, nonnull) NSString *name;
@property (readonly) uint64_t registryID API_AVAILABLE(ios(11.0), macos(10.13));
@property (readonly, nonnull) MTLArchitecture *architecture API_AVAILABLE(ios(17.0), macos(14.0));
@property (readonly) MTLSize maxThreadsPerThreadgroup API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, getter=isLowPower) BOOL lowPower API_DEPRECATED("No longer supported.", macCatalyst(13.0, 27.0), macos(10.11, 27.0)) API_UNAVAILABLE(ios);
@property (readonly, getter=isHeadless) BOOL headless API_DEPRECATED("No longer supported.", macCatalyst(13.0, 27.0), macos(10.11, 27.0)) API_UNAVAILABLE(ios);
@property (readonly, getter=isRemovable) BOOL removable API_DEPRECATED("No longer supported.", macCatalyst(13.0, 27.0), macos(10.13, 27.0)) API_UNAVAILABLE(ios);
@property (readonly) BOOL hasUnifiedMemory API_AVAILABLE(ios(13.0), macos(10.15));
@property (readonly) uint64_t recommendedMaxWorkingSetSize API_AVAILABLE(ios(16.0), macCatalyst(13.0), macos(10.12));
@property (readonly) MTLDeviceLocation location API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
@property (readonly) NSUInteger locationNumber API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
@property (readonly) uint64_t maxTransferRate API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
@property (readonly, getter=isDepth24Stencil8PixelFormatSupported) BOOL depth24Stencil8PixelFormatSupported API_DEPRECATED("No longer supported.", macCatalyst(13.0, 27.0), macos(10.11, 27.0)) API_UNAVAILABLE(ios);
@property (readonly) MTLReadWriteTextureTier readWriteTextureSupport API_AVAILABLE(ios(11.0), macos(10.13));
@property (readonly) MTLArgumentBuffersTier argumentBuffersSupport API_AVAILABLE(ios(11.0), macos(10.13));
@property (readonly, getter=areRasterOrderGroupsSupported) BOOL rasterOrderGroupsSupported API_AVAILABLE(ios(11.0), macos(10.13));
@property (readonly) BOOL supports32BitFloatFiltering API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@property (readonly) BOOL supports32BitMSAA API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@property (readonly) BOOL supportsQueryTextureLOD API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@property (readonly) BOOL supportsBCTextureCompression API_AVAILABLE(ios(16.4), macos(11.0));
@property (readonly) BOOL supportsPullModelInterpolation API_AVAILABLE(ios(14.0), macos(11.0));
@property (readonly, getter=areBarycentricCoordsSupported) BOOL barycentricCoordsSupported API_DEPRECATED("No longer supported.", ios(14.0, 16.0), macos(10.15, 13.0)) API_UNAVAILABLE(tvos);
@property (readonly) BOOL supportsShaderBarycentricCoordinates API_AVAILABLE(ios(14.0), macos(10.15), tvos(16.0));
@property (readonly) NSUInteger currentAllocatedSize API_AVAILABLE(ios(11.0), macos(10.13));
- (nullable id<MTLLogState>)newLogStateWithDescriptor:(MTLLogStateDescriptor * _Nonnull)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0));
- (nullable id<MTLCommandQueue>)newCommandQueue;
- (nullable id<MTLCommandQueue>)newCommandQueueWithMaxCommandBufferCount:(NSUInteger)maxCommandBufferCount;
- (nullable id<MTLCommandQueue>)newCommandQueueWithDescriptor:(nonnull MTLCommandQueueDescriptor *)descriptor API_AVAILABLE(macos(15.0), ios(18.0));
- (MTLSizeAndAlign)heapTextureSizeAndAlignWithDescriptor:(nonnull MTLTextureDescriptor *)desc API_AVAILABLE(macos(10.13), ios(10.0));
- (MTLSizeAndAlign)heapBufferSizeAndAlignWithLength:(NSUInteger)length options:(MTLResourceOptions)options API_AVAILABLE(macos(10.13), ios(10.0));
- (nullable id<MTLHeap>)newHeapWithDescriptor:(nonnull MTLHeapDescriptor *)descriptor API_AVAILABLE(macos(10.13), ios(10.0));
- (nullable id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options;
- (nullable id<MTLBuffer>)newBufferWithBytes:(nonnull const void *)pointer length:(NSUInteger)length options:(MTLResourceOptions)options;
- (nullable id<MTLBuffer>)newBufferWithBytesNoCopy:(nonnull void *)pointer length:(NSUInteger)length options:(MTLResourceOptions)options deallocator:(void (^ _Nullable)(void * _Nonnull, NSUInteger))deallocator;
- (nullable id<MTLDepthStencilState>)newDepthStencilStateWithDescriptor:(nonnull MTLDepthStencilDescriptor *)descriptor;
- (nullable id<MTLTexture>)newTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor;
- (nullable id<MTLTexture>)newTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor iosurface:(nonnull IOSurfaceRef)iosurface plane:(NSUInteger)plane API_AVAILABLE(macos(10.11), ios(11.0));
- (nullable id<MTLTexture>)newSharedTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor API_AVAILABLE(macos(10.14), ios(13.0));
- (nullable id<MTLTexture>)newSharedTextureWithHandle:(nonnull MTLSharedTextureHandle *)sharedHandle API_AVAILABLE(macos(10.14), ios(13.0));
- (nullable id<MTLSamplerState>)newSamplerStateWithDescriptor:(nonnull MTLSamplerDescriptor *)descriptor;
- (nullable id<MTLLibrary>)newDefaultLibrary;
- (nullable id<MTLLibrary>)newDefaultLibraryWithBundle:(nonnull NSBundle *)bundle error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12), ios(10.0));
- (nullable id<MTLLibrary>)newLibraryWithFile:(nonnull NSString *)filepath error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0));
- (nullable id<MTLLibrary>)newLibraryWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13), ios(11.0));
- (nullable id<MTLLibrary>)newLibraryWithData:(nonnull dispatch_data_t)data error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLLibrary>)newLibraryWithSource:(nonnull NSString *)source options:(nullable MTLCompileOptions *)options error:(NSError * _Nullable * _Nullable)error;
- (void)newLibraryWithSource:(nonnull NSString *)source options:(nullable MTLCompileOptions *)options completionHandler:(nonnull MTLNewLibraryCompletionHandler)completionHandler;
- (nullable id<MTLLibrary>)newLibraryWithStitchedDescriptor:(nonnull MTLStitchedLibraryDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0));
- (void)newLibraryWithStitchedDescriptor:(nonnull MTLStitchedLibraryDescriptor *)descriptor completionHandler:(nonnull MTLNewLibraryCompletionHandler)completionHandler API_AVAILABLE(macos(12.0), ios(15.0));
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(nonnull MTLRenderPipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(nonnull MTLRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options reflection:(MTLAutoreleasedRenderPipelineReflection * _Nullable)reflection error:(NSError * _Nullable * _Nullable)error;
- (void)newRenderPipelineStateWithDescriptor:(nonnull MTLRenderPipelineDescriptor *)descriptor completionHandler:(nonnull MTLNewRenderPipelineStateCompletionHandler)completionHandler;
- (void)newRenderPipelineStateWithDescriptor:(nonnull MTLRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(nonnull MTLNewRenderPipelineStateWithReflectionCompletionHandler)completionHandler;
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithFunction:(nonnull id<MTLFunction>)computeFunction error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithFunction:(nonnull id<MTLFunction>)computeFunction options:(MTLPipelineOption)options reflection:(MTLAutoreleasedComputePipelineReflection * _Nullable)reflection error:(NSError * _Nullable * _Nullable)error;
- (void)newComputePipelineStateWithFunction:(nonnull id<MTLFunction>)computeFunction completionHandler:(nonnull MTLNewComputePipelineStateCompletionHandler)completionHandler;
- (void)newComputePipelineStateWithFunction:(nonnull id<MTLFunction>)computeFunction options:(MTLPipelineOption)options completionHandler:(nonnull MTLNewComputePipelineStateWithReflectionCompletionHandler)completionHandler;
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithDescriptor:(nonnull MTLComputePipelineDescriptor *)descriptor options:(MTLPipelineOption)options reflection:(MTLAutoreleasedComputePipelineReflection * _Nullable)reflection error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.11), ios(9.0));
- (void)newComputePipelineStateWithDescriptor:(nonnull MTLComputePipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(nonnull MTLNewComputePipelineStateWithReflectionCompletionHandler)completionHandler API_AVAILABLE(macos(10.11), ios(9.0));
- (nullable id<MTLFence>)newFence API_AVAILABLE(macos(10.13), ios(10.0));
- (BOOL)supportsFeatureSet:(MTLFeatureSet)featureSet API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0), tvos(9.0, 16.0));
- (BOOL)supportsFamily:(MTLGPUFamily)gpuFamily API_AVAILABLE(macos(10.15), ios(13.0));
- (BOOL)supportsTextureSampleCount:(NSUInteger)sampleCount API_AVAILABLE(macos(10.11), ios(9.0));
- (NSUInteger)minimumLinearTextureAlignmentForPixelFormat:(MTLPixelFormat)format API_AVAILABLE(macos(10.13), ios(11.0));
- (NSUInteger)minimumTextureBufferAlignmentForPixelFormat:(MTLPixelFormat)format API_AVAILABLE(macos(10.14), ios(12.0));
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithTileDescriptor:(nonnull MTLTileRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options reflection:(MTLAutoreleasedRenderPipelineReflection * _Nullable)reflection error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)newRenderPipelineStateWithTileDescriptor:(nonnull MTLTileRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(nonnull MTLNewRenderPipelineStateWithReflectionCompletionHandler)completionHandler API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithMeshDescriptor:(nonnull MTLMeshRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options reflection:(MTLAutoreleasedRenderPipelineReflection * _Nullable)reflection error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.0));
- (void)newRenderPipelineStateWithMeshDescriptor:(nonnull MTLMeshRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(nonnull MTLNewRenderPipelineStateWithReflectionCompletionHandler)completionHandler API_AVAILABLE(macos(13.0), ios(16.0));
@property (readonly) NSUInteger maxThreadgroupMemoryLength API_AVAILABLE(ios(11.0), macos(10.13));
@property (readonly) NSUInteger maxArgumentBufferSamplerCount API_AVAILABLE(ios(12.0), macos(10.14));
@property (readonly, getter=areProgrammableSamplePositionsSupported) BOOL programmableSamplePositionsSupported API_AVAILABLE(ios(11.0), macos(10.13));
- (void)getDefaultSamplePositions:(nonnull MTLSamplePosition *)positions count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(11.0));
- (nullable id<MTLArgumentEncoder>)newArgumentEncoderWithArguments:(nonnull NSArray<MTLArgumentDescriptor *> *)arguments API_AVAILABLE(macos(10.13), ios(11.0));
- (BOOL)supportsRasterizationRateMapWithLayerCount:(NSUInteger)layerCount API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0));
- (nullable id<MTLRasterizationRateMap>)newRasterizationRateMapWithDescriptor:(nonnull MTLRasterizationRateMapDescriptor *)descriptor API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0));
- (nullable id<MTLIndirectCommandBuffer>)newIndirectCommandBufferWithDescriptor:(nonnull MTLIndirectCommandBufferDescriptor *)descriptor maxCommandCount:(NSUInteger)maxCount options:(MTLResourceOptions)options API_AVAILABLE(macos(10.14), ios(12.0));
- (nullable id<MTLEvent>)newEvent API_AVAILABLE(macos(10.14), ios(12.0));
- (nullable id<MTLSharedEvent>)newSharedEvent API_AVAILABLE(macos(10.14), ios(12.0));
- (nullable id<MTLSharedEvent>)newSharedEventWithHandle:(nonnull MTLSharedEventHandle *)sharedEventHandle API_AVAILABLE(macos(10.14), ios(12.0));
@property (readonly) uint64_t peerGroupID API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
@property (readonly) uint32_t peerIndex API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
@property (readonly) uint32_t peerCount API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
- (nullable id<MTLIOFileHandle>)newIOHandleWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(13.0, 14.0), ios(16.0, 17.0));
- (nullable id<MTLIOCommandQueue>)newIOCommandQueueWithDescriptor:(nonnull MTLIOCommandQueueDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.0));
- (nullable id<MTLIOFileHandle>)newIOHandleWithURL:(nonnull NSURL *)url compressionMethod:(MTLIOCompressionMethod)compressionMethod error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(13.0, 14.0), ios(16.0, 17.0));
- (nullable id<MTLIOFileHandle>)newIOFileHandleWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0));
- (nullable id<MTLIOFileHandle>)newIOFileHandleWithURL:(nonnull NSURL *)url compressionMethod:(MTLIOCompressionMethod)compressionMethod error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0));
- (MTLSize)sparseTileSizeWithTextureType:(MTLTextureType)textureType pixelFormat:(MTLPixelFormat)pixelFormat sampleCount:(NSUInteger)sampleCount API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
@property (readonly) NSUInteger sparseTileSizeInBytes API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0), tvos(16.0));
@optional
- (void)convertSparsePixelRegions:(const MTLRegion * _Nonnull)pixelRegions toTileRegions:(MTLRegion * _Nonnull)tileRegions withTileSize:(MTLSize)tileSize alignmentMode:(MTLSparseTextureRegionAlignmentMode)mode numRegions:(NSUInteger)numRegions API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
- (void)convertSparseTileRegions:(const MTLRegion * _Nonnull)tileRegions toPixelRegions:(MTLRegion * _Nonnull)pixelRegions withTileSize:(MTLSize)tileSize numRegions:(NSUInteger)numRegions API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
@required
- (NSUInteger)sparseTileSizeInBytesForSparsePageSize:(MTLSparsePageSize)sparsePageSize API_AVAILABLE(macos(13.0), ios(16.0));
- (MTLSize)sparseTileSizeWithTextureType:(MTLTextureType)textureType pixelFormat:(MTLPixelFormat)pixelFormat sampleCount:(NSUInteger)sampleCount sparsePageSize:(MTLSparsePageSize)sparsePageSize API_AVAILABLE(macos(13.0), ios(16.0));
@property (readonly) NSUInteger maxBufferLength API_AVAILABLE(ios(12.0), macos(10.14));
@property (readonly, nullable) NSArray<id<MTLCounterSet>> *counterSets API_AVAILABLE(ios(14.0), macos(10.15));
- (nullable id<MTLCounterSampleBuffer>)newCounterSampleBufferWithDescriptor:(nonnull MTLCounterSampleBufferDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(14.0));
- (void)sampleTimestamps:(nonnull MTLTimestamp *)cpuTimestamp gpuTimestamp:(nonnull MTLTimestamp *)gpuTimestamp API_AVAILABLE(macos(10.15), ios(14.0));
- (nonnull id<MTLArgumentEncoder>)newArgumentEncoderWithBufferBinding:(nonnull id<MTLBufferBinding>)bufferBinding API_AVAILABLE(macos(13.0), ios(16.0));
- (BOOL)supportsCounterSampling:(MTLCounterSamplingPoint)samplingPoint API_AVAILABLE(macos(11.0), ios(14.0));
- (BOOL)supportsVertexAmplificationCount:(NSUInteger)count API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0));
@property (readonly) BOOL supportsDynamicLibraries API_AVAILABLE(ios(14.0), macos(11.0));
@property (readonly) BOOL supportsRenderDynamicLibraries API_AVAILABLE(ios(15.0), macos(12.0));
- (nullable id<MTLDynamicLibrary>)newDynamicLibrary:(nonnull id<MTLLibrary>)library error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0));
- (nullable id<MTLDynamicLibrary>)newDynamicLibraryWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0));
- (nullable id<MTLBinaryArchive>)newBinaryArchiveWithDescriptor:(nonnull MTLBinaryArchiveDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0));
@property (readonly) BOOL supportsPlacementSparse API_AVAILABLE(ios(26.4), macos(26.4));
@property (readonly) BOOL supportsRaytracing API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
- (MTLAccelerationStructureSizes)accelerationStructureSizesWithDescriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithSize:(NSUInteger)size API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithDescriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (MTLSizeAndAlign)heapAccelerationStructureSizeAndAlignWithSize:(NSUInteger)size API_AVAILABLE(macos(13.0), ios(16.0));
- (MTLSizeAndAlign)heapAccelerationStructureSizeAndAlignWithDescriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor API_AVAILABLE(macos(13.0), ios(16.0));
@property (readonly) BOOL supportsFunctionPointers API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@property (readonly) BOOL supportsFunctionPointersFromRender API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (readonly) BOOL supportsRaytracingFromRender API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (readonly) BOOL supportsPrimitiveMotionBlur API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@property (atomic) BOOL shouldMaximizeConcurrentCompilation API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios);
@property (readonly) NSUInteger maximumConcurrentCompilationTaskCount API_AVAILABLE(ios(26.0), macos(13.3));
- (nullable id<MTLResidencySet>)newResidencySetWithDescriptor:(nonnull MTLResidencySetDescriptor *)desc error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0));
- (MTLSizeAndAlign)tensorSizeAndAlignWithDescriptor:(nonnull MTLTensorDescriptor *)descriptor API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTLTensor>)newTensorWithDescriptor:(nonnull MTLTensorDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTLTensor>)newTensorWithDescriptor:(nonnull MTLTensorDescriptor *)descriptor attachments:(nonnull MTLTensorBufferAttachments *)attachments error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(27.0), ios(27.0));
- (nullable id<MTLFunctionHandle>)functionHandleWithFunction:(nonnull id<MTLFunction>)function API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTL4CommandAllocator>)newCommandAllocator API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTL4CommandAllocator>)newCommandAllocatorWithDescriptor:(nonnull MTL4CommandAllocatorDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTL4CommandQueue>)newMTL4CommandQueue API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTL4CommandQueue>)newMTL4CommandQueueWithDescriptor:(nonnull MTL4CommandQueueDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTL4CommandBuffer>)newCommandBuffer API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTL4ArgumentTable>)newArgumentTableWithDescriptor:(nonnull MTL4ArgumentTableDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTLTextureViewPool>)newTextureViewPoolWithDescriptor:(nonnull MTLResourceViewPoolDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTL4Compiler>)newCompilerWithDescriptor:(nonnull MTL4CompilerDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTL4Archive>)newArchiveWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (nonnull id<MTL4PipelineDataSetSerializer>)newPipelineDataSetSerializerWithDescriptor:(nonnull MTL4PipelineDataSetSerializerDescriptor *)descriptor API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options placementSparsePageSize:(MTLSparsePageSize)placementSparsePageSize API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTL4CounterHeap>)newCounterHeapWithDescriptor:(nonnull MTL4CounterHeapDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (NSUInteger)sizeOfCounterHeapEntry:(MTL4CounterHeapType)type API_AVAILABLE(macos(26.0), ios(26.0));
- (uint64_t)queryTimestampFrequency API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTLFunctionHandle>)functionHandleWithBinaryFunction:(nonnull id<MTL4BinaryFunction>)function API_AVAILABLE(macos(26.0), ios(26.0));
@end

#ifdef __cplusplus
}
#endif
