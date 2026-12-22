#pragma once
#include <os/availability.h>
#import <MetalKit/MTKDefines.h>
#import <AppKit/AppKit.h>
#import <QuartzCore/CAMetalLayer.h>
#import <Metal/Metal.h>

@protocol MTKViewDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0)) __attribute__((swift_attr("@MainActor")))
@interface MTKView : NSView <NSCoding, CALayerDelegate>
- (nonnull instancetype)initWithFrame:(CGRect)frameRect device:(nullable id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((objc_designated_initializer));
@property (nonatomic, weak, nullable) id<MTKViewDelegate> delegate;
@property (retain, nonatomic, nullable) id<MTLDevice> device;
@property (readonly, nonatomic, nullable) id<CAMetalDrawable> currentDrawable;
@property (nonatomic) BOOL framebufferOnly;
@property (nonatomic) MTLTextureUsage depthStencilAttachmentTextureUsage API_AVAILABLE(ios(13.0), macos(10.15));
@property (nonatomic) MTLTextureUsage multisampleColorAttachmentTextureUsage API_AVAILABLE(ios(13.0), macos(10.15));
@property (nonatomic) BOOL presentsWithTransaction;
@property (nonatomic) MTLPixelFormat colorPixelFormat;
@property (nonatomic) MTLPixelFormat depthStencilPixelFormat;
@property (nonatomic) MTLStorageMode depthStencilStorageMode API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) NSUInteger sampleCount;
@property (nonatomic) MTLClearColor clearColor;
@property (nonatomic) double clearDepth;
@property (nonatomic) uint32_t clearStencil;
@property (readonly, nonatomic, nullable) id<MTLTexture> depthStencilTexture;
@property (readonly, nonatomic, nullable) id<MTLTexture> multisampleColorTexture;
- (void)releaseDrawables;
@property (readonly, nonatomic, nullable) MTLRenderPassDescriptor *currentRenderPassDescriptor;
@property (readonly, nonatomic, nullable) MTL4RenderPassDescriptor *currentMTL4RenderPassDescriptor API_AVAILABLE(ios(26.0), macos(26.0));
@property (nonatomic) NSInteger preferredFramesPerSecond;
@property (nonatomic) BOOL enableSetNeedsDisplay;
@property (nonatomic) BOOL autoResizeDrawable;
@property (nonatomic) CGSize drawableSize;
@property (readonly, nonatomic) CGSize preferredDrawableSize API_AVAILABLE(macos(10.15));
@property (readonly, nullable) id<MTLDevice> preferredDevice API_AVAILABLE(ios(13.0), macos(10.15));
@property (getter=isPaused, nonatomic) BOOL paused;
@property (nonatomic, nullable) CGColorSpaceRef colorspace API_AVAILABLE(macos(10.12));
- (void)draw;
@property (readonly, nonatomic, nonnull) id<MTLResidencySet> residencySet API_AVAILABLE(ios(26.4), macos(26.4));
@end

API_AVAILABLE(ios(9.0), macos(10.11))
@protocol MTKViewDelegate <NSObject>
- (void)mtkView:(nonnull MTKView *)view drawableSizeWillChange:(CGSize)size __attribute__((swift_attr("@MainActor")));
- (void)drawInMTKView:(nonnull MTKView *)view __attribute__((swift_attr("@MainActor")));
@end

#ifdef __cplusplus
}
#endif
