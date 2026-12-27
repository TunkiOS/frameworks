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
#import <IOSurface/IOSurfaceRef.h>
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

/// How a file is compressed.
enum MTLIOCompressionMethod : NSInteger {
    /// Zlib.
    MTLIOCompressionMethodZlib = 0,
    /// LZFSE.
    MTLIOCompressionMethodLZFSE = 1,
    /// LZ4.
    MTLIOCompressionMethodLZ4 = 2,
    /// LZMA.
    MTLIOCompressionMethodLZMA = 3,
    /// LZ bitmap.
    MTLIOCompressionMethodLZBitmap = 4
};
/// The GPU to use, or nil.
__attribute__((visibility("default"))) extern id<MTLDevice> _Nullable MTLCreateSystemDefaultDevice(void) NS_RETURNS_RETAINED API_AVAILABLE(macos(10.11), ios(8.0));
/// All GPUs.
__attribute__((visibility("default"))) extern NSArray<id<MTLDevice>> * _Nonnull MTLCopyAllDevices(void) NS_RETURNS_RETAINED API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(18.0));
/// Names what has happened to a device.
typedef NSString *MTLDeviceNotificationName __attribute__((swift_wrapper(enum))) API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
/// A device has come.
__attribute__((visibility("default"))) extern const MTLDeviceNotificationName MTLDeviceWasAddedNotification API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
/// The user wants to take a device away.
__attribute__((visibility("default"))) extern const MTLDeviceNotificationName MTLDeviceRemovalRequestedNotification API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
/// A device is gone.
__attribute__((visibility("default"))) extern const MTLDeviceNotificationName MTLDeviceWasRemovedNotification API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
/// A block to call: device notification.
typedef void (NS_SWIFT_SENDABLE ^MTLDeviceNotificationHandler)(id<MTLDevice> _Nonnull __strong, MTLDeviceNotificationName _Nonnull) API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
/// All GPUs, and has a block called when that changes.
__attribute__((visibility("default"))) extern NSArray<id<MTLDevice>> * _Nonnull MTLCopyAllDevicesWithObserver(id<NSObject> _Nullable * _Nonnull observer, MTLDeviceNotificationHandler _Nonnull handler) NS_RETURNS_RETAINED API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
/// Stops calling such a block.
__attribute__((visibility("default"))) extern void MTLRemoveDeviceObserver(id<NSObject> _Nonnull observer) API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios);
enum __attribute__((enum_extensibility(open))) MTLFeatureSet : NSUInteger;
typedef enum MTLFeatureSet MTLFeatureSet;

/// What a device can do, the older way.
enum API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0), tvos(9.0, 16.0)) MTLFeatureSet : NSUInteger {
    /// The set iOS_GPUFamily1_v1.
    MTLFeatureSet_iOS_GPUFamily1_v1 API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 0,
    /// The set iOS_GPUFamily2_v1.
    MTLFeatureSet_iOS_GPUFamily2_v1 API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 1,
    /// The set iOS_GPUFamily1_v2.
    MTLFeatureSet_iOS_GPUFamily1_v2 API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 2,
    /// The set iOS_GPUFamily2_v2.
    MTLFeatureSet_iOS_GPUFamily2_v2 API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 3,
    /// The set iOS_GPUFamily3_v1.
    MTLFeatureSet_iOS_GPUFamily3_v1 API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 4,
    /// The set iOS_GPUFamily1_v3.
    MTLFeatureSet_iOS_GPUFamily1_v3 API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 5,
    /// The set iOS_GPUFamily2_v3.
    MTLFeatureSet_iOS_GPUFamily2_v3 API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 6,
    /// The set iOS_GPUFamily3_v2.
    MTLFeatureSet_iOS_GPUFamily3_v2 API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 7,
    /// The set iOS_GPUFamily1_v4.
    MTLFeatureSet_iOS_GPUFamily1_v4 API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 8,
    /// The set iOS_GPUFamily2_v4.
    MTLFeatureSet_iOS_GPUFamily2_v4 API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 9,
    /// The set iOS_GPUFamily3_v3.
    MTLFeatureSet_iOS_GPUFamily3_v3 API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 10,
    /// The set iOS_GPUFamily4_v1.
    MTLFeatureSet_iOS_GPUFamily4_v1 API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 11,
    /// The set iOS_GPUFamily1_v5.
    MTLFeatureSet_iOS_GPUFamily1_v5 API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 12,
    /// The set iOS_GPUFamily2_v5.
    MTLFeatureSet_iOS_GPUFamily2_v5 API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 13,
    /// The set iOS_GPUFamily3_v4.
    MTLFeatureSet_iOS_GPUFamily3_v4 API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 14,
    /// The set iOS_GPUFamily4_v2.
    MTLFeatureSet_iOS_GPUFamily4_v2 API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 15,
    /// The set iOS_GPUFamily5_v1.
    MTLFeatureSet_iOS_GPUFamily5_v1 API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) = 16,
    /// The set macOS_GPUFamily1_v1.
    MTLFeatureSet_macOS_GPUFamily1_v1 API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, macCatalyst) = 10000,
    /// The set OSX_GPUFamily1_v1.
    MTLFeatureSet_OSX_GPUFamily1_v1 API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios) = MTLFeatureSet_macOS_GPUFamily1_v1,
    /// The set macOS_GPUFamily1_v2.
    MTLFeatureSet_macOS_GPUFamily1_v2 API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios, macCatalyst) = 10001,
    /// The set OSX_GPUFamily1_v2.
    MTLFeatureSet_OSX_GPUFamily1_v2 API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios) = MTLFeatureSet_macOS_GPUFamily1_v2,
    /// The set macOS_ReadWriteTextureTier2.
    MTLFeatureSet_macOS_ReadWriteTextureTier2 API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios) = 10002,
    /// The set OSX_ReadWriteTextureTier2.
    MTLFeatureSet_OSX_ReadWriteTextureTier2 API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios) = MTLFeatureSet_macOS_ReadWriteTextureTier2,
    /// The set macOS_GPUFamily1_v3.
    MTLFeatureSet_macOS_GPUFamily1_v3 API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, macCatalyst) = 10003,
    /// The set macOS_GPUFamily1_v4.
    MTLFeatureSet_macOS_GPUFamily1_v4 API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst) = 10004,
    /// The set macOS_GPUFamily2_v1.
    MTLFeatureSet_macOS_GPUFamily2_v1 API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst) = 10005,
    /// The set tvOS_GPUFamily1_v1.
    MTLFeatureSet_tvOS_GPUFamily1_v1 API_AVAILABLE(tvos(9.0)) API_UNAVAILABLE(macos, ios) = 30000,
    /// The set TVOS_GPUFamily1_v1.
    MTLFeatureSet_TVOS_GPUFamily1_v1 API_AVAILABLE(tvos(9.0)) API_UNAVAILABLE(macos, ios) = MTLFeatureSet_tvOS_GPUFamily1_v1,
    /// The set tvOS_GPUFamily1_v2.
    MTLFeatureSet_tvOS_GPUFamily1_v2 API_AVAILABLE(tvos(10.0)) API_UNAVAILABLE(macos, ios) = 30001,
    /// The set tvOS_GPUFamily1_v3.
    MTLFeatureSet_tvOS_GPUFamily1_v3 API_AVAILABLE(tvos(11.0)) API_UNAVAILABLE(macos, ios) = 30002,
    /// The set tvOS_GPUFamily2_v1.
    MTLFeatureSet_tvOS_GPUFamily2_v1 API_AVAILABLE(tvos(11.0)) API_UNAVAILABLE(macos, ios) = 30003,
    /// The set tvOS_GPUFamily1_v4.
    MTLFeatureSet_tvOS_GPUFamily1_v4 API_AVAILABLE(tvos(12.0)) API_UNAVAILABLE(macos, ios) = 30004,
    /// The set tvOS_GPUFamily2_v2.
    MTLFeatureSet_tvOS_GPUFamily2_v2 API_AVAILABLE(tvos(12.0)) API_UNAVAILABLE(macos, ios) = 30005
};
enum __attribute__((enum_extensibility(open))) MTLGPUFamily : NSInteger;
typedef enum MTLGPUFamily MTLGPUFamily;

/// What a device can do.
enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLGPUFamily : NSInteger {
    /// The family Apple, number 1.
    MTLGPUFamilyApple1 = 1001,
    /// The family Apple, number 2.
    MTLGPUFamilyApple2 = 1002,
    /// The family Apple, number 3.
    MTLGPUFamilyApple3 = 1003,
    /// The family Apple, number 4.
    MTLGPUFamilyApple4 = 1004,
    /// The family Apple, number 5.
    MTLGPUFamilyApple5 = 1005,
    /// The family Apple, number 6.
    MTLGPUFamilyApple6 = 1006,
    /// The family Apple, number 7.
    MTLGPUFamilyApple7 = 1007,
    /// The family Apple, number 8.
    MTLGPUFamilyApple8 = 1008,
    /// The family Apple, number 9.
    MTLGPUFamilyApple9 = 1009,
    /// The family Apple, number 10.
    MTLGPUFamilyApple10 = 1010,
    /// The family Apple, number 11.
    MTLGPUFamilyApple11 = 1011,
    /// The family Mac, number 1.
    MTLGPUFamilyMac1 API_DEPRECATED("No longer supported.", macos(10.15, 13.0), ios(13.0, 16.0)) = 2001,
    /// The family Mac, number 2.
    MTLGPUFamilyMac2 API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(13.0, 27.0)) = 2002,
    /// The family Common, number 1.
    MTLGPUFamilyCommon1 API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(13.0, 27.0)) = 3001,
    /// The family Common, number 2.
    MTLGPUFamilyCommon2 API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(13.0, 27.0)) = 3002,
    /// The family Common, number 3.
    MTLGPUFamilyCommon3 API_DEPRECATED("No longer supported.", macos(10.15, 27.0), ios(13.0, 27.0)) = 3003,
    /// The family MacCatalyst, number 1.
    MTLGPUFamilyMacCatalyst1 API_DEPRECATED("No longer supported.", macos(10.15, 13.0), ios(13.0, 16.0)) = 4001,
    /// The family MacCatalyst, number 2.
    MTLGPUFamilyMacCatalyst2 API_DEPRECATED("No longer supported.", macos(10.15, 13.0), ios(13.0, 16.0)) = 4002,
    /// The family Metal, number 3.
    MTLGPUFamilyMetal3 API_AVAILABLE(macos(13.0), ios(16.0)) = 5001,
    /// The family Metal, number 4.
    MTLGPUFamilyMetal4 API_AVAILABLE(macos(26.0), ios(26.0)) = 5002
};
enum __attribute__((enum_extensibility(open))) MTLDeviceLocation : NSUInteger;
typedef enum MTLDeviceLocation MTLDeviceLocation;

/// Where a device is.
enum API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios) MTLDeviceLocation : NSUInteger {
    /// In the computer.
    MTLDeviceLocationBuiltIn = 0,
    /// In a slot.
    MTLDeviceLocationSlot = 1,
    /// In a box of its own.
    MTLDeviceLocationExternal = 2,
    /// Nothing was said.
    MTLDeviceLocationUnspecified = NSUIntegerMax
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLPipelineOption : NSUInteger;
typedef enum MTLPipelineOption MTLPipelineOption;

/// What to tell of a new pipeline.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLPipelineOption : NSUInteger {
    /// Nothing.
    MTLPipelineOptionNone = 0,
    /// Argument info.
    MTLPipelineOptionArgumentInfo API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0)) = 1 << 0,
    /// Binding info.
    MTLPipelineOptionBindingInfo = 1 << 0,
    /// Buffer type info.
    MTLPipelineOptionBufferTypeInfo = 1 << 1,
    /// Fail on binary archive miss.
    MTLPipelineOptionFailOnBinaryArchiveMiss API_AVAILABLE(macos(11.0), ios(14.0)) = 1 << 2
};
enum __attribute__((enum_extensibility(open))) MTLReadWriteTextureTier : NSUInteger;
typedef enum MTLReadWriteTextureTier MTLReadWriteTextureTier;

/// Which textures can be read and written at once.
enum API_AVAILABLE(macos(10.13), ios(11.0)) MTLReadWriteTextureTier : NSUInteger {
    /// Nothing.
    MTLReadWriteTextureTierNone = 0,
    /// Tier 1.
    MTLReadWriteTextureTier1 = 1,
    /// Tier 2.
    MTLReadWriteTextureTier2 = 2
};
enum __attribute__((enum_extensibility(open))) MTLArgumentBuffersTier : NSUInteger;
typedef enum MTLArgumentBuffersTier MTLArgumentBuffersTier;

/// How freely arguments can be in buffers.
enum API_AVAILABLE(macos(10.13), ios(11.0)) MTLArgumentBuffersTier : NSUInteger {
    /// Tier 1.
    MTLArgumentBuffersTier1 = 0,
    /// Tier 2.
    MTLArgumentBuffersTier2 = 1
};
enum __attribute__((enum_extensibility(open))) MTLSparseTextureRegionAlignmentMode : NSUInteger;
typedef enum MTLSparseTextureRegionAlignmentMode MTLSparseTextureRegionAlignmentMode;

/// How a part is made to fit tiles.
enum API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) MTLSparseTextureRegionAlignmentMode : NSUInteger {
    /// Outward.
    MTLSparseTextureRegionAlignmentModeOutward = 0,
    /// Inward.
    MTLSparseTextureRegionAlignmentModeInward = 1
};

/// How much memory such a structure needs.
typedef struct {
    /// The acceleration structure size.
    NSUInteger accelerationStructureSize;
    /// The build scratch buffer size.
    NSUInteger buildScratchBufferSize;
    /// The refit scratch buffer size.
    NSUInteger refitScratchBufferSize;
} MTLAccelerationStructureSizes;
enum __attribute__((enum_extensibility(open))) MTLCounterSamplingPoint : NSUInteger;
typedef enum MTLCounterSamplingPoint MTLCounterSamplingPoint;

/// When counters can be written down.
enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLCounterSamplingPoint : NSUInteger {
    /// At stage boundary.
    MTLCounterSamplingPointAtStageBoundary,
    /// At draw boundary.
    MTLCounterSamplingPointAtDrawBoundary,
    /// At dispatch boundary.
    MTLCounterSamplingPointAtDispatchBoundary,
    /// At tile dispatch boundary.
    MTLCounterSamplingPointAtTileDispatchBoundary,
    /// At blit boundary.
    MTLCounterSamplingPointAtBlitBoundary
};
enum __attribute__((enum_extensibility(open))) MTLDeviceError : NSInteger;
typedef enum MTLDeviceError MTLDeviceError;

/// What can go wrong with a device.
enum API_AVAILABLE(macos(26.4), ios(26.4)) MTLDeviceError : NSInteger {
    /// Nothing.
    MTLDeviceErrorNone = 0,
    /// This device can't do it.
    MTLDeviceErrorNotSupported = 1
};
/// The domain of errors: device error.
API_AVAILABLE(macos(26.4), ios(26.4)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLDeviceErrorDomain;

/// How much memory something needs, and where it can begin.
typedef struct {
    /// The size.
    NSUInteger size;
    /// The align.
    NSUInteger align;
} MTLSizeAndAlign;

/// Describes an argument in a buffer.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLArgumentDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLArgumentDescriptor *)argumentDescriptor;
/// The data type.
@property (nonatomic) MTLDataType dataType;
/// The index.
@property (nonatomic) NSUInteger index;
/// The array length.
@property (nonatomic) NSUInteger arrayLength;
/// The access.
@property (nonatomic) MTLBindingAccess access;
/// The texture type.
@property (nonatomic) MTLTextureType textureType;
/// The constant block alignment.
@property (nonatomic) NSUInteger constantBlockAlignment;
@end

/// What kind of GPU a device is.
__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0))
@interface MTLArchitecture : NSObject <NSCopying>
/// Its name.
@property (readonly, nonnull) NSString *name;
@end

/// A time of a device.
typedef uint64_t MTLTimestamp;

/// A GPU.
API_AVAILABLE(ios(8.0), macos(10.11))
NS_SWIFT_SENDABLE
@protocol MTLDevice <NSObject>
/// Its name.
@property (readonly, nonnull) NSString *name;
/// The registry ID.
@property (readonly) uint64_t registryID API_AVAILABLE(ios(11.0), macos(10.13));
/// The architecture.
@property (readonly, nonnull) MTLArchitecture *architecture API_AVAILABLE(ios(17.0), macos(14.0));
/// The most there can be: threads per threadgroup.
@property (readonly) MTLSize maxThreadsPerThreadgroup API_AVAILABLE(ios(9.0), macos(10.11));
/// Whether it takes little power.
@property (readonly, getter=isLowPower) BOOL lowPower API_DEPRECATED("No longer supported.", macCatalyst(13.0, 27.0), macos(10.11, 27.0)) API_UNAVAILABLE(ios);
/// Whether no display is on it.
@property (readonly, getter=isHeadless) BOOL headless API_DEPRECATED("No longer supported.", macCatalyst(13.0, 27.0), macos(10.11, 27.0)) API_UNAVAILABLE(ios);
/// Whether it can be taken away.
@property (readonly, getter=isRemovable) BOOL removable API_DEPRECATED("No longer supported.", macCatalyst(13.0, 27.0), macos(10.13, 27.0)) API_UNAVAILABLE(ios);
/// Whether it shares its memory with the CPU.
@property (readonly) BOOL hasUnifiedMemory API_AVAILABLE(ios(13.0), macos(10.15));
/// How much is good: max working set size.
@property (readonly) uint64_t recommendedMaxWorkingSetSize API_AVAILABLE(ios(16.0), macCatalyst(13.0), macos(10.12));
/// The location.
@property (readonly) MTLDeviceLocation location API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
/// The location number.
@property (readonly) NSUInteger locationNumber API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
/// The most there can be: transfer rate.
@property (readonly) uint64_t maxTransferRate API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
/// Whether it can do this: depth24 stencil8 pixel format.
@property (readonly, getter=isDepth24Stencil8PixelFormatSupported) BOOL depth24Stencil8PixelFormatSupported API_DEPRECATED("No longer supported.", macCatalyst(13.0, 27.0), macos(10.11, 27.0)) API_UNAVAILABLE(ios);
/// The read write texture support.
@property (readonly) MTLReadWriteTextureTier readWriteTextureSupport API_AVAILABLE(ios(11.0), macos(10.13));
/// The argument buffers support.
@property (readonly) MTLArgumentBuffersTier argumentBuffersSupport API_AVAILABLE(ios(11.0), macos(10.13));
/// Whether it can do this: raster order groups.
@property (readonly, getter=areRasterOrderGroupsSupported) BOOL rasterOrderGroupsSupported API_AVAILABLE(ios(11.0), macos(10.13));
/// Whether it can do this: 32 bit float filtering.
@property (readonly) BOOL supports32BitFloatFiltering API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
/// Whether it can do this: 32 bit MSAA.
@property (readonly) BOOL supports32BitMSAA API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
/// Whether it can do this: query texture LOD.
@property (readonly) BOOL supportsQueryTextureLOD API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
/// Whether it can do this: BC texture compression.
@property (readonly) BOOL supportsBCTextureCompression API_AVAILABLE(ios(16.4), macos(11.0));
/// Whether it can do this: pull model interpolation.
@property (readonly) BOOL supportsPullModelInterpolation API_AVAILABLE(ios(14.0), macos(11.0));
/// Whether it can do this: barycentric coords.
@property (readonly, getter=areBarycentricCoordsSupported) BOOL barycentricCoordsSupported API_DEPRECATED("No longer supported.", ios(14.0, 16.0), macos(10.15, 13.0)) API_UNAVAILABLE(tvos);
/// Whether it can do this: shader barycentric coordinates.
@property (readonly) BOOL supportsShaderBarycentricCoordinates API_AVAILABLE(ios(14.0), macos(10.15), tvos(16.0));
/// The current allocated size.
@property (readonly) NSUInteger currentAllocatedSize API_AVAILABLE(ios(11.0), macos(10.13));
/// Makes a log state.
- (nullable id<MTLLogState>)newLogStateWithDescriptor:(MTLLogStateDescriptor * _Nonnull)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0));
/// Makes a command queue.
- (nullable id<MTLCommandQueue>)newCommandQueue;
/// Makes a command queue.
- (nullable id<MTLCommandQueue>)newCommandQueueWithMaxCommandBufferCount:(NSUInteger)maxCommandBufferCount;
/// Makes a command queue.
- (nullable id<MTLCommandQueue>)newCommandQueueWithDescriptor:(nonnull MTLCommandQueueDescriptor *)descriptor API_AVAILABLE(macos(15.0), ios(18.0));
/// How much memory or space that needs.
- (MTLSizeAndAlign)heapTextureSizeAndAlignWithDescriptor:(nonnull MTLTextureDescriptor *)desc API_AVAILABLE(macos(10.13), ios(10.0));
/// How much memory or space that needs.
- (MTLSizeAndAlign)heapBufferSizeAndAlignWithLength:(NSUInteger)length options:(MTLResourceOptions)options API_AVAILABLE(macos(10.13), ios(10.0));
/// Makes a heap.
- (nullable id<MTLHeap>)newHeapWithDescriptor:(nonnull MTLHeapDescriptor *)descriptor API_AVAILABLE(macos(10.13), ios(10.0));
/// Makes a buffer.
- (nullable id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options;
/// Makes a buffer.
- (nullable id<MTLBuffer>)newBufferWithBytes:(nonnull const void *)pointer length:(NSUInteger)length options:(MTLResourceOptions)options;
/// Makes a buffer.
- (nullable id<MTLBuffer>)newBufferWithBytesNoCopy:(nonnull void *)pointer length:(NSUInteger)length options:(MTLResourceOptions)options deallocator:(void (^ _Nullable)(void * _Nonnull, NSUInteger))deallocator;
/// Makes a depth stencil state.
- (nullable id<MTLDepthStencilState>)newDepthStencilStateWithDescriptor:(nonnull MTLDepthStencilDescriptor *)descriptor;
/// Makes a texture.
- (nullable id<MTLTexture>)newTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor;
/// Makes a texture.
- (nullable id<MTLTexture>)newTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor iosurface:(nonnull IOSurfaceRef)iosurface plane:(NSUInteger)plane API_AVAILABLE(macos(10.11), ios(11.0));
/// Makes a shared texture.
- (nullable id<MTLTexture>)newSharedTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor API_AVAILABLE(macos(10.14), ios(13.0));
/// Makes a shared texture.
- (nullable id<MTLTexture>)newSharedTextureWithHandle:(nonnull MTLSharedTextureHandle *)sharedHandle API_AVAILABLE(macos(10.14), ios(13.0));
/// Makes a sampler state.
- (nullable id<MTLSamplerState>)newSamplerStateWithDescriptor:(nonnull MTLSamplerDescriptor *)descriptor;
/// Makes a default library.
- (nullable id<MTLLibrary>)newDefaultLibrary;
/// Makes a default library.
- (nullable id<MTLLibrary>)newDefaultLibraryWithBundle:(nonnull NSBundle *)bundle error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12), ios(10.0));
/// Makes a library.
- (nullable id<MTLLibrary>)newLibraryWithFile:(nonnull NSString *)filepath error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0));
/// Makes a library.
- (nullable id<MTLLibrary>)newLibraryWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13), ios(11.0));
/// Makes a library.
- (nullable id<MTLLibrary>)newLibraryWithData:(nonnull dispatch_data_t)data error:(NSError * _Nullable * _Nullable)error;
/// Makes a library.
- (nullable id<MTLLibrary>)newLibraryWithSource:(nonnull NSString *)source options:(nullable MTLCompileOptions *)options error:(NSError * _Nullable * _Nullable)error;
/// Makes a library.
- (void)newLibraryWithSource:(nonnull NSString *)source options:(nullable MTLCompileOptions *)options completionHandler:(nonnull MTLNewLibraryCompletionHandler)completionHandler;
/// Makes a library.
- (nullable id<MTLLibrary>)newLibraryWithStitchedDescriptor:(nonnull MTLStitchedLibraryDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0));
/// Makes a library.
- (void)newLibraryWithStitchedDescriptor:(nonnull MTLStitchedLibraryDescriptor *)descriptor completionHandler:(nonnull MTLNewLibraryCompletionHandler)completionHandler API_AVAILABLE(macos(12.0), ios(15.0));
/// Makes a render pipeline state.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(nonnull MTLRenderPipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
/// Makes a render pipeline state.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(nonnull MTLRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options reflection:(MTLAutoreleasedRenderPipelineReflection * _Nullable)reflection error:(NSError * _Nullable * _Nullable)error;
/// Makes a render pipeline state.
- (void)newRenderPipelineStateWithDescriptor:(nonnull MTLRenderPipelineDescriptor *)descriptor completionHandler:(nonnull MTLNewRenderPipelineStateCompletionHandler)completionHandler;
/// Makes a render pipeline state.
- (void)newRenderPipelineStateWithDescriptor:(nonnull MTLRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(nonnull MTLNewRenderPipelineStateWithReflectionCompletionHandler)completionHandler;
/// Makes a compute pipeline state.
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithFunction:(nonnull id<MTLFunction>)computeFunction error:(NSError * _Nullable * _Nullable)error;
/// Makes a compute pipeline state.
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithFunction:(nonnull id<MTLFunction>)computeFunction options:(MTLPipelineOption)options reflection:(MTLAutoreleasedComputePipelineReflection * _Nullable)reflection error:(NSError * _Nullable * _Nullable)error;
/// Makes a compute pipeline state.
- (void)newComputePipelineStateWithFunction:(nonnull id<MTLFunction>)computeFunction completionHandler:(nonnull MTLNewComputePipelineStateCompletionHandler)completionHandler;
/// Makes a compute pipeline state.
- (void)newComputePipelineStateWithFunction:(nonnull id<MTLFunction>)computeFunction options:(MTLPipelineOption)options completionHandler:(nonnull MTLNewComputePipelineStateWithReflectionCompletionHandler)completionHandler;
/// Makes a compute pipeline state.
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithDescriptor:(nonnull MTLComputePipelineDescriptor *)descriptor options:(MTLPipelineOption)options reflection:(MTLAutoreleasedComputePipelineReflection * _Nullable)reflection error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.11), ios(9.0));
/// Makes a compute pipeline state.
- (void)newComputePipelineStateWithDescriptor:(nonnull MTLComputePipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(nonnull MTLNewComputePipelineStateWithReflectionCompletionHandler)completionHandler API_AVAILABLE(macos(10.11), ios(9.0));
/// Makes a fence.
- (nullable id<MTLFence>)newFence API_AVAILABLE(macos(10.13), ios(10.0));
/// Whether it can do all that a set stands for.
- (BOOL)supportsFeatureSet:(MTLFeatureSet)featureSet API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0), tvos(9.0, 16.0));
/// Whether it can do all that a family can.
- (BOOL)supportsFamily:(MTLGPUFamily)gpuFamily API_AVAILABLE(macos(10.15), ios(13.0));
/// Whether it can do this: texture sample count.
- (BOOL)supportsTextureSampleCount:(NSUInteger)sampleCount API_AVAILABLE(macos(10.11), ios(9.0));
/// How much memory or space that needs.
- (NSUInteger)minimumLinearTextureAlignmentForPixelFormat:(MTLPixelFormat)format API_AVAILABLE(macos(10.13), ios(11.0));
/// How much memory or space that needs.
- (NSUInteger)minimumTextureBufferAlignmentForPixelFormat:(MTLPixelFormat)format API_AVAILABLE(macos(10.14), ios(12.0));
/// Makes a render pipeline state.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithTileDescriptor:(nonnull MTLTileRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options reflection:(MTLAutoreleasedRenderPipelineReflection * _Nullable)reflection error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Makes a render pipeline state.
- (void)newRenderPipelineStateWithTileDescriptor:(nonnull MTLTileRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(nonnull MTLNewRenderPipelineStateWithReflectionCompletionHandler)completionHandler API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Makes a render pipeline state.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithMeshDescriptor:(nonnull MTLMeshRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options reflection:(MTLAutoreleasedRenderPipelineReflection * _Nullable)reflection error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.0));
/// Makes a render pipeline state.
- (void)newRenderPipelineStateWithMeshDescriptor:(nonnull MTLMeshRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(nonnull MTLNewRenderPipelineStateWithReflectionCompletionHandler)completionHandler API_AVAILABLE(macos(13.0), ios(16.0));
/// The most there can be: threadgroup memory length.
@property (readonly) NSUInteger maxThreadgroupMemoryLength API_AVAILABLE(ios(11.0), macos(10.13));
/// The most there can be: argument buffer sampler count.
@property (readonly) NSUInteger maxArgumentBufferSamplerCount API_AVAILABLE(ios(12.0), macos(10.14));
/// Whether it can do this: programmable sample positions.
@property (readonly, getter=areProgrammableSamplePositionsSupported) BOOL programmableSamplePositionsSupported API_AVAILABLE(ios(11.0), macos(10.13));
/// Where in a pixel the samples usually are.
- (void)getDefaultSamplePositions:(nonnull MTLSamplePosition *)positions count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(11.0));
/// Makes an argument encoder.
- (nullable id<MTLArgumentEncoder>)newArgumentEncoderWithArguments:(nonnull NSArray<MTLArgumentDescriptor *> *)arguments API_AVAILABLE(macos(10.13), ios(11.0));
/// Whether it can do this: rasterization rate map with layer count.
- (BOOL)supportsRasterizationRateMapWithLayerCount:(NSUInteger)layerCount API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0));
/// Makes a rasterization rate map.
- (nullable id<MTLRasterizationRateMap>)newRasterizationRateMapWithDescriptor:(nonnull MTLRasterizationRateMapDescriptor *)descriptor API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0));
/// Makes an indirect command buffer.
- (nullable id<MTLIndirectCommandBuffer>)newIndirectCommandBufferWithDescriptor:(nonnull MTLIndirectCommandBufferDescriptor *)descriptor maxCommandCount:(NSUInteger)maxCount options:(MTLResourceOptions)options API_AVAILABLE(macos(10.14), ios(12.0));
/// Makes an event.
- (nullable id<MTLEvent>)newEvent API_AVAILABLE(macos(10.14), ios(12.0));
/// Makes a shared event.
- (nullable id<MTLSharedEvent>)newSharedEvent API_AVAILABLE(macos(10.14), ios(12.0));
/// Makes a shared event.
- (nullable id<MTLSharedEvent>)newSharedEventWithHandle:(nonnull MTLSharedEventHandle *)sharedEventHandle API_AVAILABLE(macos(10.14), ios(12.0));
/// The peer group ID.
@property (readonly) uint64_t peerGroupID API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
/// The peer index.
@property (readonly) uint32_t peerIndex API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
/// How many there are: peer.
@property (readonly) uint32_t peerCount API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
/// Makes a IO handle.
- (nullable id<MTLIOFileHandle>)newIOHandleWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(13.0, 14.0), ios(16.0, 17.0));
/// Makes a IO command queue.
- (nullable id<MTLIOCommandQueue>)newIOCommandQueueWithDescriptor:(nonnull MTLIOCommandQueueDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.0));
/// Makes a IO handle.
- (nullable id<MTLIOFileHandle>)newIOHandleWithURL:(nonnull NSURL *)url compressionMethod:(MTLIOCompressionMethod)compressionMethod error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(13.0, 14.0), ios(16.0, 17.0));
/// Makes a IO file handle.
- (nullable id<MTLIOFileHandle>)newIOFileHandleWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0));
/// Makes a IO file handle.
- (nullable id<MTLIOFileHandle>)newIOFileHandleWithURL:(nonnull NSURL *)url compressionMethod:(MTLIOCompressionMethod)compressionMethod error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0));
/// How much memory or space that needs.
- (MTLSize)sparseTileSizeWithTextureType:(MTLTextureType)textureType pixelFormat:(MTLPixelFormat)pixelFormat sampleCount:(NSUInteger)sampleCount API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
/// The sparse tile size in bytes.
@property (readonly) NSUInteger sparseTileSizeInBytes API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0), tvos(16.0));
@optional
/// Turns pixels into tiles, or tiles into pixels.
- (void)convertSparsePixelRegions:(const MTLRegion * _Nonnull)pixelRegions toTileRegions:(MTLRegion * _Nonnull)tileRegions withTileSize:(MTLSize)tileSize alignmentMode:(MTLSparseTextureRegionAlignmentMode)mode numRegions:(NSUInteger)numRegions API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
/// Turns pixels into tiles, or tiles into pixels.
- (void)convertSparseTileRegions:(const MTLRegion * _Nonnull)tileRegions toPixelRegions:(MTLRegion * _Nonnull)pixelRegions withTileSize:(MTLSize)tileSize numRegions:(NSUInteger)numRegions API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
@required
/// How much memory or space that needs.
- (NSUInteger)sparseTileSizeInBytesForSparsePageSize:(MTLSparsePageSize)sparsePageSize API_AVAILABLE(macos(13.0), ios(16.0));
/// How much memory or space that needs.
- (MTLSize)sparseTileSizeWithTextureType:(MTLTextureType)textureType pixelFormat:(MTLPixelFormat)pixelFormat sampleCount:(NSUInteger)sampleCount sparsePageSize:(MTLSparsePageSize)sparsePageSize API_AVAILABLE(macos(13.0), ios(16.0));
/// The most there can be: buffer length.
@property (readonly) NSUInteger maxBufferLength API_AVAILABLE(ios(12.0), macos(10.14));
/// The counter sets.
@property (readonly, nullable) NSArray<id<MTLCounterSet>> *counterSets API_AVAILABLE(ios(14.0), macos(10.15));
/// Makes a counter sample buffer.
- (nullable id<MTLCounterSampleBuffer>)newCounterSampleBufferWithDescriptor:(nonnull MTLCounterSampleBufferDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(14.0));
/// The time of the CPU and of the GPU, at the same moment.
- (void)sampleTimestamps:(nonnull MTLTimestamp *)cpuTimestamp gpuTimestamp:(nonnull MTLTimestamp *)gpuTimestamp API_AVAILABLE(macos(10.15), ios(14.0));
/// Makes an argument encoder.
- (nonnull id<MTLArgumentEncoder>)newArgumentEncoderWithBufferBinding:(nonnull id<MTLBufferBinding>)bufferBinding API_AVAILABLE(macos(13.0), ios(16.0));
/// Whether it can do this: counter sampling.
- (BOOL)supportsCounterSampling:(MTLCounterSamplingPoint)samplingPoint API_AVAILABLE(macos(11.0), ios(14.0));
/// Whether it can do this: vertex amplification count.
- (BOOL)supportsVertexAmplificationCount:(NSUInteger)count API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0));
/// Whether it can do this: dynamic libraries.
@property (readonly) BOOL supportsDynamicLibraries API_AVAILABLE(ios(14.0), macos(11.0));
/// Whether it can do this: render dynamic libraries.
@property (readonly) BOOL supportsRenderDynamicLibraries API_AVAILABLE(ios(15.0), macos(12.0));
/// Makes a dynamic library.
- (nullable id<MTLDynamicLibrary>)newDynamicLibrary:(nonnull id<MTLLibrary>)library error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0));
/// Makes a dynamic library.
- (nullable id<MTLDynamicLibrary>)newDynamicLibraryWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0));
/// Makes a binary archive.
- (nullable id<MTLBinaryArchive>)newBinaryArchiveWithDescriptor:(nonnull MTLBinaryArchiveDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0));
/// Whether it can do this: placement sparse.
@property (readonly) BOOL supportsPlacementSparse API_AVAILABLE(ios(26.4), macos(26.4));
/// Whether it can do this: raytracing.
@property (readonly) BOOL supportsRaytracing API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
/// How much memory or space that needs.
- (MTLAccelerationStructureSizes)accelerationStructureSizesWithDescriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Makes an acceleration structure.
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithSize:(NSUInteger)size API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Makes an acceleration structure.
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithDescriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// How much memory or space that needs.
- (MTLSizeAndAlign)heapAccelerationStructureSizeAndAlignWithSize:(NSUInteger)size API_AVAILABLE(macos(13.0), ios(16.0));
/// How much memory or space that needs.
- (MTLSizeAndAlign)heapAccelerationStructureSizeAndAlignWithDescriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor API_AVAILABLE(macos(13.0), ios(16.0));
/// Whether it can do this: function pointers.
@property (readonly) BOOL supportsFunctionPointers API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
/// Whether it can do this: function pointers from render.
@property (readonly) BOOL supportsFunctionPointersFromRender API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// Whether it can do this: raytracing from render.
@property (readonly) BOOL supportsRaytracingFromRender API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// Whether it can do this: primitive motion blur.
@property (readonly) BOOL supportsPrimitiveMotionBlur API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
/// Whether this is so: should maximize concurrent compilation.
@property (atomic) BOOL shouldMaximizeConcurrentCompilation API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios);
/// The most there can be: concurrent compilation task count.
@property (readonly) NSUInteger maximumConcurrentCompilationTaskCount API_AVAILABLE(ios(26.0), macos(13.3));
/// Makes a residency set.
- (nullable id<MTLResidencySet>)newResidencySetWithDescriptor:(nonnull MTLResidencySetDescriptor *)desc error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0));
/// How much memory or space that needs.
- (MTLSizeAndAlign)tensorSizeAndAlignWithDescriptor:(nonnull MTLTensorDescriptor *)descriptor API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a tensor.
- (nullable id<MTLTensor>)newTensorWithDescriptor:(nonnull MTLTensorDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a tensor.
- (nullable id<MTLTensor>)newTensorWithDescriptor:(nonnull MTLTensorDescriptor *)descriptor attachments:(nonnull MTLTensorBufferAttachments *)attachments error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(27.0), ios(27.0));
/// A function that others can call.
- (nullable id<MTLFunctionHandle>)functionHandleWithFunction:(nonnull id<MTLFunction>)function API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a command allocator.
- (nullable id<MTL4CommandAllocator>)newCommandAllocator API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a command allocator.
- (nullable id<MTL4CommandAllocator>)newCommandAllocatorWithDescriptor:(nonnull MTL4CommandAllocatorDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a MTL4 command queue.
- (nullable id<MTL4CommandQueue>)newMTL4CommandQueue API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a MTL4 command queue.
- (nullable id<MTL4CommandQueue>)newMTL4CommandQueueWithDescriptor:(nonnull MTL4CommandQueueDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a command buffer.
- (nullable id<MTL4CommandBuffer>)newCommandBuffer API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes an argument table.
- (nullable id<MTL4ArgumentTable>)newArgumentTableWithDescriptor:(nonnull MTL4ArgumentTableDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a texture view pool.
- (nullable id<MTLTextureViewPool>)newTextureViewPoolWithDescriptor:(nonnull MTLResourceViewPoolDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a compiler.
- (nullable id<MTL4Compiler>)newCompilerWithDescriptor:(nonnull MTL4CompilerDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes an archive.
- (nullable id<MTL4Archive>)newArchiveWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a pipeline data set serializer.
- (nonnull id<MTL4PipelineDataSetSerializer>)newPipelineDataSetSerializerWithDescriptor:(nonnull MTL4PipelineDataSetSerializerDescriptor *)descriptor API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a buffer.
- (nullable id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options placementSparsePageSize:(MTLSparsePageSize)placementSparsePageSize API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a counter heap.
- (nullable id<MTL4CounterHeap>)newCounterHeapWithDescriptor:(nonnull MTL4CounterHeapDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// How much memory or space that needs.
- (NSUInteger)sizeOfCounterHeapEntry:(MTL4CounterHeapType)type API_AVAILABLE(macos(26.0), ios(26.0));
/// How many units of time a second has.
- (uint64_t)queryTimestampFrequency API_AVAILABLE(macos(26.0), ios(26.0));
/// A function that others can call.
- (nullable id<MTLFunctionHandle>)functionHandleWithBinaryFunction:(nonnull id<MTL4BinaryFunction>)function API_AVAILABLE(macos(26.0), ios(26.0));
@end

#ifdef __cplusplus
}
#endif
