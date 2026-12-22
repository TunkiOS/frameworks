#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

/// A color to begin with.
typedef struct {
    /// The red.
    double red;
    /// The green.
    double green;
    /// The blue.
    double blue;
    /// The alpha.
    double alpha;
} MTLClearColor;
NS_INLINE MTLClearColor MTLClearColorMake(double red, double green, double blue, double alpha) { return (MTLClearColor){.red = red, .green = green, .blue = blue, .alpha = alpha}; }
@protocol MTLRasterizationRateMap;

#import <Metal/MTLTypes.h>
#import <Metal/MTLCounters.h>

@protocol MTLDevice;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLLoadAction : NSUInteger;
typedef enum MTLLoadAction MTLLoadAction;

/// What an image has at the start of a pass.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLLoadAction : NSUInteger {
    /// It doesn't matter what is there.
    MTLLoadActionDontCare = 0,
    /// What was there stays.
    MTLLoadActionLoad = 1,
    /// Everything gets one value.
    MTLLoadActionClear = 2
};
enum __attribute__((enum_extensibility(open))) MTLStoreAction : NSUInteger;
typedef enum MTLStoreAction MTLStoreAction;

/// What becomes of an image at the end of a pass.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLStoreAction : NSUInteger {
    /// It doesn't matter what is there.
    MTLStoreActionDontCare = 0,
    /// The result is kept.
    MTLStoreActionStore = 1,
    /// The samples are made into one, which is kept.
    MTLStoreActionMultisampleResolve = 2,
    /// The samples are kept, and also made into one.
    MTLStoreActionStoreAndMultisampleResolve API_AVAILABLE(macos(10.12), ios(10.0)) = 3,
    /// It isn't known.
    MTLStoreActionUnknown API_AVAILABLE(macos(10.12), ios(10.0)) = 4,
    /// The depth is kept with the places of the samples.
    MTLStoreActionCustomSampleDepthStore API_AVAILABLE(macos(10.13), ios(11.0)) = 5
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLStoreActionOptions : NSUInteger;
typedef enum MTLStoreActionOptions MTLStoreActionOptions;

/// How to keep an image.
enum API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0)) MTLStoreActionOptions : NSUInteger {
    /// Nothing.
    MTLStoreActionOptionNone = 0,
    /// Custom sample positions.
    MTLStoreActionOptionCustomSamplePositions = 1 << 0
};
enum __attribute__((enum_extensibility(open))) MTLVisibilityResultType : NSInteger;
typedef enum MTLVisibilityResultType MTLVisibilityResultType;

/// Whether results are added to those that are there.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLVisibilityResultType : NSInteger {
    /// Reset.
    MTLVisibilityResultTypeReset = 0,
    /// Accumulate.
    MTLVisibilityResultTypeAccumulate = 1
};
@protocol MTLTexture;
@protocol MTLBuffer;

/// Describes an image to draw into.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassAttachmentDescriptor : NSObject <NSCopying>
/// The texture.
@property (nonatomic, strong, nullable) id<MTLTexture> texture;
/// The level.
@property (nonatomic) NSUInteger level;
/// The slice.
@property (nonatomic) NSUInteger slice;
/// The depth plane.
@property (nonatomic) NSUInteger depthPlane;
/// The resolve texture.
@property (nonatomic, strong, nullable) id<MTLTexture> resolveTexture;
/// The resolve level.
@property (nonatomic) NSUInteger resolveLevel;
/// The resolve slice.
@property (nonatomic) NSUInteger resolveSlice;
/// The resolve depth plane.
@property (nonatomic) NSUInteger resolveDepthPlane;
/// The load action.
@property (nonatomic) MTLLoadAction loadAction;
/// The store action.
@property (nonatomic) MTLStoreAction storeAction;
/// The store action options.
@property (nonatomic) MTLStoreActionOptions storeActionOptions API_DEPRECATED("No longer supported.", ios(11.0, 27.0), macos(10.13, 27.0));
@end

/// Describes an image for color.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassColorAttachmentDescriptor : MTLRenderPassAttachmentDescriptor
/// The clear color.
@property (nonatomic) MTLClearColor clearColor;
@end

enum __attribute__((enum_extensibility(open))) MTLMultisampleDepthResolveFilter : NSUInteger;
typedef enum MTLMultisampleDepthResolveFilter MTLMultisampleDepthResolveFilter;

/// Which depth to take of several samples.
enum API_AVAILABLE(macos(10.14), ios(9.0)) MTLMultisampleDepthResolveFilter : NSUInteger {
    /// The first sample.
    MTLMultisampleDepthResolveFilterSample0 = 0,
    /// Min.
    MTLMultisampleDepthResolveFilterMin = 1,
    /// Max.
    MTLMultisampleDepthResolveFilterMax = 2
};

/// Describes an image for depth.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassDepthAttachmentDescriptor : MTLRenderPassAttachmentDescriptor
/// The clear depth.
@property (nonatomic) double clearDepth;
/// The depth resolve filter.
@property (nonatomic) MTLMultisampleDepthResolveFilter depthResolveFilter API_AVAILABLE(ios(9.0), macos(10.14));
@end

enum __attribute__((enum_extensibility(open))) MTLMultisampleStencilResolveFilter : NSUInteger;
typedef enum MTLMultisampleStencilResolveFilter MTLMultisampleStencilResolveFilter;

/// Which stencil value to take of several samples.
enum API_AVAILABLE(macos(10.14), ios(12.0), tvos(14.5)) MTLMultisampleStencilResolveFilter : NSUInteger {
    /// The first sample.
    MTLMultisampleStencilResolveFilterSample0 = 0,
    /// Depth resolved sample.
    MTLMultisampleStencilResolveFilterDepthResolvedSample = 1
};

/// Describes an image for the stencil.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassStencilAttachmentDescriptor : MTLRenderPassAttachmentDescriptor
/// The clear stencil.
@property (nonatomic) uint32_t clearStencil;
/// The stencil resolve filter.
@property (nonatomic) MTLMultisampleStencilResolveFilter stencilResolveFilter API_AVAILABLE(ios(12.0), macos(10.14), tvos(14.5));
@end

/// Images for color, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassColorAttachmentDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLRenderPassColorAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
/// Sets the one at an index.
- (void)setObject:(nullable MTLRenderPassColorAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

/// Where a pass writes counters down.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLRenderPassSampleBufferAttachmentDescriptor : NSObject <NSCopying>
/// The sample buffer.
@property (retain, nonatomic, nullable) id<MTLCounterSampleBuffer> sampleBuffer API_AVAILABLE(ios(14.0), macos(11.0));
/// The start of vertex sample index.
@property (nonatomic) NSUInteger startOfVertexSampleIndex API_AVAILABLE(ios(14.0), macos(11.0));
/// The end of vertex sample index.
@property (nonatomic) NSUInteger endOfVertexSampleIndex API_AVAILABLE(ios(14.0), macos(11.0));
/// The start of fragment sample index.
@property (nonatomic) NSUInteger startOfFragmentSampleIndex API_AVAILABLE(ios(14.0), macos(11.0));
/// The end of fragment sample index.
@property (nonatomic) NSUInteger endOfFragmentSampleIndex API_AVAILABLE(ios(14.0), macos(11.0));
@end

/// Where a pass writes counters down, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLRenderPassSampleBufferAttachmentDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLRenderPassSampleBufferAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
/// Sets the one at an index.
- (void)setObject:(nullable MTLRenderPassSampleBufferAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

/// Describes a pass that draws.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLRenderPassDescriptor *)renderPassDescriptor;
/// The color attachments.
@property (readonly) MTLRenderPassColorAttachmentDescriptorArray * _Nonnull colorAttachments;
/// The depth attachment.
@property (copy, nonatomic, null_resettable) MTLRenderPassDepthAttachmentDescriptor *depthAttachment;
/// The stencil attachment.
@property (copy, nonatomic, null_resettable) MTLRenderPassStencilAttachmentDescriptor *stencilAttachment;
/// The visibility result buffer.
@property (nonatomic, strong, nullable) id<MTLBuffer> visibilityResultBuffer;
/// The render target array length.
@property (nonatomic) NSUInteger renderTargetArrayLength API_AVAILABLE(ios(12.0), macos(10.11), tvos(14.5));
/// The imageblock sample length.
@property (nonatomic) NSUInteger imageblockSampleLength API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
/// The threadgroup memory length.
@property (nonatomic) NSUInteger threadgroupMemoryLength API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
/// The tile width.
@property (nonatomic) NSUInteger tileWidth API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
/// The tile height.
@property (nonatomic) NSUInteger tileHeight API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
/// How many there are: default raster sample.
@property (nonatomic) NSUInteger defaultRasterSampleCount API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.15), tvos(14.5));
/// The render target width.
@property (nonatomic) NSUInteger renderTargetWidth API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.15), tvos(14.5));
/// The render target height.
@property (nonatomic) NSUInteger renderTargetHeight API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.15), tvos(14.5));
/// Where in a pixel the samples are.
- (void)setSamplePositions:(const MTLSamplePosition * _Nullable)positions count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(11.0));
/// Where in a pixel the samples are.
- (NSUInteger)getSamplePositions:(MTLSamplePosition * _Nullable)positions count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(11.0));
/// The rasterization rate map.
@property (nonatomic, strong, nullable) id<MTLRasterizationRateMap> rasterizationRateMap API_AVAILABLE(ios(13.0), macCatalyst(13.4), macos(10.15.4), tvos(16.0));
/// The sample buffer attachments.
@property (readonly) MTLRenderPassSampleBufferAttachmentDescriptorArray * _Nonnull sampleBufferAttachments API_AVAILABLE(ios(14.0), macos(11.0));
/// The visibility result type.
@property (nonatomic) MTLVisibilityResultType visibilityResultType API_AVAILABLE(ios(26.0), macos(26.0));
/// Whether it can do this: color attachment mapping.
@property (nonatomic) BOOL supportColorAttachmentMapping API_AVAILABLE(ios(26.0), macos(26.0));
@end

#ifdef __cplusplus
}
#endif
