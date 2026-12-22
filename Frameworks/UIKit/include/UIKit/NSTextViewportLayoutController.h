#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextViewportLayoutController;
@protocol NSTextViewportLayoutControllerDelegate;
@class NSTextLayoutFragment, NSTextLayoutManager, NSTextRange;
@protocol NSTextLocation, NSTextViewportRenderingSurface, NSTextViewportRenderingSurfaceKey;

/// What a viewport layout controller asks of its delegate and tells it.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol NSTextViewportLayoutControllerDelegate <NSObject>
/// The rectangle of the text that is on screen and should be laid out.
- (CGRect)viewportBoundsForTextViewportLayoutController:(NSTextViewportLayoutController *)textViewportLayoutController;
/// Places the drawing surface of a laid out fragment.
- (void)textViewportLayoutController:(NSTextViewportLayoutController *)textViewportLayoutController configureRenderingSurfaceForTextLayoutFragment:(NSTextLayoutFragment *)textLayoutFragment;
@optional
/// Called before the viewport is laid out.
- (void)textViewportLayoutControllerWillLayout:(NSTextViewportLayoutController *)textViewportLayoutController;
/// Called after the viewport is laid out.
- (void)textViewportLayoutControllerDidLayout:(NSTextViewportLayoutController *)textViewportLayoutController;
/// Keeps a drawing surface for later under a key.
- (void)textViewportLayoutController:(NSTextViewportLayoutController *)textViewportLayoutController cacheRenderingSurface:(id<NSTextViewportRenderingSurface>)renderingSurface forKey:(id<NSTextViewportRenderingSurfaceKey>)renderingSurfaceKey;
/// A drawing surface kept earlier under a key.
- (id<NSTextViewportRenderingSurface>)textViewportLayoutController:(NSTextViewportLayoutController *)textViewportLayoutController retrieveCachedRenderingSurfaceForKey:(id<NSTextViewportRenderingSurfaceKey>)renderingSurfaceKey;
/// Called when the viewport is marked as needing layout.
- (void)textViewportLayoutControllerReceivedSetNeedsLayout:(NSTextViewportLayoutController *)textViewportLayoutController;
/// The drawing surface for a laid out fragment, or nil to have one made.
- (nullable id <NSTextViewportRenderingSurface>)textViewportLayoutController:(NSTextViewportLayoutController *)textViewportLayoutController renderingSurfaceForTextLayoutFragment:(NSTextLayoutFragment *)textLayoutFragment API_UNAVAILABLE(macos, ios, tvos, visionos, watchos);
@end

/// Lays out the part of a document that can be seen, telling its delegate before and after.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextViewportLayoutController : NSObject
/// Makes a controller for the layout manager, which is not retained.
- (instancetype)initWithTextLayoutManager:(NSTextLayoutManager *)textLayoutManager NS_DESIGNATED_INITIALIZER;
/// The delegate, not retained.
@property (nullable, weak) id <NSTextViewportLayoutControllerDelegate> delegate;
/// The layout manager, not retained.
@property (weak, readonly) NSTextLayoutManager *textLayoutManager;
/// The part of the container that is visible, as the delegate last gave it; zero before layout.
@property (readonly) CGRect viewportBounds;
/// The text laid out at the last layout of the viewport; nil before.
@property (nullable, readonly) NSTextRange *viewportRange;
/// Lays out the document: the delegate hears before and after.
- (void)layoutViewport;
/// Moves the viewport so the location's fragment is at its top, and returns that fragment's top.
- (CGFloat)relocateViewportToTextLocation:(id <NSTextLocation>)textLocation;
/// Moves the viewport down by the offset (up when negative).
- (void)adjustViewportByVerticalOffset:(CGFloat)verticalOffset;
/// The drawing surface kept under a key, or nil.
- (nullable id <NSTextViewportRenderingSurface>)renderingSurfaceForKey:(id <NSTextViewportRenderingSurfaceKey>)key API_UNAVAILABLE(macos, ios, tvos, visionos, watchos);
@end

NS_ASSUME_NONNULL_END
