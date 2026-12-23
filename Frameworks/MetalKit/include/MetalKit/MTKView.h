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

/// A view that a program draws in with Metal: it has a drawable for each frame, the textures that go with it, and a clock.
API_AVAILABLE(macos(10.11), ios(9.0)) __attribute__((swift_attr("@MainActor")))
@interface MTKView : NSView <NSCoding, CALayerDelegate>
/// A view that draws with a device, which can be set later.
- (nonnull instancetype)initWithFrame:(CGRect)frameRect device:(nullable id<MTLDevice>)device __attribute__((objc_designated_initializer));
/// A view from an archive, which has no device.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((objc_designated_initializer));
/// Draws the frames, unless a subclass has a drawRect: of its own.
@property (nonatomic, weak, nullable) id<MTKViewDelegate> delegate;
/// The device to draw with. Without one there are no drawables.
@property (retain, nonatomic, nullable) id<MTLDevice> device;
/// The drawable of this frame, the same one until the frame is over.
@property (readonly, nonatomic, nullable) id<CAMetalDrawable> currentDrawable;
/// Whether the drawables can only be rendered to, which is faster. YES at first.
@property (nonatomic) BOOL framebufferOnly;
/// What the depth and stencil texture can be used for; rendering at first.
@property (nonatomic) MTLTextureUsage depthStencilAttachmentTextureUsage API_AVAILABLE(ios(13.0), macos(10.15));
/// What the texture of the samples can be used for; rendering at first.
@property (nonatomic) MTLTextureUsage multisampleColorAttachmentTextureUsage API_AVAILABLE(ios(13.0), macos(10.15));
/// Whether drawables appear together with changes of the layers around them.
@property (nonatomic) BOOL presentsWithTransaction;
/// The format of the drawables, BGRA with 8 bits at first.
@property (nonatomic) MTLPixelFormat colorPixelFormat;
/// The format of the depth and stencil texture. Without one, which is so at first, there is no such texture.
@property (nonatomic) MTLPixelFormat depthStencilPixelFormat;
/// Where the depth and stencil texture is kept; private at first.
@property (nonatomic) MTLStorageMode depthStencilStorageMode API_AVAILABLE(ios(16.0), macos(13.0));
/// How many samples a pixel has. With more than 1 they are drawn to a texture and resolved to the drawable.
@property (nonatomic) NSUInteger sampleCount;
/// The color that a frame starts with, opaque black at first.
@property (nonatomic) MTLClearColor clearColor;
/// The depth that a frame starts with, 1 at first.
@property (nonatomic) double clearDepth;
/// The stencil value that a frame starts with, 0 at first.
@property (nonatomic) uint32_t clearStencil;
/// The depth and stencil texture, as large as the drawables, or nil without a format or a device.
@property (readonly, nonatomic, nullable) id<MTLTexture> depthStencilTexture;
/// The texture of the samples, or nil when a pixel has one.
@property (readonly, nonatomic, nullable) id<MTLTexture> multisampleColorTexture;
/// Lets go of the drawable and the textures. They are made again when they are asked for.
- (void)releaseDrawables;
/// A new pass that clears this frame's drawable and textures and draws to them.
@property (readonly, nonatomic, nullable) MTLRenderPassDescriptor *currentRenderPassDescriptor;
/// The same for Metal 4.
@property (readonly, nonatomic, nullable) MTL4RenderPassDescriptor *currentMTL4RenderPassDescriptor API_AVAILABLE(ios(26.0), macos(26.0));
/// How many frames to draw in a second, 60 at first.
@property (nonatomic) NSInteger preferredFramesPerSecond;
/// Whether the view draws when it is told that it needs display.
@property (nonatomic) BOOL enableSetNeedsDisplay;
/// Whether the drawables follow the size of the view. YES at first.
@property (nonatomic) BOOL autoResizeDrawable;
/// The size of the drawables in pixels.
@property (nonatomic) CGSize drawableSize;
/// The size of the view in pixels.
@property (readonly, nonatomic) CGSize preferredDrawableSize API_AVAILABLE(macos(10.15));
/// The device that suits the display that the view is on.
@property (readonly, nullable) id<MTLDevice> preferredDevice API_AVAILABLE(ios(13.0), macos(10.15));
/// Whether there are no timed frames.
@property (getter=isPaused, nonatomic) BOOL paused;
/// The color space of the drawables, sRGB at first.
@property (nonatomic, nullable) CGColorSpaceRef colorspace API_AVAILABLE(macos(10.12));
/// Draws a frame now.
- (void)draw;
/// The view's textures, for a Metal 4 queue.
@property (readonly, nonatomic, nonnull) id<MTLResidencySet> residencySet API_AVAILABLE(ios(26.4), macos(26.4));
@end

/// Draws the frames of a view.
API_AVAILABLE(ios(9.0), macos(10.11))
@protocol MTKViewDelegate <NSObject>
/// The drawables are about to have another size.
- (void)mtkView:(nonnull MTKView *)view drawableSizeWillChange:(CGSize)size __attribute__((swift_attr("@MainActor")));
/// Draws a frame.
- (void)drawInMTKView:(nonnull MTKView *)view __attribute__((swift_attr("@MainActor")));
@end

#ifdef __cplusplus
}
#endif
