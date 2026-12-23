#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GLKit/GLKitBase.h>
#import <UIKit/UIKit.h>

@class EAGLContext;
@protocol GLKViewDelegate;

/// How a view's colors are stored.
typedef NS_ENUM(GLint, GLKViewDrawableColorFormat) {
    /// 8 bits for each of red, green, blue and alpha.
    GLKViewDrawableColorFormatRGBA8888 = 0,
    /// 5, 6 and 5 bits for red, green and blue.
    GLKViewDrawableColorFormatRGB565,
    /// 8 bits for each, on the curve of sRGB.
    GLKViewDrawableColorFormatSRGBA8888,
};

/// How far away each pixel is stored.
typedef NS_ENUM(GLint, GLKViewDrawableDepthFormat) {
    /// Not at all.
    GLKViewDrawableDepthFormatNone = 0,
    /// In 16 bits.
    GLKViewDrawableDepthFormat16,
    /// In 24 bits.
    GLKViewDrawableDepthFormat24,
};

/// Whether a view has a stencil.
typedef NS_ENUM(GLint, GLKViewDrawableStencilFormat) {
    /// It has none.
    GLKViewDrawableStencilFormatNone = 0,
    /// It has one of 8 bits.
    GLKViewDrawableStencilFormat8,
};

/// How often a pixel is drawn, for smooth edges.
typedef NS_ENUM(GLint, GLKViewDrawableMultisample) {
    /// Once.
    GLKViewDrawableMultisampleNone = 0,
    /// Four times.
    GLKViewDrawableMultisample4X,
};

NS_ASSUME_NONNULL_BEGIN

/// A view that is drawn with OpenGL ES, by its delegate or by a subclass's `drawRect:`.
OPENGLES_DEPRECATED(ios(5.0, 12.0), tvos(9.0, 12.0))
API_UNAVAILABLE(macos)
@interface GLKView : UIView <NSCoding>
/// Makes a view that draws with a context.
- (instancetype)initWithFrame:(CGRect)frame context:(EAGLContext *)context;
/// Who draws.
@property (nullable, nonatomic, assign) IBOutlet id<GLKViewDelegate> delegate;
/// The context to draw with.
@property (nonatomic, retain) EAGLContext *context;
/// The width in pixels, or 0 before there is a framebuffer.
@property (nonatomic, readonly) NSInteger drawableWidth;
/// The height in pixels, or 0 before there is a framebuffer.
@property (nonatomic, readonly) NSInteger drawableHeight;
/// How colors are stored.
@property (nonatomic) GLKViewDrawableColorFormat drawableColorFormat;
/// How depth is stored. There is none at first.
@property (nonatomic) GLKViewDrawableDepthFormat drawableDepthFormat;
/// Whether there is a stencil. There is none at first.
@property (nonatomic) GLKViewDrawableStencilFormat drawableStencilFormat;
/// How often each pixel is drawn.
@property (nonatomic) GLKViewDrawableMultisample drawableMultisample;
/// Makes the view's framebuffer the one to draw into, for after another one was. It is made if there is none.
- (void)bindDrawable;
/// Frees the framebuffer, until the view is drawn again.
- (void)deleteDrawable;
/// Draws the view and gives the picture.
@property (readonly, strong) UIImage *snapshot;
/// Whether the view draws itself after `setNeedsDisplay`, as it does at first. Without this only `display` draws it.
@property (nonatomic) BOOL enableSetNeedsDisplay;
/// Draws the view now.
- (void)display;
@end

/// Draws a view.
@protocol GLKViewDelegate <NSObject>
@required
/// Draws into the framebuffer that is bound. A subclass that has a `drawRect:` is asked in place of this.
- (void)glkView:(GLKView *)view drawInRect:(CGRect)rect;
@end

NS_ASSUME_NONNULL_END
