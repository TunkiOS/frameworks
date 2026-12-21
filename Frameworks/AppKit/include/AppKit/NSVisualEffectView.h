#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

NS_ASSUME_NONNULL_BEGIN

/// A view that paints a flat gray for a material, standing in for the translucent blur of a platform that has one.
NS_SWIFT_UI_ACTOR
@interface NSVisualEffectView : NSView

/// The kind of surface the view imitates.
@property NSVisualEffectMaterial material;
/// What the view blends with: the content behind the window or the views behind it in the window.
@property NSVisualEffectBlendingMode blendingMode;
/// Whether the view shows its effect as active, inactive or by the window's state.
@property NSVisualEffectState state;
/// Whether the view draws in the emphasized style, as a selected row does.
@property (getter=isEmphasized) BOOL emphasized;
/// An image whose alpha cuts out the effect.
@property (nullable, retain) NSImage *maskImage;
/// The background style the subviews draw for; always normal.
@property (readonly) NSBackgroundStyle interiorBackgroundStyle;
/// Redraws for the window the view is now in, whose active state it may follow.
- (void)viewDidMoveToWindow NS_REQUIRES_SUPER;
/// Called before the view moves to another window.
- (void)viewWillMoveToWindow:(nullable NSWindow *)newWindow NS_REQUIRES_SUPER NS_SWIFT_NAME(viewWillMove(toWindow:));

@end

NS_ASSUME_NONNULL_END
