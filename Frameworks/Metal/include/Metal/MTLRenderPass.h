#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

typedef struct {
    double red;
    double green;
    double blue;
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

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLLoadAction : NSUInteger {
    MTLLoadActionDontCare = 0,
    MTLLoadActionLoad = 1,
    MTLLoadActionClear = 2
};
enum __attribute__((enum_extensibility(open))) MTLStoreAction : NSUInteger;
typedef enum MTLStoreAction MTLStoreAction;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLStoreAction : NSUInteger {
    MTLStoreActionDontCare = 0,
    MTLStoreActionStore = 1,
    MTLStoreActionMultisampleResolve = 2,
    MTLStoreActionStoreAndMultisampleResolve API_AVAILABLE(macos(10.12), ios(10.0)) = 3,
    MTLStoreActionUnknown API_AVAILABLE(macos(10.12), ios(10.0)) = 4,
    MTLStoreActionCustomSampleDepthStore API_AVAILABLE(macos(10.13), ios(11.0)) = 5
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLStoreActionOptions : NSUInteger;
typedef enum MTLStoreActionOptions MTLStoreActionOptions;

enum API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0)) MTLStoreActionOptions : NSUInteger {
    MTLStoreActionOptionNone = 0,
    MTLStoreActionOptionCustomSamplePositions = 1 << 0
};
enum __attribute__((enum_extensibility(open))) MTLVisibilityResultType : NSInteger;
typedef enum MTLVisibilityResultType MTLVisibilityResultType;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLVisibilityResultType : NSInteger {
    MTLVisibilityResultTypeReset = 0,
    MTLVisibilityResultTypeAccumulate = 1
};
@protocol MTLTexture;
@protocol MTLBuffer;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassAttachmentDescriptor : NSObject <NSCopying>
@property (nonatomic, strong, nullable) id<MTLTexture> texture;
@property (nonatomic) NSUInteger level;
@property (nonatomic) NSUInteger slice;
@property (nonatomic) NSUInteger depthPlane;
@property (nonatomic, strong, nullable) id<MTLTexture> resolveTexture;
@property (nonatomic) NSUInteger resolveLevel;
@property (nonatomic) NSUInteger resolveSlice;
@property (nonatomic) NSUInteger resolveDepthPlane;
@property (nonatomic) MTLLoadAction loadAction;
@property (nonatomic) MTLStoreAction storeAction;
@property (nonatomic) MTLStoreActionOptions storeActionOptions API_DEPRECATED("No longer supported.", ios(11.0, 27.0), macos(10.13, 27.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassColorAttachmentDescriptor : MTLRenderPassAttachmentDescriptor
@property (nonatomic) MTLClearColor clearColor;
@end

enum __attribute__((enum_extensibility(open))) MTLMultisampleDepthResolveFilter : NSUInteger;
typedef enum MTLMultisampleDepthResolveFilter MTLMultisampleDepthResolveFilter;

enum API_AVAILABLE(macos(10.14), ios(9.0)) MTLMultisampleDepthResolveFilter : NSUInteger {
    MTLMultisampleDepthResolveFilterSample0 = 0,
    MTLMultisampleDepthResolveFilterMin = 1,
    MTLMultisampleDepthResolveFilterMax = 2
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassDepthAttachmentDescriptor : MTLRenderPassAttachmentDescriptor
@property (nonatomic) double clearDepth;
@property (nonatomic) MTLMultisampleDepthResolveFilter depthResolveFilter API_AVAILABLE(ios(9.0), macos(10.14));
@end

enum __attribute__((enum_extensibility(open))) MTLMultisampleStencilResolveFilter : NSUInteger;
typedef enum MTLMultisampleStencilResolveFilter MTLMultisampleStencilResolveFilter;

enum API_AVAILABLE(macos(10.14), ios(12.0), tvos(14.5)) MTLMultisampleStencilResolveFilter : NSUInteger {
    MTLMultisampleStencilResolveFilterSample0 = 0,
    MTLMultisampleStencilResolveFilterDepthResolvedSample = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassStencilAttachmentDescriptor : MTLRenderPassAttachmentDescriptor
@property (nonatomic) uint32_t clearStencil;
@property (nonatomic) MTLMultisampleStencilResolveFilter stencilResolveFilter API_AVAILABLE(ios(12.0), macos(10.14), tvos(14.5));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassColorAttachmentDescriptorArray : NSObject
- (nonnull MTLRenderPassColorAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
- (void)setObject:(nullable MTLRenderPassColorAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLRenderPassSampleBufferAttachmentDescriptor : NSObject <NSCopying>
@property (retain, nonatomic, nullable) id<MTLCounterSampleBuffer> sampleBuffer API_AVAILABLE(ios(14.0), macos(11.0));
@property (nonatomic) NSUInteger startOfVertexSampleIndex API_AVAILABLE(ios(14.0), macos(11.0));
@property (nonatomic) NSUInteger endOfVertexSampleIndex API_AVAILABLE(ios(14.0), macos(11.0));
@property (nonatomic) NSUInteger startOfFragmentSampleIndex API_AVAILABLE(ios(14.0), macos(11.0));
@property (nonatomic) NSUInteger endOfFragmentSampleIndex API_AVAILABLE(ios(14.0), macos(11.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLRenderPassSampleBufferAttachmentDescriptorArray : NSObject
- (nonnull MTLRenderPassSampleBufferAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
- (void)setObject:(nullable MTLRenderPassSampleBufferAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPassDescriptor : NSObject <NSCopying>
+ (nonnull MTLRenderPassDescriptor *)renderPassDescriptor;
@property (readonly) MTLRenderPassColorAttachmentDescriptorArray * _Nonnull colorAttachments;
@property (copy, nonatomic, null_resettable) MTLRenderPassDepthAttachmentDescriptor *depthAttachment;
@property (copy, nonatomic, null_resettable) MTLRenderPassStencilAttachmentDescriptor *stencilAttachment;
@property (nonatomic, strong, nullable) id<MTLBuffer> visibilityResultBuffer;
@property (nonatomic) NSUInteger renderTargetArrayLength API_AVAILABLE(ios(12.0), macos(10.11), tvos(14.5));
@property (nonatomic) NSUInteger imageblockSampleLength API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
@property (nonatomic) NSUInteger threadgroupMemoryLength API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
@property (nonatomic) NSUInteger tileWidth API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
@property (nonatomic) NSUInteger tileHeight API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
@property (nonatomic) NSUInteger defaultRasterSampleCount API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.15), tvos(14.5));
@property (nonatomic) NSUInteger renderTargetWidth API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.15), tvos(14.5));
@property (nonatomic) NSUInteger renderTargetHeight API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.15), tvos(14.5));
- (void)setSamplePositions:(const MTLSamplePosition * _Nullable)positions count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(11.0));
- (NSUInteger)getSamplePositions:(MTLSamplePosition * _Nullable)positions count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(11.0));
@property (nonatomic, strong, nullable) id<MTLRasterizationRateMap> rasterizationRateMap API_AVAILABLE(ios(13.0), macCatalyst(13.4), macos(10.15.4), tvos(16.0));
@property (readonly) MTLRenderPassSampleBufferAttachmentDescriptorArray * _Nonnull sampleBufferAttachments API_AVAILABLE(ios(14.0), macos(11.0));
@property (nonatomic) MTLVisibilityResultType visibilityResultType API_AVAILABLE(ios(26.0), macos(26.0));
@property (nonatomic) BOOL supportColorAttachmentMapping API_AVAILABLE(ios(26.0), macos(26.0));
@end

#ifdef __cplusplus
}
#endif
